import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/country_model.dart';
import 'package:mozaic/app/models/paymentmethodsmodel.dart';
import 'package:mozaic/app/models/search_contact_model.dart';
import 'package:mozaic/app/models/transfer_detail_model.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/transaction_detail_controller.dart';
import 'package:mozaic/app/modules/payment_tab/views/amount_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/contact_list_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/transfer_detail_view.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class SendMoneyController extends GetxController {
  RxInt currentPageIndex = 0.obs;
  final pageController = PageController(initialPage: 0).obs;
  RxDouble pageProgressValue = 0.0.obs;
  final searchController = TextEditingController().obs;

  FocusNode amountNode = FocusNode();
  final analytics = FirebaseAnalyticsService.instance;
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());
  final _paymentController = Get.find<PaymentTabController>();

  final storage = Get.find<StorageService>();
  RxList outgoingTransactions = RxList.empty();

  @override
  Future<void> onInit() async {
    // TODO: implement onInit
    super.onInit();
    FireBaseAnalytics.logEvent(page: 'AmountViewPayment');
    RxDouble val = (1 / pages.length).obs;
    pageProgressValue.value = val.value;
    await getContact();
    if (paymentList.isEmpty) {
      getWalletPaymentMethods();
    }

    // 2) Listen for changes in memoController to update the character count
    memoController.addListener(() {
      memoLength.value = memoController.text.length;
    });

    setPaymentMethodsController.getWalletPaymentMethods();

    if (_paymentController.recentTransactionList.isNotEmpty) {
      outgoingTransactions.value = _paymentController.recentTransactionList
          .where((transaction) => transaction.paymentDirection == 'out')
          .toList();

      Log.d('Outgoing transactions count: ${outgoingTransactions.length}');
    }
  }

  List pages = [
    ContactListView(),
    AmountView(),
    TransferDetailView(),
  ];

  double increasePageProgressValue() {
    RxDouble val = (1 / pages.length).obs;
    pageProgressValue.value = pageProgressValue.value + val.value;
    return pageProgressValue.value;
  }

  double decreasePageProgressValue() {
    RxDouble val = (1 / pages.length).obs;
    pageProgressValue.value = pageProgressValue.value - val.value;
    return pageProgressValue.value;
  }

  RxBool isSuccessful = false.obs;

  final Rx<TransferDetailModel> _transferPayment = TransferDetailModel().obs;

  Rx<TransferDetailModel> get transferPayment => _transferPayment;

  Future<void> pushPayment() async {
    Get.closeAllSnackbars();
    try {
      LoadingOverlay.of().show();
      Map<String, dynamic> reqData = {
        'amount': {
          'currency': 'USD',
          'quantity':
              double.parse(sendMoneyController.value.text.replaceAll(',', ''))
          // 'quantity': (double.parse(recipientAmount.value) + double.parse(includedFeeAmount.value))
        },
        'fee_direction': 'default',
        'to': {
          'name': selectedContactDisplayName.value,
          'point_of_contact': selectedContactEmail.value
        },
        'memo': memoController.text.trim(),
      };
      Log.d('Request Body ----- ${jsonEncode(reqData)}');
      final response = await _apiServices.post(
        endPoint: ApiEndpoints.singlePaymentPush,
        reqData: reqData,
      );
      Log.d('pushPayment() paymentResult ==== $response');

      if (response != null) {
        if (response.statusCode == 200) {
          isSuccessful.value = response.data['transaction_id'] != null;
          if (isSuccessful.value) {
            transferPayment.value = TransferDetailModel.fromJson(response.data);
            LoadingOverlay.of().hide();
            Get.offAllNamed('/payment-status-view');
          }
          // authService.user.value.payoutSteps.tasks
          if (outgoingTransactions.length == 0) {
            final createdDate =
                await storage.readString(StorageKey.createdDate);
            final timeDifference = createdDate != null
                ? DateTime.now()
                    .difference(DateTime.parse(createdDate))
                    .inSeconds
                : 0;

            final timeDifferenceInHours = (timeDifference / 3600).round();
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
                eventType: AnalyticsEventType.firstPaymentSuccess,
                parameters: {
                  'tenantId': authService.user.value.tenantId,
                  'signup_to_payment_time': timeDifference.toString(),
                  'amount': sendMoneyController.value.text.replaceAll(',', ''),
                  'currency_': 'USD',
                  'payment_method': setPaymentMethodsController
                      .paymentMethodList[0].paymentMethodType,
                  'transaction_id': transferPayment.value.transactionId,
                  'payment_status':
                      response.statusCode!.toString() + 'Succeed_transaction',
                });
          }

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
          LoadingOverlay.of().hide();
        }
      } else {
        LoadingOverlay.of().hide();
      }
    } on DioException catch (error) {
      LoadingOverlay.of().hide();
      Toast.errorToast(message: error.response!.data[0]['ErrorMessage']);

      await analytics
          .logEvent(eventType: AnalyticsEventType.attemptPayment, parameters: {
        'tenantId': authService.user.value.tenantId,
        'amount': sendMoneyController.value.text.replaceAll(',', ''),
        'currency_': 'USD',
        'payment_method':
            setPaymentMethodsController.paymentMethodList[0].paymentMethodType,
        'transaction_id': transferPayment.value.transactionId,
        'payment_status': 'Fail_transaction',
      });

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
    } catch (error) {
      LoadingOverlay.of().hide();
      if (error != null && error.toString() != '') {
        Toast.errorToast(message: error.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }

      await analytics
          .logEvent(eventType: AnalyticsEventType.attemptPayment, parameters: {
        'tenantId': authService.user.value.tenantId,
        'amount': sendMoneyController.value.text.replaceAll(',', ''),
        'currency_': 'USD',
        'payment_method':
            setPaymentMethodsController.paymentMethodList[0].paymentMethodType,
        'transaction_id': transferPayment.value.transactionId,
        'payment_status': 'Fail_transaction',
      });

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

  ///Contact list view
  final Rx<Contacts> _userContacts = Contacts().obs;

  Rx<Contacts> get userContacts => _userContacts;
  RxBool isLoading = false.obs;
  RxBool isSearchEnable = false.obs;
  RxBool isNewContact = false.obs;
  final _apiServices = Get.find<ApiServices>();
  RxString selectedContactEmail = ''.obs;
  RxString selectedContactImage = ''.obs;
  RxBool isFirstPayment = false.obs;
  RxString selectedContactDisplayName = ''.obs;

  RxList<SearchContactModel> searchData = <SearchContactModel>[].obs;
  final authService = Get.find<AuthenticationService>();

  RxBool isNewEmailValid = true.obs;

  Future<void> getContact() async {
    try {
      isLoading.value = true;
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
          Contacts contacts = Contacts.fromJson(data);
          userContacts.value = contacts;
          isLoading.value = false;
        }
      } else {
        isLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        isLoading.value = false;
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        isLoading.value = false;
      }
    }
  }

  ///Amount View
  final amountFormKey = GlobalKey<FormState>();
  final sendMoneyController = TextEditingController().obs;
  final countrySearchController = TextEditingController().obs;
  // 1) Add a memo TextEditingController and an Rx for length
  final memoController = TextEditingController();
  var memoLength = 0.obs;

  RxString sendMoneyCountryCurrency = 'USD'.obs;
  RxString sendMoneyCountryCode = 'US'.obs;

  RxString recipientAmount = ''.obs;

  RxString selectedCurrency = ''.obs;
  RxString selectedCountryCode = ''.obs;

  RxString tempSelectedCurrency = ''.obs;
  RxString tempSelectedCountryCode = ''.obs;

  RxBool isCountrySearchEnable = false.obs;
  RxList<CountryModel> searchCountryData = <CountryModel>[].obs;

  RxBool isFeesCalculating = false.obs;
  RxString selectedFee = 'payer'.obs;
  RxString includedFeeAmount = '0.0'.obs;
  RxString includedFeeDisplayAmount = '0.0'.obs;

  Future<void> calculateFees({
    required String name,
    required String email,
    required double amount,
    required String currency,
  }) async {
    isFeesCalculating.value = true;
    LoadingOverlay.of().show();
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
    try {
      final data = await _apiServices.post(
        endPoint: ApiEndpoints.calculateFees,
        reqData: reqData,
      );
      if (data != null) {
        if (data.statusCode == 200) {
          includedFeeAmount.value =
              data.data['LineItems'][0]['amount']['quantity'].toString();
          includedFeeDisplayAmount.value = data.data['LineItems'][0]['amount']
                  ['localized_formatted_quantity']
              .toString();
          if (selectedFee.value == 'recipient') {
            recipientAmount.value = (double.parse(
                        sendMoneyController.value.text.replaceAll(',', '')) -
                    double.parse(includedFeeAmount.value))
                .toString();
            Log.d('Recipient amount ----- ${recipientAmount.value}');
          } else {
            recipientAmount.value =
                double.parse(sendMoneyController.value.text.replaceAll(',', ''))
                    .toStringAsFixed(2);
            Log.d('NON');
          }
          Log.d('Fees ----- ${includedFeeAmount.value}');
          isFeesCalculating.value = false;
          LoadingOverlay.of().hide();
        } else {
          isFeesCalculating.value = false;
          LoadingOverlay.of().hide();
        }
      } else {
        isFeesCalculating.value = false;
        LoadingOverlay.of().hide();
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      isFeesCalculating.value = false;
      Log.d('Error --- $dioErr');
      LoadingOverlay.of().hide();
      Future.delayed(const Duration(microseconds: 500), () {
        Toast.errorToast(
          message: dioErr.toString(),
        );
      });
    }
    catch (err) {
      isLoading.value = false;
      isFeesCalculating.value = false;
      Log.d('Error --- $err');
      LoadingOverlay.of().hide();
      Future.delayed(const Duration(microseconds: 500), () {
        Toast.errorToast(
          message: err.toString(),
        );
      });
    }
  }

  ///Payment method view
  final Rx<PaymentWallet> _paymentWallet = PaymentWallet().obs;
  RxBool isFromPaymentsFlow = true.obs;

  Rx<PaymentWallet> get paymentWallet => _paymentWallet;
  RxList<PaymentMethods> paymentList = RxList.empty();

  Future<void> getWalletPaymentMethods() async {
    try {
      isLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getWalletPaymentMethods,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          paymentWallet.value = PaymentWallet.fromJson(data);
          paymentList.value = paymentWallet.value.paymentMethods!
              .where((value) => value.defaultForCurrency!)
              .toList();
          if (paymentList.length >= 1) {
            authService.user.value.payoutSteps.tasks[1].status = true;
            await authService.updateTaskStatus(1);
          }
        }
      }
      isLoading.value = false;
    } on DioException catch (dioErr) {
      isLoading.value = false;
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
      isLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }
}
