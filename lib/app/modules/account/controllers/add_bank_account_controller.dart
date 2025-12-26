import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/payment_methods_controller.dart';

import '../../../data/app_colors.dart';
import '../../../data/global_constant.dart';
import '../../../services/api_services/api_services.dart';
import '../../../services/authentication_service/authentication_service.dart';

class AddBankAccountController extends GetxController {
  final formKey = GlobalKey<FormState>().obs;
  Rx<TextEditingController> companyName = TextEditingController().obs;
  Rx<TextEditingController> companyEin = TextEditingController().obs;
  Rx<TextEditingController> firstName = TextEditingController().obs;
  Rx<TextEditingController> lastName = TextEditingController().obs;
  Rx<TextEditingController> streetAddress = TextEditingController().obs;
  Rx<TextEditingController> secondAddressLine = TextEditingController().obs;
  Rx<TextEditingController> city = TextEditingController().obs;
  Rx<TextEditingController> state = TextEditingController().obs;
  Rx<TextEditingController> postalCode = TextEditingController().obs;
  Rx<TextEditingController> dob = TextEditingController().obs;
  Rx<TextEditingController> last4Ssn = TextEditingController().obs;
  Rx<TextEditingController> cardNumber = TextEditingController().obs;
  Rx<TextEditingController> exp = TextEditingController().obs;
  Rx<TextEditingController> cvv = TextEditingController().obs;
  Rx<TextEditingController> routingNumber = TextEditingController().obs;
  Rx<TextEditingController> accountNumber = TextEditingController().obs;

  FocusNode companyNameNode = FocusNode();
  FocusNode companyEinNode = FocusNode();
  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode streetNameNode = FocusNode();
  FocusNode secondAddressNode = FocusNode();
  FocusNode cityNode = FocusNode();
  FocusNode stateNode = FocusNode();
  FocusNode postalCodeNode = FocusNode();
  FocusNode dobNode = FocusNode();
  FocusNode ssnNode = FocusNode();
  FocusNode routingNumberNode = FocusNode();
  FocusNode accountNumberNode = FocusNode();

