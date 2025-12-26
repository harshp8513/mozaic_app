import 'package:get/get.dart';

import '../controllers/passwordless_auth_controller.dart';

class PasswordLessAuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasswordLessAuthController>(
      () => PasswordLessAuthController(),
    );
  }
}
