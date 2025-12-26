import 'package:get/get.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';

class PaymentTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaymentTabController>(
      () => PaymentTabController(),
    );
  }
}
