import 'package:get/get.dart';
import 'package:mozaic/app/models/transactionmodel.dart';

class ContactPaymentDetailController extends GetxController {
  Rx<TransactionDetail> transactionDetail = TransactionDetail().obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    transactionDetail.value = Get.arguments[0];
  }
}
