import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/paymentmethodsmodel.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

import '../../../data/global_constant.dart';
import '../../../models/paymentmodemodel.dart' as PayMethod;
import '../../../services/api_services/api_services.dart';

class PaymentMethodsController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<PayMethod.PaymentMethod> payMethodList = RxList.empty();
  final _apiServices = Get.find<ApiServices>();
  RxString payType = ''.obs;
  final Rx<PaymentWallet> _paymentWallet = PaymentWallet().obs;

  Rx<PaymentWallet> get paymentWallet => _paymentWallet;

  RxList<PaymentMethods> paymentMethodsList = RxList.empty();
  RxList<PayoutMethods> payoutMethodsList = RxList.empty();
  RxList<dynamic> paymentList = RxList.empty();

  final authService = Get.find<AuthenticationService>();

  @override
  void onInit() {
    super.onInit();
    payType.value = Get.arguments[0];
    if (payType.value == 'PaymentMethod') {
      payType.value = 'paymentMethod'.tr;
    } else {
      payType.value = 'Payout Method';
    }

    getWalletPaymentMethods();
    getPayMethod();
  }

  void getPayMethod() {
    payMethodList = RxList.empty();
    payMethodList.addAll([
      PayMethod.PaymentMethod(
          title: 'debitCard'.tr,
          subtitle: 'receiveYourPaymentInstantly'.tr,
          image: AppImages.debitCardPng),
      PayMethod.PaymentMethod(
          title: 'plaidBankLink'.tr,
          subtitle: '',
          image: AppImages.bankLinkPng),
      PayMethod.PaymentMethod(
          title: 'bankAccount'.tr,
          subtitle: 'enterBankInformationManually'.tr,
          image: AppImages.bankPng),
      PayMethod.PaymentMethod(
          title: 'paypal'.tr,
          subtitle: 'comingSoon'.tr,
          image: AppImages.paypalPng,
          comingSoon: true),
    ]);
  }

  Future<void> getWalletPaymentMethods() async {
    try {
      // String setPay;
      // if(payType.value=="Payment Method"){
      //   setPay = "paymentMethods";
      // }else{
      //   setPay = "payoutMethods";
      // }
      isLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getWalletPaymentMethods,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          paymentWallet.value = PaymentWallet.fromJson(data);
          Log.d('paymentList---- $paymentList, $data');
          if (payType.value == 'paymentMethod'.tr) {
            if (paymentWallet.value.paymentMethods != null) {
              paymentList.value =
                  paymentWallet.value.paymentMethods!.reversed.toList();
            }
          } else {
            if (paymentWallet.value.payoutMethods != null) {
              paymentList.value =
                  paymentWallet.value.payoutMethods!.reversed.toList();
            }
          }
          isLoading.value = false;
        } else {
          isLoading.value = false;
        }
      } else {
        isLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
      if (err != null) {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }
}
