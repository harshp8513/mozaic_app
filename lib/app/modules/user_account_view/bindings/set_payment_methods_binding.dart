import 'package:get/get.dart';

import '../controllers/set_payment_methods_controller.dart';

class SetPaymentMethodsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SetPaymentMethodsController>(
      () => SetPaymentMethodsController(),
    );
  }
}
