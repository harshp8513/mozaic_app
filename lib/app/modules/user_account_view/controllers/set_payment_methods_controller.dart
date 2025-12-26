import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/utils.dart';
import '../../../data/global_constant.dart';
import '../../../data/log.dart';
import '../../../models/paymentmethodsmodel.dart';
import '../../../services/api_services/api_services.dart';
import '../../../services/authentication_service/authentication_service.dart';

class SetPaymentMethodsController extends GetxController {
  final Rx<PaymentWallet> _paymentWallet = PaymentWallet().obs;
  Rx<PaymentWallet> get paymentWallet => _paymentWallet;
  RxList<PaymentMethods> paymentMethodList = RxList.empty();
  RxBool isLoading = false.obs;


  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();


  @override
  void onInit() {
    super.onInit();
    getWalletPaymentMethods();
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
          paymentMethodList.value = paymentWallet.value.paymentMethods!.where((value) => value.defaultForCurrency!).toList();
          if (paymentMethodList.length >= 1) {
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
