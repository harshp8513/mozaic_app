import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/notification_setting_model.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

import '../../../data/storage_key.dart';
import '../../../models/notificationunreadmodel.dart';

class HomeController extends GetxController {
  RxInt tabBarIndex = 0.obs;
  RxInt typeTabBarIndex = 0.obs;
  RxInt maxXAxisCount = 4.obs;

  RxBool isLoading = true.obs;
  RxBool isChartLoading = false.obs;

  final _apiServices = Get.find<ApiServices>();
  RxBool isTransactionLoading = false.obs;
  Rx<Transactions> tansactionsList = Transactions().obs;

  RxBool isContractLoading = false.obs;
  Rx<SimpleContract> contractList = SimpleContract().obs;
  Rx<NotificationSettingModel> notificationSettingModel = NotificationSettingModel().obs;
  RxList<SimpleContractHelper> contractListHelper = RxList.empty();

  ///NOTIFICATION SETTING
  RxBool notificationsEnabled = false.obs;
  RxBool webNotificationsEnabled = false.obs;
  RxBool smsNotificationsEnabled = false.obs;
  RxBool emailNotificationsEnabled = false.obs;
  RxBool mobileAppNotificationsEnabled = false.obs;

  Rx<NotificationUnreadCount> unRead = NotificationUnreadCount().obs;
  final startDateController = TextEditingController().obs;
  final endDateController = TextEditingController().obs;
  RxString selectedStartDate = ''.obs;
  RxString selectedEndDate = ''.obs;
  int selectedTransactionIndex = -1;
  final storage = Get.find<StorageService>();

  final nativeChannel = GlobalConstant.nativeChannel;

  final authService = Get.find<AuthenticationService>();

  @override
  Future<void> onInit() async {
    super.onInit();
    if (authService.user.value.tenantId?.isEmpty == false) {
      isLoading.value = true;
      await getNotificationDetails();
      await authService.getBalance();
      await getTransaction();
      // await getContracts();
      await getUnReadCount().then((value) {
        isLoading.value = false;
      });
    } else {
      isLoading.value = false;
    }
  }

  Future<void> getContracts() async {
    try {
      isContractLoading.value = true;
      final response = await _apiServices
          .get(endPoint: ApiEndpoints.getContractsAPI, queryParameters: {
        'Limit': GlobalConstant.pageLimit * 10,
        'Page': 1,
      });
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          contractList.value = SimpleContract.fromJson(data);
          contractListHelper = RxList.empty();
          for (var contract in contractList.value.contracts!) {
            contractListHelper
                .add(SimpleContractHelper.fromSimpleContract(contract));
          }
          isContractLoading.value = false;
        } else {
          isContractLoading.value = false;
        }
      } else {
        isContractLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isContractLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isContractLoading.value = false;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }

  void setContractActive(int index) {
    contractListHelper[index].setIsActive(true);
    contractListHelper.refresh();
  }

  Future<void> getNotificationDetails() async {
    try {
      final response = await _apiServices.get(endPoint: ApiEndpoints.notificationSetting);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          notificationSettingModel.value = NotificationSettingModel.fromJson(data);
          if (response.data != null) {
            Log.d('NotificationsEnabled :: key in response ${notificationSettingModel.value.mobileAppNotificationsEnabled}');

            // isNotification.value = response.data['mobile_app_notifications_enabled'];
            notificationsEnabled.value = notificationSettingModel.value.notificationsEnabled;
            webNotificationsEnabled.value = notificationSettingModel.value.webNotificationsEnabled;
            smsNotificationsEnabled.value = notificationSettingModel.value.smsNotificationsEnabled;
            emailNotificationsEnabled.value = notificationSettingModel.value.emailNotificationsEnabled;
            mobileAppNotificationsEnabled.value = notificationSettingModel.value.mobileAppNotificationsEnabled;

            if(kDebugMode) {
              print('notificationsEnabled -----> ${notificationsEnabled.value}');
              print('webNotificationsEnabled -----> ${webNotificationsEnabled.value}');
              print('smsNotificationsEnabled -----> ${smsNotificationsEnabled.value}');
              print('emailNotificationsEnabled -----> ${emailNotificationsEnabled.value}');
              print('mobileAppNotificationsEnabled -----> ${mobileAppNotificationsEnabled.value}');
            }
          } else {
            // isNotification.value = false;
            Log.e('NotificationsEnabled :: key not found in response');
          }
          update();
        }
      }
    } catch (err) {
      Log.e('Error in getNotificationDetails: ${err.toString()}');
      // isNotification.value = false;
    }
  }

  Future<void> getTransaction() async {
    try {
      isTransactionLoading.value = true;
      final response = await _apiServices
          .get(endPoint: ApiEndpoints.transferPaymentData, queryParameters: {
        'Limit': GlobalConstant.pageLimit,
        'Page': 1,
      });
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          tansactionsList.value = Transactions.fromJson(data);
          log('Data -/-*/-*/-*/ ${jsonEncode(tansactionsList.value)}');
          isTransactionLoading.value = false;
        } else {
          isTransactionLoading.value = false;
        }
      } else {
        isTransactionLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isTransactionLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isTransactionLoading.value = false;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }

  Future<void> getUnReadCount() async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.unReadCount,
        queryParameters: {
          'Limit': 10,
          // "Page": 1,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          unRead.value = NotificationUnreadCount.fromJson(data);
        } else {}
      } else {}
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  Future<void> onTabBarChanged(int value) async {
    FireBaseAnalytics.logEvent(page: 'HomeView');
    isChartLoading.value = true;
    tabBarIndex.value = value;
    if (value == 0) {
      maxXAxisCount.value = 4;
    } else if (value == 1) {
      maxXAxisCount.value = 7;
    } else if (value == 2) {
      maxXAxisCount.value = 24;
    }
    Timer(const Duration(seconds: 3), () {
      isChartLoading.value = false;
    });
  }

  void onTypeTabBarChanged(int value) async {
    typeTabBarIndex.value = value;
  }

  void setSelectedTransactionIndex(int index) {
    selectedTransactionIndex = index;
  }

  Future<void> registerDeviceToken({
    required String token,
  }) async {
    storage.writeString(key: 'DeviceToken', value: token);
    try {
      Map<String, dynamic> data = {
        'Platform': Platform.isIOS ? 'apns' : 'fcm',
        'Handle': token,
        'Tags': authService.user.value.accountId,
      };
      final response = await _apiServices.put(
          endPoint: ApiEndpoints.registerDeviceToken, reqData: data);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          storage.writeString(key: StorageKey.registeredId, value: '$data');
          storage.writeBool(
              key: StorageKey.isDeviceTokenRegistered, value: true);
          Log.d('DEVICE TOKEN REGISTER SUCCESSFULLY!');
          Log.d('Response Data ---- $data');
        }
      }
    } catch (error) {
      Log.e('Error while register device token ---- $error');
    }
  }
}