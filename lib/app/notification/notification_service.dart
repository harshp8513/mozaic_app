import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool isNotificationGranted = true;

  //function to initialise flutter local notification plugin to show notifications for android when app is active
  void initLocalNotifications(
      BuildContext context, RemoteMessage message) async {
    var androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/mozaiclogo');
    var initializationSetting =
        InitializationSettings(android: androidInitializationSettings);

    await _flutterLocalNotificationsPlugin.initialize(initializationSetting,
        onDidReceiveNotificationResponse: (payload) {
      // handle interaction when app is active for android
      handleMessage(context, message);
    });
  }

  void firebaseInit(BuildContext context) {
    FirebaseMessaging.onMessage.listen((message) {
      RemoteNotification? notification = message.notification;
      // AndroidNotification? android = message.notification!.android;

      Log.d('notifications title:${notification!.title}');
      Log.d('notifications body:${notification.body}');
      Log.d('notifications data:${message.data.toString()}');

      if (Platform.isIOS) {
        forGroundMessage();
      }

      if (Platform.isAndroid) {
        initLocalNotifications(context, message);
        showNotification(message);
      }
    });
  }

  void checkPermissionStatus() async {
    isNotificationGranted = await Permission.notification.isGranted;
    Log.d(
        'checkPermissionStatus() isNotificationGranted ==== $isNotificationGranted');
  }

  void requestNotificationPermission(Function callback) async {
    // Notifications permission for Android
    await Permission.notification.onDeniedCallback(() {
      // Your code
      isNotificationGranted = false;
      callback(isNotificationGranted);
    }).onGrantedCallback(() {
      // Your code
      isNotificationGranted = true;
      callback(isNotificationGranted);
    }).onPermanentlyDeniedCallback(() {
      // Your code
      isNotificationGranted = false;
      callback(isNotificationGranted);
    }).onRestrictedCallback(() {
      // Your code
      isNotificationGranted = false;
      callback(isNotificationGranted);
    }).onLimitedCallback(() {
      // Your code
      isNotificationGranted = true;
      callback(isNotificationGranted);
    }).onProvisionalCallback(() {
      // Your code
      isNotificationGranted = true;
      callback(isNotificationGranted);
    }).request();
  }

  void openPermissionAlert(bool isGranted) {
    if (isGranted == false) {
      permissionAlert(
        title: 'notificationPermission'.tr,
        content: 'needNotificationPermissionToNotifyYou'.tr,
      );
    }
  }

  // function to show visible notification when app is active
  Future<void> showNotification(RemoteMessage message) async {
    AndroidNotificationChannel channel = AndroidNotificationChannel(
        message.notification!.android!.channelId.toString(),
        message.notification!.android!.channelId.toString(),
        importance: Importance.max,
        showBadge: true,
        playSound: true);

    AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
            'android_channel_id', channel.name.toString(),
            channelDescription: 'your channel description',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            ticker: 'ticker',
            sound: channel.sound,
            icon: '@mipmap/ic_launcher');

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
            presentAlert: true, presentBadge: true, presentSound: true);

    NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails, iOS: darwinNotificationDetails);

    Future.delayed(const Duration(seconds: 2), () {
      _flutterLocalNotificationsPlugin.show(
        0,
        message.notification!.title.toString(),
        message.notification!.body.toString(),
        notificationDetails,
      );
    });
  }

  //function to get device token on which we will send the notifications
  Future<String> getDeviceToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = await messaging.getToken();
    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    await prefs.setString('DeviceToken', token!);
    final String? pToken = prefs.getString('DeviceToken');
    Log.d('FCM Preference:  $pToken');
    Log.d('FCM Token:  $token');
    return token;
    // final serviceAccountJson = {
    //   'type': 'service_account',
    //   'project_id': 'mozaic-payments',
    //   'private_key_id': '148c5a7ed950974c806bf6f504b132c8847b906a',
    //   'private_key': '-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCdF/2Uq/pHqcM/\nCQzLnlPCuhKfiB8lQW31GilJqsw0uTCuq1/waLrC5hjtLvp9a1B6xtcpSq8Mufhm\nk8lcgQjd6Rt687zYLXiG90MZXSiCev6UzF562XLZVfmGlw7pYzd4G6NoIOCuqTss\n62THcJt78sxSoLVd191eziqlGLVqCvDj7USfFfBDaNryqBUz77gPKs9PUnbchIun\nELBosoxcDFeyec8bViEBSVREY4+mqTzeRs7XNFblnkm++3MDnOn5rJ0TihBmtSAp\ni3Jr7RERvMrsrdxvrIctb1nrdZdO5TJhqsFkH5uKFp22pDm0vCpS7tRALOPXe2lK\nrJezi8p3AgMBAAECggEAIItczFUIh5oiycdNME2/moLD4urnUOeKKRHfZdSNc4q+\nDCGSwZJgxom2tkRaPmtiA913q6U+OIu6az3IpHJS7O4i9EjUYZCh/IvzCakkAEwM\nu7TPCfJMebv28qwOuckFL8vCAYt2IJkMmlS1zx+EBpyZObDzgdp7kO1zJjrFMo94\nl7F18u7SDNztwZ6KGL/1E8Y8ebHfPn0zRmNBxcHA6QMObypihvF8YfS2GjRc7A87\ncG9HxfQk/mgGpx68WQ+FLkIZYNfP0pO8Lct6+kEY1WYHC3l9YMzHOtoOepECmCE1\n+4OJWQ40WwGgV70hhV8dnngjaKoASoXW6iAZ7gWxyQKBgQDMEMXAxkj6y6JWa2uT\nIuqssljRsXENa3lGIt2Gl91kxq6arlQ6xRkaUKwNE9V5juYUHgngFS+9A1Rtj/Z3\nu4jtkRuv1E8ypGLKecha8kAcP/nYvJC88lzTw9v4ToiYo70uXzjP4Wc2VpP8EU5y\nmfg8Yf4yNY5/3uQJh8urIUqE1QKBgQDFEuwgkNCiz8r+XJRvrU+taT12PHKxq3zJ\nHbq/55TJ24vxzqN2yMQU0rjX9pDbDG1lNSpueuWakjpg8SDvcbacAUCD5yJEJ89Q\nIhHuNK6m0vO3dnQHyGQB7u9GwEoP5ljeMNanHWZUK7ksbwXE8hA3+bGGtHEU8CkU\nmq22NXSoGwKBgCCrXr1qAS0FhMvJDsPThzZ2pvmLKso3Nocf9c8iaPNFS5a/6gQu\nocIwwBqn3jlDw1ndJT+WpLnh2pZfwdmRUG6YGJKhrrwwzRAVRxooRlM/esRUC+fz\n9SCB7qlmCUBGlnbiD7pYH6n3WmG0c5atR6yDE6r+H/4gtOlBsD2JauCxAoGAONDB\nvonBfI7HiRmLub6PcAEdNQ8sSciUyy6E/np3TNK8v9PBEKfEz/QIUkrFbEFi8ICp\nYPyRYUSzC+u4gQ+Zg9RgkyZ5nIiVnhaUcMZDa9j5ZnUB8pR1MJF/7jfVokvYZwZR\nfBBfxfhtBEBlu2fGAT09TwaKa2zpiwUk+5jhru0CgYAkJM+eqlgHxSG1OPxXXWws\nRLHYI5dJDLRutOW1hp4jN0rBNDHdLt8to/x6wxG5TyTx5nzOqLqK87fVBxjqcJm9\nH6GVYsOd6M5ijNKF4GvWGSw8dKcjyQsTv+yFpAEZfpzElB+a7DUfKQ+pTOiOHCEF\naAu2qG4PqRPH1zF3knEGmw==\n-----END PRIVATE KEY-----\n',
    //   'client_email': 'firebase-adminsdk-hspig@mozaic-payments.iam.gserviceaccount.com',
    //   'client_id': '106936551071746615077',
    //   'auth_uri': 'https://accounts.google.com/o/oauth2/auth',
    //   'token_uri': 'https://oauth2.googleapis.com/token',
    //   'auth_provider_x509_cert_url': 'https://www.googleapis.com/oauth2/v1/certs',
    //   'client_x509_cert_url': 'https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-hspig%40mozaic-payments.iam.gserviceaccount.com',
    //   'universe_domain': 'googleapis.com'
    // };
    // List<String> scopes = [
    //   'https://www.googleapis.com/auth/userinfo.email',
    //   'https://www.googleapis.com/auth/firebase.database',
    //   'https://www.googleapis.com/auth/firebase.messaging'
    // ];
    // http.Client client = await auth.clientViaServiceAccount(
    //   auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
    //   scopes,
    // );
    // auth.AccessCredentials credentials =
    // await auth.obtainAccessCredentialsViaServiceAccount(auth.ServiceAccountCredentials.fromJson(serviceAccountJson), scopes, client);
    // await prefs.setString('DeviceToken', credentials.accessToken.data);
    // final String? pToken = prefs.getString('DeviceToken');
    // Log.d('FCM Preference: $pToken');
    // Log.d('FCM Token:  ${credentials.accessToken.data}');
    // client.close();
    // return credentials.accessToken.data;
  }

  void isTokenRefresh() async {
    messaging.onTokenRefresh.listen((event) {
      event.toString();
      Log.d('refresh');
    });
  }

  //handle tap on notification when app is in background or terminated
  Future<void> setupInteractMessage(BuildContext context) async {
    // when app is terminated
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      handleMessage(context, initialMessage);
    }

    //when app ins background
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      Log.d('onMessageOpenedApp == ${event.data}');

      handleMessage(context, event);
    });
  }

  void handleMessage(BuildContext context, RemoteMessage message) {
    /*
    {
  "aps": {
    "alert": {
      "title": "New Message",
      "body": "You have a new message from John Doe"
    },
    "badge": 1,
    "sound": "default"
  },
  "data": {
    "contract_id": "12345",
    "notification_type": "contract_create",
  },
}
     */
    Log.d(message.data);
    // if (message.data['contract_id'] != null) {
    //   Get.toNamed(
    //     Routes.CONTRACT_REVIEW_VIEW,
    //     arguments: {'contractId': message.data['contract_id']},
    //   );
    // }
    final bottomNavController = Get.put(BottomNavBarController());
    final authService = Get.put(AuthenticationService());

    if (message.data['notification_type'] == 'contract_create') {
      if (message.data['contract_id'] != null &&
          message.data.containsKey('contract_id')) {
        Get.toNamed(
          Routes.CONTRACT_REVIEW_VIEW,
          arguments: {'contractId': message.data['contract_id']},
        );
      }
    } else if (message.data['notification_type'] == 'contact_create') {
      authService.isFromNotification = true;
      bottomNavController.navBarController.jumpToTab(2);
    } else if (message.data['notification_type'] == 'payment_received' ||
        message.data['notification_type'] == 'payment_success') {
      Log.d(
          'Notification :: notification_type :: ${message.data['notification_type']}');
      Log.d('Notification :: payment_id :: ${message.data['payment_id']}');

      if (message.data['payment_id'] != null) {
        Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [message.data]
            // arguments: {'transactionId': value!['transaction_id']
            );
        // getTransactionData(message.data['payment_id']);
      }
    }
  }

  Future forGroundMessage() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
