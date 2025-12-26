import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/translation/translation_service.dart';

class AccountController extends GetxController {
  final List<String> list = GlobalConstant.langCodes.values.toList();
  final translateService = Get.find<TranslationService>();
  final authService = Get.find<AuthenticationService>();
  Rx<TextEditingController> deleteController = TextEditingController().obs;
  RxBool isLoading = false.obs;
  RxBool isImageUpdated = false.obs;
  final formKey = GlobalKey<FormState>().obs;
  RxBool isPaymentMethodVerified = false.obs;
  RxString isPaymentMethodAdded = ''.obs;

  String getSelectedLang() {
    return translateService.getSelectedLang();
  }

  void setSelectedLang(String lang) {
    if (lang != '') {
      final langCode = GlobalConstant.langCodes.keys.firstWhere(
          (key) => GlobalConstant.langCodes[key] == lang,
          orElse: () => translateService.langCode.value);
      translateService.changeLocale(
          languageCode: langCode, context: Get.context!);
    }
  }

  void onAccountDelete() {
    final formState = formKey.value;
    if (formState.currentState!.validate()) {
      deleteController.value.clear();
      Get.back();
    }
  }

  void refreshProfile() async {
    Log.d('refreshProfile :: ');
    if (await authService.getShouldRefreshProfile()) {
      isImageUpdated = true.obs;
    }
    update();
  }
}
