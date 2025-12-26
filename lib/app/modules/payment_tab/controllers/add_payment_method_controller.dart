import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/json/country_json.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/account_controller.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

import '../../../data/global_constant.dart';
import '../../../data/storage_key.dart';

class AddPaymentMethodController extends GetxController {
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());
  RxString selectedMethod = 'Bank'.obs;

  final storage = Get.put(StorageService());
  final c = Get.put(AccountController());
  final authService = Get.find<AuthenticationService>();
  final _apiServices = Get.find<ApiServices>();

  final cardNumberController = TextEditingController().obs;
  final expController = TextEditingController().obs;
  final cvvController = TextEditingController().obs;
  FocusNode cardNumberNode = FocusNode();
  FocusNode expNode = FocusNode();
  FocusNode cvvNode = FocusNode();
  final addCardKey = GlobalKey<FormState>();

  final accountNickNameController = TextEditingController().obs;
  final accountNumberController = TextEditingController().obs;
  final routingNumberController = TextEditingController().obs;
  final confirmAccountNumberController = TextEditingController().obs;
  FocusNode accountNickNameNode = FocusNode();
  FocusNode routingNumberNode = FocusNode();
  FocusNode accountNumberNode = FocusNode();
  FocusNode confirmAccountNumberNode = FocusNode();
  final addBankAccountKey = GlobalKey<FormState>();

  bool isForVerify = false;

  @override
  Future<void> onInit() async {
    super.onInit();

    List args = Get.arguments ?? [];
    isForVerify = args.length > 0 ? Get.arguments[0] : false;
  }

  String paymentMethodStripeToken = '';
  String payoutMethodStripeToken = '';

  Future<void> generateCardStripeToken() async {
    Get.closeAllSnackbars();
    LoadingOverlay.of().show();
    List<String> expData = expController.value.text.trim().split('/');
    CardDetails card = CardDetails();
    card = card.copyWith(number: cardNumberController.value.text.trim());
    card = card.copyWith(expirationYear: int.tryParse(expData.last));
    card = card.copyWith(expirationMonth: int.tryParse(expData.first));
    card = card.copyWith(cvc: cvvController.value.text.trim());
    await Stripe.instance.dangerouslyUpdateCardDetails(card);

    try {
      String selectedCountryCurrency = '';
      String selectedCountryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      countryCodes.forEach((element) {
        if (element['iso2_cc'] == selectedCountryCode) {
          selectedCountryCurrency = element['currency']['code'];
        }
      });
      Log.d('Selected Country at Preference ft --- $selectedCountryCurrency');
      CreateTokenParams customData = CreateTokenParams.card(
          params: CardTokenParams(name: '', currency: selectedCountryCurrency));
      final token = await Stripe.instance.createToken(customData);
      if (paymentMethodStripeToken.isEmpty) {
        paymentMethodStripeToken = token.id;
        generateCardStripeToken();
        Get.back();
      } else if (payoutMethodStripeToken.isEmpty) {
        payoutMethodStripeToken = token.id;
        addPaymentPayoutMethod(type: 'Card');
      }

      ///postPayoutMethod(true);
    } on StripeException catch (err) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      paymentMethodStripeToken = '';
      payoutMethodStripeToken = '';
      Toast.errorToast(message: err.error.message!);
    } catch (err) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      paymentMethodStripeToken = '';
      payoutMethodStripeToken = '';
      Toast.errorToast(message: 'somethingWentWrong'.tr);
    }
  }

  Future<void> generateBankStripeToken() async {
    Get.closeAllSnackbars();
    try {
      String selectedCountryCurrency = '';
      String selectedCountryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      countryCodes.forEach((element) {
        if (element['iso2_cc'] == selectedCountryCode) {
          selectedCountryCurrency = element['currency']['code'];
        }
      });
      LoadingOverlay.of().show();
      CreateTokenParams custData = CreateTokenParams.bankAccount(
        params: BankAccountTokenParams(
            currency: selectedCountryCurrency,
            accountNumber: accountNumberController.value.text.trim(),
            country: selectedCountryCode,
            routingNumber: routingNumberController.value.text.trim(),
            accountHolderName: accountNickNameController.value.text.trim(),
            accountHolderType: BankAccountHolderType.Individual),
      );
      final token = await Stripe.instance.createToken(custData);
      if (paymentMethodStripeToken.isEmpty) {
        paymentMethodStripeToken = token.id;
        Log.d('Payment Method Stripe ----- $paymentMethodStripeToken');
        Get.back();
        generateBankStripeToken();
      } else if (payoutMethodStripeToken.isEmpty) {
        payoutMethodStripeToken = token.id;
        Log.d('Payout Method Stripe ----- $payoutMethodStripeToken');
        addPaymentPayoutMethod(type: 'Bank');
      }
      Log.d('generateBankAccountToken() stripe token ==== ${token.id}');

      ///postPayoutMethod(false);
    } on StripeException catch (err) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      Log.d(err);
      Toast.errorToast(message: err.error.message!);
      rethrow;
    } catch (err) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      Log.d(err);
      Toast.errorToast(message: 'somethingWentWrong'.tr);

      rethrow;
    }
  }

  Future<void> addPaymentPayoutMethod({required String type}) async {
    try {
      final reqData = type == 'Card'
          ? {
              'payment_method': {'CardToken': paymentMethodStripeToken},
              'payout_method': {'CardToken': payoutMethodStripeToken},
            }
          : {
              'payment_method': {'BankAccountToken': paymentMethodStripeToken},
              'payout_method': {'BankAccountToken': payoutMethodStripeToken},
            };
      final response = await _apiServices.post(
        endPoint: ApiEndpoints.addPaymentPayoutMethods,
        reqData: reqData,
      );
      await authService.getTenant();
      if (authService.user.value.capabilities.isPaymentMethodVerified == null) {
        c.isPaymentMethodAdded.value = 'null';
      } else {
        c.isPaymentMethodAdded.value = '';
        c.isPaymentMethodVerified.value =
            authService.user.value.capabilities.isPaymentMethodVerified!;
      }
      LoadingOverlay.of().hide();
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['Successful'] != null && data['Successful'] == true) {
            if (isForVerify) {
              authService.updateTaskStatus(1);
              isForVerify = false;
            }
            if (type == 'Card') {
              Get.back();
              Toast.successToast(
                  message: type == 'Card'
                      ? 'cardIsSuccessfullyAdded'.tr
                      : 'bankAccountIsSuccessfullyAdded'.tr);
            } else {
              LoadingOverlay.of().show();
              setPaymentMethodsController
                  .getWalletPaymentMethods()
                  .then((value) {
                String verificationStatus = setPaymentMethodsController
                        .paymentMethodList[0].verificationStatus ??
                    '';
                LoadingOverlay.of().hide();
                if (verificationStatus == 'verified') {
                  Get.back();
                } else {
                  Get.toNamed('/pending-payment-verification-view');
                }
                Toast.successToast(
                    message: type == 'Card'
                        ? 'cardIsSuccessfullyAdded'.tr
                        : 'bankAccountIsSuccessfullyAdded'.tr);
              });
            }
          } else {
            LoadingOverlay.of().hide();
            Toast.errorToast(
              message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
            );
          }
        } else {
          LoadingOverlay.of().hide();
          var data = response.data;
          Toast.errorToast(
            message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
          );
        }
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        paymentMethodStripeToken = '';
        payoutMethodStripeToken = '';
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        paymentMethodStripeToken = '';
        payoutMethodStripeToken = '';
        LoadingOverlay.of().hide();
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    } catch (err) {
      paymentMethodStripeToken = '';
      payoutMethodStripeToken = '';
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }
}
