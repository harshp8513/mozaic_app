import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/payment_methods_controller.dart';
import '../../../data/app_colors.dart';
import '../../../data/global_constant.dart';
import '../../../models/paymentmodemodel.dart' as paymentModel;
import '../../../services/api_services/api_services.dart';
import '../../../services/authentication_service/authentication_service.dart';

class DebitCardController extends GetxController {
  RxString selectedCountry = 'selectCountry'.tr.obs;
  RxString selectedCode = ''.obs;
  String currency = GlobalConstant.defaultCurrency;
  String stripeToken = '';

  final Rx<paymentModel.PaymentMethod> _paymentMethod =
      paymentModel.PaymentMethod().obs;

  Rx<paymentModel.PaymentMethod> get paymentMethod => _paymentMethod;

  RxBool isTermsAccepted = false.obs;
  RxBool isCompany = false.obs;
  RxBool isLoading = false.obs;
  RxBool isSave = false.obs;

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
  Rx<TextEditingController> cardNumber = TextEditingController().obs;
  Rx<TextEditingController> exp = TextEditingController().obs;
  Rx<TextEditingController> cvv = TextEditingController().obs;
  Rx<TextEditingController> routingNumber = TextEditingController().obs;
  Rx<TextEditingController> accountNumber = TextEditingController().obs;
  Rx<TextEditingController> bankAccountName = TextEditingController().obs;
  Rx<TextEditingController> accountNickName = TextEditingController().obs;
  Rx<TextEditingController> confirmAccountNumber = TextEditingController().obs;

  Rx<TextEditingController> last4Ssn = TextEditingController().obs;
  String payType = '';
  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();

  FocusNode companyNameNode = FocusNode();
  FocusNode companyEinNode = FocusNode();
  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode cardNumberNode = FocusNode();
  FocusNode expNode = FocusNode();
  FocusNode cvvNode = FocusNode();
  FocusNode postalCodeNode = FocusNode();

  FocusNode streetAddressNode = FocusNode();
  FocusNode secondAddressNode = FocusNode();
  FocusNode cityNode = FocusNode();
  FocusNode stateNode = FocusNode();
  FocusNode zipCodeNode = FocusNode();

  FocusNode dobNode = FocusNode();
  FocusNode last4SSNNode = FocusNode();
  FocusNode einNode = FocusNode();
  FocusNode bankAccountNameNode = FocusNode();
  FocusNode accountNumberNode = FocusNode();

  FocusNode accountNickNameNode = FocusNode();
  FocusNode routingNumberNode = FocusNode();
  FocusNode confirmAccountNumberNode = FocusNode();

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

  void onNext(BuildContext context) {
    // postTenant();
    final formState = formKey.value;
    if (formState.currentState!.validate()) {
      if (isTermsAccepted.value) {
        // Get.toNamed('/payment');
        //postTenant();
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

  Object getPayoutMethodReqData() {
    Map<String, dynamic> reqData;
    reqData = {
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
            //Get.toNamed('/card-account-success-add');
            _c.getWalletPaymentMethods();
            Get.back();
            reSetController();
            Toast.successToast(message: 'cardIsSuccessfullyAdded'.tr);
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

  Future<void> postPaymentMethod() async {
    try {
      isLoading.value = true;
      final response = await _apiServices
          .post(endPoint: ApiEndpoints.addPaymentMethods, reqData: {
        'card_token': stripeToken,
        'default_for_currency': true,
      });
      isLoading.value = false;
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['Successful'] != null && data['Successful'] == true) {
            //Get.toNamed('/card-account-success-add');
            _c.getWalletPaymentMethods();
            Get.back();
            reSetController();
            Toast.successToast(message: 'cardIsSuccessfullyAdded'.tr);
          }
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        //final data = dioErr.response!.data;
        Toast.errorToast(
          message: 'somethingWentWrong'
              .tr, //data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    }
  }

  Future<void> generateDebitCardToken(BuildContext context) async {
    final formState = formKey.value;

    if (selectedCountry.value != 'selectCountry'.tr) {
      if (formState.currentState!.validate()) {
        if (isTermsAccepted.value) {
          isLoading.value = true;
          List<String> expData = exp.value.text.trim().split('/');

          CardDetails card = CardDetails();
          card = card.copyWith(number: cardNumber.value.text.trim());
          card = card.copyWith(expirationYear: int.tryParse(expData.last));
          card = card.copyWith(expirationMonth: int.tryParse(expData.first));
          card = card.copyWith(cvc: cvv.value.text.trim());
          await Stripe.instance.dangerouslyUpdateCardDetails(card);

          try {
            CreateTokenParams custData = CreateTokenParams.card(
                params: CardTokenParams(
                    name:
                        '${firstName.value.text.trim()} ${lastName.value.text.trim()}',
                    currency: currency));
            final token = await Stripe.instance.createToken(custData);
            stripeToken = token.id;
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
    cardNumber.value.clear();
    exp.value.clear();
    dob.value.clear();
    selectedCountry.value = 'selectCountry'.tr;
    companyName.value.clear();
    companyEin.value.clear();
    postalCode.value.clear();
    cvv.value.clear();
  }
}
