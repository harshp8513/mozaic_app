import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';

class TransactionDetailController extends GetxController {
  Rx<TransactionDetail> transactionDetail = TransactionDetail().obs;
  RxBool isLoading = false.obs; // Added loading state
  final _apiServices = Get.find<ApiServices>();

  @override
  void onInit() {
    super.onInit();

    if (Get.arguments != null) {
      if (Get.arguments[0] is bool) {
        Log.d('Data ID ----- :: ${Get.arguments[1]}');
        isLoading.value = true;
        getTransactionData(Get.arguments[1]);
      } else {
        if (Get.arguments[0] is TransactionDetail) {
          transactionDetail.value = Get.arguments[0];
          Log.d('Data ----- DataPassing :: ${this.transactionDetail.value}');
        } else if (Get.arguments[0]['notification_type'] ==
                'payment_received' ||
            Get.arguments[0]['notification_type'] == 'payment_success') {
          Log.d('Data ----- Notification :: ${Get.arguments[0]}');
          isLoading.value = true;
          getTransactionData(Get.arguments[0]['payment_id']);
        }
      }
    }
  }

  Future<void> getTransactionData(String transactionId) async {
    try {
      final response = await _apiServices.get(
          endPoint: '${ApiEndpoints.transactions}/$transactionId');
      if (response != null) {
        if (response.statusCode == 200) {
          Log.d('getTransactionData :: Merged Response --- ${response}');
          transactionDetail.value = TransactionDetail.fromJson(response.data);
          Log.d(
              'getTransactionData :: Merged list --- ${jsonEncode(transactionDetail.value)}');
        } else {}
      } else {
        Get.toNamed(Routes.TRANSACTION_HISTORY_VIEW);
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('getTransactionData :: DATA - $data');
        Get.toNamed(Routes.TRANSACTION_HISTORY_VIEW);
      } else {
        Toast.errorToast(message: dioErr.response!.data[0]['ErrorMessage']);
        Get.toNamed(Routes.TRANSACTION_HISTORY_VIEW);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Get.offNamed(Routes.TRANSACTION_HISTORY_VIEW);
      Toast.errorToast(message: err.toString());
      Log.e('err.toString() ==== ${err.toString()}');
      // Get.toNamed(Routes.TRANSACTION_HISTORY_VIEW);
    } finally {
      isLoading.value = false;
    }
  }
}
