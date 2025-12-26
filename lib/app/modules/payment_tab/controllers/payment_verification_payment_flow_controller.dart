import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/account_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class PaymentVerificationPaymentFlowController extends GetxController {
  final firstCreditAmountController = TextEditingController().obs;
  final secondCreditAmountController = TextEditingController().obs;
  final formField = GlobalKey<FormState>();
  final authService = Get.find<AuthenticationService>();
  final accountController = Get.put(AccountController());
  RxDouble firstCreditAmount = 0.00.obs;
  RxDouble secondCreditAmount = 0.00.obs;
  dynamic getWalletController;

  RxString title = ''.obs;
  RxString lastDigits = ''.obs;
  RxString id = ''.obs;
  RxString isFrom = ''.obs;
  RxString shouldCall = ''.obs;

  @override
  void onInit() {
    super.onInit();
    List args = Get.arguments;
    title.value = args[0] ?? '';
    lastDigits.value = args[1] ?? '';
    id.value = args[2] ?? '';
    isFrom.value = args[3] ?? '';
  }

  /*
  Created = "created",
Validated = "validated",
Verified = "verified",
VerificationFailed = "verificationFailed",
Errored = "errored",
   */
  final _apiServices = Get.find<ApiServices>();

  Future<void> verifyMicroPayment({required String id}) async {
    try {
      // LoadingOverlay.of().show();
      Map<String, dynamic> reqData;
      reqData = {
        'bank_account': {
          'micro_deposists': [firstCreditAmount.value, secondCreditAmount.value]
        }
      };

      final response = await _apiServices.put(endPoint: ApiEndpoints.verifyMicroPayment + '$id/verify', reqData: reqData);
      await authService.getTenant();
      if (authService.user.value.capabilities.isPaymentMethodVerified == null) {
        accountController.isPaymentMethodAdded.value = 'null';
      } else {
        accountController.isPaymentMethodAdded.value = '';
        accountController.isPaymentMethodVerified.value = authService.user.value.capabilities.isPaymentMethodVerified!;
      }
      if (response != null) {
        if (response.statusCode == 200) {
          LoadingOverlay.of().hide();
          Get.toNamed('/payment-verification-success-view');
          Toast.successToast(message: 'Bank verified successfully!');
        } else {
          Toast.infoToast(message: 'somethingWentWrong'.tr);
          LoadingOverlay.of().hide();

        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        LoadingOverlay.of().hide();
      }
    } on DioException catch (dioErr) {
      LoadingOverlay.of().hide();
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(
          message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      LoadingOverlay.of().hide();
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }
}
