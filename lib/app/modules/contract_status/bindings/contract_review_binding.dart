import 'package:get/get.dart';

import '../controllers/contract_review_controller.dart';

class ContractReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ContractReviewController>(
      () => ContractReviewController(),
    );
  }
}
