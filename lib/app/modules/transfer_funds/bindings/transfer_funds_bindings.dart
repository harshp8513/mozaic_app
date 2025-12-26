import 'package:get/get.dart';
import 'package:mozaic/app/modules/transfer_funds/controller/transfer_funds_controller.dart';

class TransferFundsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TransferFundsController>(() => TransferFundsController());
  }
}
