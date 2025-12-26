import UIKit
//import Lock
import Flutter
//import FirebaseCore
import UserNotifications
//import Auth0

@main
@objc class AppDelegate: FlutterAppDelegate {

    private var methodChannel: FlutterMethodChannel?
    private var eventChannel: FlutterEventChannel?
    private let linkStreamHandler = LinkStreamHandler()
    
    var apnsToken: String = ""
    var notificationHandler: NotificationHandler = NotificationHandler()
    var notificationPayload: [String: Any] = [:]
    var notificationPermissionStatus = ""
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        let controller = window?.rootViewController as! FlutterViewController
        
        var eventChannel = FlutterEventChannel(name: "notificationHandlerEvent", binaryMessenger: controller.binaryMessenger)
        eventChannel.setStreamHandler(notificationHandler)



        methodChannel = FlutterMethodChannel(name: "mozaic.com.app.mozaic/channel", binaryMessenger: controller.binaryMessenger)
        eventChannel = FlutterEventChannel(name: "mozaic.com.app.mozaic/events", binaryMessenger: controller.binaryMessenger)

              methodChannel?.setMethodCallHandler({ (call: FlutterMethodCall, result: FlutterResult) in
                guard call.method == "initialLink" else {
                  result(FlutterMethodNotImplemented)
                  return
                }
                if let initialLink = self.linkStreamHandler.initialLink {
                  result(initialLink)
                } else {
                  result(nil)
                }
              })


        eventChannel.setStreamHandler(linkStreamHandler)





        let mozaicAppChannel = FlutterMethodChannel(name: "MozaicNativeChannel", binaryMessenger: controller.binaryMessenger)
        mozaicAppChannel.setMethodCallHandler { [self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            if call.method == "GetApnsToken" {
                UserDefaults.standard.set(apnsToken, forKey: "flutter.DeviceToken")
                UserDefaults.standard.synchronize()
                result(apnsToken)
            } else if call.method == "AskPermission" {
                registerForPushNotifications(result)
            } else if call.method == "GetInitialNotification" {
                result(notificationPayload)
            } else if call.method == "CheckPermission" {
                result(notificationPermissionStatus)
            }
        }
        
        if let options = launchOptions {
            if let notification = options[UIApplication.LaunchOptionsKey.remoteNotification] as? [String: AnyObject] {
                if let data = notification["data"] as? [String: Any] {
                    self.notificationPayload = data
                }
            }
        }
        
        GeneratedPluginRegistrant.register(with: self)
        UNUserNotificationCenter.current().delegate = self
        checkNotificationPermission()
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }


        override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
          return linkStreamHandler.handleLink(url.absoluteString)
        }

        override func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
          if userActivity.activityType == NSUserActivityTypeBrowsingWeb {
            if let incomingURL = userActivity.webpageURL {
              return linkStreamHandler.handleLink(incomingURL.absoluteString)
            }
          }
          return false
        }
    
    func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if #available(iOS 14.0, *) {
                if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional || settings.authorizationStatus == .ephemeral {
                    self.notificationPermissionStatus = "granted"
                } else if settings.authorizationStatus == .notDetermined {
                    self.notificationPermissionStatus = "not asked"
                } else {
                    self.notificationPermissionStatus = "not granted"
                }
            } else {
                if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
                    self.notificationPermissionStatus = "granted"
                } else if settings.authorizationStatus == .notDetermined {
                    self.notificationPermissionStatus = "not asked"
                } else {
                    self.notificationPermissionStatus = "not granted"
                }
            }
            print("self.notificationPermissionStatus === \(self.notificationPermissionStatus)")
        }
    }
    
    func registerForPushNotifications(_ result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { (granted, error) in
            DispatchQueue.main.async {
                if granted {
                    self.notificationPermissionStatus = "granted"
                    UIApplication.shared.registerForRemoteNotifications()
                } else {
                    self.notificationPermissionStatus = "not granted"
                }
                result(self.notificationPermissionStatus)
            }
        }
    }
    
    func getNotificationSettings() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            // print("Notification settings: \(settings)")
        }
        
    }
}

extension AppDelegate {
    override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        apnsToken = token
        print("APNS: \(apnsToken)")
        UserDefaults.standard.set(token, forKey: "flutter.DeviceToken")
        UserDefaults.standard.synchronize()
    }
    
    override func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
//        print("error ==== \(error)")
    }
    
    override func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
//        print("userInfo ==== \(userInfo)")
    }
    
    override func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        defer {
            completionHandler()
        }
        guard response.actionIdentifier == UNNotificationDefaultActionIdentifier else {
            return
        }
        
        let content = response.notification.request.content
        
        if let data = content.userInfo["data"] as? [String: Any] {
            if let eventSink = notificationHandler.eventSink {
                eventSink(data)
            }
        }
        
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void)
    {
        // Update the app interface directly.
        
        // Show a banner
        if #available(iOS 14.0, *) {
            completionHandler(.banner)
        } else {
            completionHandler(.alert)
        }
        
    }
}


class NotificationHandler: NSObject, FlutterStreamHandler {
    
    var eventSink: FlutterEventSink?
    
    func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = eventSink
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}


 class LinkStreamHandler:NSObject, FlutterStreamHandler {

    var eventSink: FlutterEventSink?
    var initialLink: String?

    // links will be added to this queue until the sink is ready to process them
    var queuedLinks = [String]()

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
      self.eventSink = events

      // Send any queued links
      queuedLinks.forEach({ events($0) })
      queuedLinks.removeAll()

      // Send initial link if available
      if let initialLink = initialLink {
        events(initialLink)
        self.initialLink = nil
      }

      return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
      self.eventSink = nil
      return nil
    }

    func handleLink(_ link: String) -> Bool {
      guard Thread.isMainThread else {
        DispatchQueue.main.async {
          self.handleLink(link)
        }
        return true
      }

      if let eventSink = eventSink {
        eventSink(link)
      } else {
        queuedLinks.append(link)
      }

      // Store the initial link if not handled yet
      if initialLink == nil {
        initialLink = link
      }

      return true
    }
  }