  KeyboardActionsConfig buildConfig(BuildContext context) {
    List<KeyboardActionsItem> companyFields = isCompany.isTrue
        ? [
            KeyboardActionsItem(focusNode: companyNameNode),
            KeyboardActionsItem(focusNode: companyEinNode)
          ]
        : [];
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          ...companyFields,
          KeyboardActionsItem(
            focusNode: firstNameNode,
          ),
          KeyboardActionsItem(
            focusNode: lastNameNode,
          ),
          KeyboardActionsItem(
            focusNode: streetNameNode,
          ),
          KeyboardActionsItem(
            focusNode: secondAddressNode,
          ),
          KeyboardActionsItem(
            focusNode: cityNode,
          ),
          KeyboardActionsItem(
            focusNode: stateNode,
          ),
          KeyboardActionsItem(
            focusNode: postalCodeNode,
          ),
          KeyboardActionsItem(
            focusNode: dobNode,
          ),
          KeyboardActionsItem(
            focusNode: ssnNode,
          ),
          KeyboardActionsItem(
            focusNode: routingNumberNode,
          ),
          KeyboardActionsItem(
            focusNode: accountNumberNode,
          ),
        ]);
  }

  RxBool isTermsAccepted = false.obs;
  RxBool isCompany = false.obs;
  RxBool isLoading = false.obs;

  RxString selectedCountry = 'selectCountry'.tr.obs;
  RxString selectedCode = ''.obs;
  String currency = GlobalConstant.defaultCurrency;
  String stripeToken = '';
  String payType = '';

  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();

  @override
  void onInit() {
    super.onInit();
    payType = Get.arguments[0];
  }

  void onCountrySelected(Country country) {
    selectedCountry.value = country.displayName.toString();
    selectedCode.value = country.countryCode;
    currency = country.currency?['code'] ?? GlobalConstant.defaultCurrency;
  }

  Object getPayoutMethodReqData() {
    Map<String, dynamic> reqData;
    reqData = {
      'bank_account': {
        'aba_routing_number': routingNumber.value.text.trim(),
        'account_holder_name':
            '${firstName.value.text.trim()} ${lastName.value.text.trim()}',
        'account_holder_type': isCompany.isTrue ? 'company' : 'individual',
        'account_number': accountNumber.value.text.trim(),
        'country': selectedCode.value,
        'currency': currency,
        'routing_number': routingNumber.value.text.trim(),
      },
      'default_for_currency': true,
      'tokenized_account': {'token': stripeToken},
      'user_id': authService.user.value.tenantId!
    };
    return reqData;
  }

  final _c = Get.put(PaymentMethodsController());

  Future<void> postPayoutMethod() async {
    try {
      final response = await _apiServices.post(
          endPoint: ApiEndpoints.addPayoutMethods,
          reqData: getPayoutMethodReqData());
      isLoading.value = false;
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['Successful'] != null && data['Successful'] == true) {
            _c.getWalletPaymentMethods();
            Get.back();
            reSetController();
            Toast.successToast(message: 'bankAccountIsSuccessfullyAdded'.tr);
          }
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        //final data = dioErr.response!.data;
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    }
  }

  Future<void> postPaymentMethod() async {
    try {
      isLoading.value = true;
      final response = await _apiServices
          .post(endPoint: ApiEndpoints.addPaymentMethods, reqData: {
        'bank_account': {
          'aba_routing_number': routingNumber.value.text.trim(),
          'account_holder_name':
              '${firstName.value.text.trim()} ${lastName.value.text.trim()}',
          'account_holder_type': isCompany.isTrue ? 'company' : 'individual',
          'account_number': accountNumber.value.text.trim(),
          'country': selectedCode.value,
          'currency': currency,
          'routing_number': routingNumber.value.text.trim(),
        },
        'bank_account_token': stripeToken,
        'default_for_currency': true,
      });
      isLoading.value = false;
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['Successful'] != null && data['Successful'] == true) {
            _c.getWalletPaymentMethods();
            Get.back();
            reSetController();
            Toast.successToast(message: 'bankAccountIsSuccessfullyAdded'.tr);
          }
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Toast.errorToast(
          message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    }
  }

  void generateBankAccountToken(BuildContext context) async {
    final formState = formKey.value;
    if (selectedCountry.value != 'selectCountry'.tr) {
      if (formState.currentState!.validate()) {
        if (isTermsAccepted.value) {
          isLoading.value = true;
          try {
            isLoading.value = true;
            CreateTokenParams custData = CreateTokenParams.bankAccount(
                params: BankAccountTokenParams(
                    currency: currency,
                    accountNumber: accountNumber.value.text.trim(),
                    country: selectedCode.value,
                    routingNumber: routingNumber.value.text.trim(),
                    accountHolderName:
                        '${firstName.value.text.trim()} ${lastName.value.text.trim()}',
                    accountHolderType: isCompany.isTrue
                        ? BankAccountHolderType.Company
                        : BankAccountHolderType.Individual));
            final token = await Stripe.instance.createToken(custData);
            stripeToken = token.id;
            Log.d('paymentMethod.id ==== ${token.id}');
            payType == 'paymentMethod'.tr
                ? await postPaymentMethod()
                : await postPayoutMethod();
          } on StripeException catch (err) {
            isLoading.value = false;
            Toast.errorToast(
              message: 'Error: ${err.error.message ?? 'stripeError'.tr}',
            );
            rethrow;
          } catch (e) {
            isLoading.value = false;
            Toast.errorToast(
              message: 'Error: $e',
            );
            rethrow;
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              elevation: 0,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.buttonColor,
              content: Text(
                'acceptTermsConditionsAndPrivacyPolicy'.tr,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
      }
    }
  }

  void reSetController() {
    firstName.value.clear();
    lastName.value.clear();
    city.value.clear();
    state.value.clear();
    postalCode.value.clear();
    dob.value.clear();
    streetAddress.value.clear();
    secondAddressLine.value.clear();
    selectedCountry.value = 'selectCountry'.tr;
    companyName.value.clear();
    companyEin.value.clear();
    last4Ssn.value.clear();
    routingNumber.value.clear();
    accountNumber.value.clear();
  }
}
