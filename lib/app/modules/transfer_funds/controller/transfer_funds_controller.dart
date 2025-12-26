import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/withdraw_payment_model.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

import '../../../data/global_constant.dart';
import '../../../data/log.dart';
import '../../../models/paymentmethodsmodel.dart';
import '../../../services/api_services/api_services.dart';

class TransferFundsController extends GetxController {
  @override
  void onInit() {
    getData();
    getWalletPaymentMethods();
    super.onInit();
  }

  RxList<CardModel> cardList = <CardModel>[].obs;

  RxInt debitCardListIndex = (-1).obs;
  RxInt bankListIndex = (-1).obs;
  RxBool isLoading = false.obs;
  RxBool isFundsAvailable = true.obs;

  final Rx<PaymentWallet> _paymentWallet = PaymentWallet().obs;

  Rx<PaymentWallet> get paymentWallet => _paymentWallet;
  RxList<PaymentMethods> paymentList = RxList.empty();
  RxList<PayoutMethods> payoutList = RxList.empty();
  RxList<PayoutMethods> paymentListBank = RxList.empty();
  RxList<PayoutMethods> paymentListCard = RxList.empty();

  PayoutMethods? selectedPaymentMethod;
  PayoutMethods? tempSelectedMethod;

  final storage = Get.find<StorageService>();
  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();

  updateCardOrBank(PayoutMethods value) {
    selectedPaymentMethod = value;
    update();
  }

  getData() async {
    List<String?> data =
        await storage.readListString(StorageKey.creditCardData) ?? [];
    cardList.value =
        data.map((e) => CardModel.fromJson(jsonDecode(e ?? ''))).toList();
    update();
    cardList.refresh();
    update();
  }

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
          if (paymentWallet.value.paymentMethods != null) {
            paymentList.value = paymentWallet.value.paymentMethods!
                .where((value) => value.defaultForCurrency!)
                .toList();
            payoutList.value = paymentWallet.value.payoutMethods!
                .where((value) => value.defaultForCurrency!)
                .toList();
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

  final Rx<WithdrawPaymentModel> _withdrawAmount = WithdrawPaymentModel().obs;
  Rx<WithdrawPaymentModel> get withdrawAmount => _withdrawAmount;

  Future<void> transferFunds() async {
    try {
      LoadingOverlay.of().show();
      dynamic reqData = {
        'amount': {
          'currency': 'USD',
          // 'quantity': '2',
          'quantity': authService.user.value.balance!.available.toString(),
        },
        'wallet_key': 'stripe-us',
        'external_id': payoutList[0].externalId ?? '',
      };
      Log.d('Request Body ----- ${jsonEncode(reqData)}');
      final response = await _apiServices.post(
        endPoint: ApiEndpoints.withdrawPayment,
        reqData: reqData,
      );
      Log.d('response :: ${response}');
      if (response != null) {
        Log.d('response :: if :: ${response}');
        if (response.statusCode == 200) {
          var data = response.data;
          withdrawAmount.value = WithdrawPaymentModel.fromJson(data);
          LoadingOverlay.of().hide();
          Get.toNamed(Routes.TRANSFER_FUNDS_STATUS);
        } else {
          Log.d('response :: else :: ${response}');
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Log.d('response :: else 2 :: ${response}');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } catch (err) {
      Log.d('response :: ${err}');
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }
}

class CardModel {
  int? cardNumber;
  String? expDate;
  bool? isSelected;

  CardModel({this.cardNumber, this.expDate, required this.isSelected});

  Map<String, dynamic> toJson() => {
        'cardNumber': cardNumber,
        'expDate': expDate,
        'isSelected': isSelected,
      };

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
        cardNumber: json['cardNumber'],
        expDate: json['expDate'],
        isSelected: json['isSelected'],
      );
}
