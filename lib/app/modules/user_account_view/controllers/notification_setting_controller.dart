import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../data/global_constant.dart';
import '../../../data/log.dart';
import '../../../data/storage_key.dart';
import '../../../data/utils.dart';
import '../../../notification/notification_service.dart';
import '../../../services/api_services/api_services.dart';
import '../../../services/authentication_service/authentication_service.dart';
import '../../../services/storage_services/storage_services.dart';
import '../../home/controllers/home_controller.dart';

class NotificationSettingController extends GetxController
    with WidgetsBindingObserver {
  bool isInSettings = false;
  final apiService = Get.find<ApiServices>();
  RxBool isNotification = false.obs;
  RxBool isEmail = false.obs;
  final storage = Get.find<StorageService>();
  final homeController = Get.find<HomeController>();
  final nativeChannel = GlobalConstant.nativeChannel;
  final authService = Get.find<AuthenticationService>();

  @override
  onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);
    FireBaseAnalytics.logEvent(page: 'NotificationSettingView');

    isNotification.value = homeController.mobileAppNotificationsEnabled.value;
    update();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    try {
      // if (state == AppLifecycleState.resumed && isInSettings) {
      //   checkPermission();
      // }
    } catch (e) {
      //Log.e(e);
    }
  }

  void onNotificationToggle(bool value) async {
    isNotification.value = value;
    homeController.mobileAppNotificationsEnabled.value = value;
    homeController.update();
    storage.writeBool(
        key: StorageKey.isNotificationEnable, value: isNotification.value);

    if (value) {
      Permission.notification.request();
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      final _c = Get.put(HomeController());
      authService.notificationService.isTokenRefresh();
      authService.notificationService.getDeviceToken().then((value) async {
        Log.d('device token: $value');
        var isDeviceTokenRegistered =
            await storage.readBool(StorageKey.isDeviceTokenRegistered);
        if (isDeviceTokenRegistered == null) {
          storage.writeBool(
              key: StorageKey.isDeviceTokenRegistered, value: false);
          await _c.registerDeviceToken(token: value);
        } else if (!isDeviceTokenRegistered) {
          await _c.registerDeviceToken(token: value);
        } else {
          Log.d(
              '${StorageKey.isDeviceTokenRegistered} ---- $isDeviceTokenRegistered');
        }
      });
    } else {
      NotificationService().messaging.deleteToken();
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );
    }
  }

  /// Manage native setting for notification.
  Future<void> checkPermission() async {
    try {
      if (Platform.isIOS) {
        await nativeChannel.invokeMethod('CheckPermission').then((value) async {
          Log.d('Permission status === $value');
          if (value == 'not granted') {
            isNotification.value = false;
            storage.writeBool(
                key: StorageKey.isNotificationEnable,
                value: isNotification.value);
            Log.d(value);
          } else if (value == 'not asked') {
            isNotification.value = false;
            storage.writeBool(
                key: StorageKey.isNotificationEnable,
                value: isNotification.value);
          } else if (value == 'granted') {
            isNotification.value = true;
            storage.writeBool(
                key: StorageKey.isNotificationEnable,
                value: isNotification.value);
          }
        });
      } else if (Platform.isAndroid) {
        var isGranted = await Permission.notification.isGranted;
        if (isGranted) {
          isNotification.value = true;
          storage.writeBool(
              key: StorageKey.isNotificationEnable,
              value: isNotification.value);
        } else {
          isNotification.value = false;
          storage.writeBool(
              key: StorageKey.isNotificationEnable,
              value: isNotification.value);
        }
      }
    } catch (e) {
      Log.e(e);
    }
    isInSettings = false;
  }

  Future<void> putNotificationDetails(bool value) async {
    Map<String, dynamic> reqData;

    // reqData = {
    //   'user_id': authService.user.value.tenantId!,
    //   'mobile_app_notifications_enabled': value,
    //   'appearance': {'color_mode': 'notSet', 'theme': 'null'},
    // };

    reqData = {
      'notifications_enabled': homeController.notificationsEnabled.value,
      'web_notifications_enabled': homeController.webNotificationsEnabled.value,
      'sms_notifications_enabled': homeController.smsNotificationsEnabled.value,
      'email_notifications_enabled': homeController.emailNotificationsEnabled.value,
      'mobile_app_notifications_enabled': value,
      'language_culture': 'en-US',
      'appearance': {'color_mode': 'NotSet', 'theme': null}
    };

    Log.d('NOTIFICATION SETTING REQ ----- ${jsonEncode(reqData)}');

    final response = await apiService.put(endPoint: ApiEndpoints.notificationSetting, reqData: reqData);
    if (response != null) {
      if (response.statusCode == 200 && value == true) {
        // Toast.successToast(
        //   message: 'notificationEnabled'.tr,
        // );
      } else {
        // Toast.infoToast(
        //   message: 'notificationDisabled'.tr,
        // );
      }
    }
  }
}