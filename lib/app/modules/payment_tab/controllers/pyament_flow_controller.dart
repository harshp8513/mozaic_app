import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/country_model.dart';
import 'package:mozaic/app/models/paymentmethodsmodel.dart';
import 'package:mozaic/app/models/search_contact_model.dart';
import 'package:mozaic/app/models/transfer_detail_model.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';

class PaymentFlowController extends GetxController {
  RxBool showContactError = false.obs;
  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());

  RxBool isFromPaymentsFlow = false.obs;
  final analytics = FirebaseAnalyticsService.instance;

  @override
  void onInit() {
    super.onInit();
    if (authService.user.value.tenantId != null &&
        authService.user.value.tenantId!.isNotEmpty) {
      getContact().then((value) {
        getWalletPaymentMethods();
      });
    }
    setPaymentMethodsController.getWalletPaymentMethods();
  }

  ///Who to pay
  final searchController = TextEditingController().obs;
  RxBool isContactLoading = false.obs;
  RxBool isSearchEnable = false.obs;
  RxBool isNewContact = false.obs;
  RxString selectedContactEmail = ''.obs;
  RxString selectedContactDisplayName = ''.obs;
  RxString selectedContactImage = ''.obs;

  RxString tempSelectedContactEmail = ''.obs;
  RxString tempSelectedContactDisplayName = ''.obs;
  RxString tempSelectedContactImage = ''.obs;
  RxList<SearchContactModel> searchData = <SearchContactModel>[].obs;
  final Rx<Contacts> _userContacts = Contacts().obs;

  Rx<Contacts> get userContacts => _userContacts;

  Future<void> getContact() async {
    try {
      isContactLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getContacts,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': 1,
        },
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Contacts c = Contacts.fromJson(data);
          userContacts.value = c;
          isContactLoading.value = false;
        }
      } else {
        isContactLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        isContactLoading.value = false;
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        isContactLoading.value = false;
      }
    }
  }

  ///Transfer info
  final countrySearchController = TextEditingController().obs;
  final sendMoneyController = TextEditingController().obs;
  final tagController = TextEditingController().obs;
  final amountFormKey = GlobalKey<FormState>();

  RxString selectedCurrency = ''.obs;
  RxString selectedCountryCode = ''.obs;

  RxString tempSelectedCurrency = ''.obs;
  RxString tempSelectedCountryCode = ''.obs;

  RxString sendMoneyCountryCurrency = 'USD'.obs;
  RxString sendMoneyCountryCode = 'US'.obs;

  RxString recipientAmount = ''.obs;

  RxBool isTransferInfoSelected = false.obs;

  RxInt selectedCountryIndex = (-1).obs;
  RxBool isCountrySearchEnable = false.obs;
  RxList<CountryModel> searchCountryData = <CountryModel>[].obs;

  RxString displayTransferAmount = ''.obs;
  RxString displayFee = ''.obs;
  RxList<String> displayTags = <String>[].obs;

  RxList<String> tags = <String>[].obs;

  ///Payment method
  RxBool isPaymentMethodLoading = true.obs;
  RxInt debitCardListIndex = (-1).obs;
  RxInt bankListIndex = (-1).obs;
  RxBool isMozaicWalletSelected = false.obs;
  final Rx<PaymentWallet> _paymentWallet = PaymentWallet().obs;

  Rx<PaymentWallet> get paymentWallet => _paymentWallet;
  RxList<PayoutMethods> paymentList = RxList.empty();
  RxList<PayoutMethods> paymentListBank = RxList.empty();
  RxList<PayoutMethods> paymentListCard = RxList.empty();
  PayoutMethods? selectedPaymentMethod;
  PayoutMethods? tempSelectedMethod;
  RxBool isTempMethodSelected = false.obs;
  RxBool isPaymentMethodSelected = false.obs;

  updateCardOrBank(PayoutMethods value) {
    selectedPaymentMethod = value;
    update();
  }

  Future<void> getWalletPaymentMethods() async {
    try {
      isPaymentMethodLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getWalletPaymentMethods,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          paymentWallet.value = PaymentWallet.fromJson(data);
          if (paymentWallet.value.payoutMethods != null) {
            paymentList.value =
                paymentWallet.value.payoutMethods!.reversed.toList();
            paymentListCard.value = paymentList
                .where((element) => element.payoutMethodType == 'Card')
                .toList();
            paymentListBank.value = paymentList
                .where((element) => element.payoutMethodType == 'BankAccount')
                .toList();
          }
        }
      }
      isPaymentMethodLoading.value = false;
    } on DioException catch (dioErr) {
      isPaymentMethodLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isPaymentMethodLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  ///Send payment
  RxBool isPushPaymentLoading = false.obs;
  RxBool isSuccessful = false.obs;

  final Rx<TransferDetailModel> _transferPayment = TransferDetailModel().obs;

  Rx<TransferDetailModel> get transferPayment => _transferPayment;

  Rx<TransferDetailModel> transferDetailModel = TransferDetailModel().obs;

  Future<void> pushPayment() async {
    isPushPaymentLoading.value = true;
    Map<String, dynamic> reqData = {
      'amount': {
        'currency': 'USD',
        'quantity': double.parse(recipientAmount.value)
      },
      'fee_direction': 'default',
      'to': {
        'name': selectedContactDisplayName.value,
        'point_of_contact': selectedContactEmail.value
      }
    };
    final response = await _apiServices.post(
      endPoint: ApiEndpoints.singlePaymentPush,
      reqData: reqData,
    );
    Log.d('pushPayment() paymentResult ==== $response');

    if (response != null) {
      if (response.statusCode == 200) {
        isSuccessful.value = response.data['transaction_id'] != null;
        Log.d('Status ---- ${isSuccessful.value}');
        if (isSuccessful.value) {
          transferPayment.value = TransferDetailModel.fromJson(response.data);
          transferDetailModel.value = transferPayment.value;
          // Log.d('Response ------ ${jsonEncode(transferDetailModel.value)}');
          Get.offAllNamed('/payment-flow-status-view');
        }
        isPushPaymentLoading.value = false;

        await analytics.logEvent(
            eventType: AnalyticsEventType.attemptPayment,
            parameters: {
              'tenantId': authService.user.value.tenantId,
              'amount': sendMoneyController.value.text.replaceAll(',', ''),
              'currency_': 'USD',
              'payment_method': setPaymentMethodsController
                  .paymentMethodList[0].paymentMethodType,
              'transaction_id': transferPayment.value.transactionId,
              'payment_status':
                  response.statusCode!.toString() + 'Succeed_transaction',
            });

        await analytics.logEvent(
            eventType: AnalyticsEventType.transactionCompleted,
            parameters: {
              'tenantId': authService.user.value.tenantId,
              'amount': sendMoneyController.value.text.replaceAll(',', ''),
              'currency_': 'USD',
              'payment_method': setPaymentMethodsController
                  .paymentMethodList[0].paymentMethodType,
              'transaction_id': transferPayment.value.transactionId,
              'payment_status':
                  response.statusCode!.toString() + 'Succeed_transaction',
            });
      } else {
        isPushPaymentLoading.value = false;
        await analytics.logEvent(
            eventType: AnalyticsEventType.transactionFailed,
            parameters: {
              'tenantId': authService.user.value.tenantId,
              'amount': sendMoneyController.value.text.replaceAll(',', ''),
              'currency_': 'USD',
              'payment_method': setPaymentMethodsController
                  .paymentMethodList[0].paymentMethodType,
              'transaction_id': 'Fail_transaction',
              'payment_status':
                  response.statusCode!.toString() + 'Fail_transaction',
            });

        await analytics.logEvent(
            eventType: AnalyticsEventType.attemptPayment,
            parameters: {
              'tenantId': authService.user.value.tenantId,
              'amount': sendMoneyController.value.text.replaceAll(',', ''),
              'currency_': 'USD',
              'payment_method': setPaymentMethodsController
                  .paymentMethodList[0].paymentMethodType,
              'transaction_id': transferPayment.value.transactionId,
              'payment_status':
                  response.statusCode!.toString() + 'Fail_transaction',
            });
      }
    } else {
      isPushPaymentLoading.value = false;
      await analytics.logEvent(
          eventType: AnalyticsEventType.transactionFailed,
          parameters: {
            'tenantId': authService.user.value.tenantId,
            'amount': sendMoneyController.value.text.replaceAll(',', ''),
            'currency_': 'USD',
            'payment_method': setPaymentMethodsController
                .paymentMethodList[0].paymentMethodType,
            'transaction_id': 'Fail_transaction',
            'payment_status': 'Fail_transaction',
          });
    }
  }

  ///Calculate fees
  RxBool isFeesCalculating = false.obs;
  RxString selectedFee = 'includeTheFee'.tr.obs;
  RxString includedFeeAmount = '0.0'.obs;
  List<String> feesList = ['donTIncludeTheFee', 'includeTheFee'];

  Future<void> calculateFees({
    required String name,
    required String email,
    required double amount,
    required String currency,
  }) async {
    isFeesCalculating.value = true;
    /*
    For fee_direction parameter
      /// <summary>
      /// Use the platform default fee direction which is to the Payee
      /// </summary>

      "default",
      /// <summary>
      /// Fees are charged to the Payer
      /// </summary>
      "payer",

      /// <summary>
      /// Fees are charged to the Payee
      /// </summary>
      "payee",

      /// <summary>
      /// Fees are split equally between Payer and Payee.
      /// Any remaineder is paid by the Payee
      /// </summary>
      "split"
     */
    Map<String, dynamic> reqData = {
      'amount': {'quantity': amount, 'currency': currency},
      'fee_direction': 'default',
      'to': {'name': name, 'point_of_contact': email}
    };
    final data = await _apiServices.post(
      endPoint: ApiEndpoints.calculateFees,
      reqData: reqData,
    );
    if (data != null) {
      if (data.statusCode == 200) {
        includedFeeAmount.value =
            data.data['LineItems'][0]['amount']['quantity'].toString();
        Log.d('Fees ----- ${includedFeeAmount.value}');
        isFeesCalculating.value = false;
      } else {
        isFeesCalculating.value = false;
      }
    } else {
      isFeesCalculating.value = false;
    }
  }
}
