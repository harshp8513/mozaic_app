import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationService extends GetxService {
  late SharedPreferences _sharedPreferences;

  // final RxString _langCode = "en_US".obs;
  final RxString _langCode = Platform.localeName.obs;

  RxString get langCode => _langCode;

  @override
  void onInit() async {
    _langCode.value = setLangCode(_langCode.value);
    await initLocaleServices();
    Get.updateLocale(Locale(langCode.value));

    super.onInit();
  }

  String setLangCode(String langCode) {
    final String code = convertLocale(langCode);
    switch (code) {
      case 'en':
      case 'es':
        return code;
      default:
        return 'en_US';
    }
  }

  Future<void> initLocaleServices() async {
    Log.d('initLocaleServices() called');
    _sharedPreferences = await SharedPreferences.getInstance();
    bool isLocaleContains = _sharedPreferences.containsKey('lang');
    if (isLocaleContains) {
      ///get locale from prefs
      String storageCode = await getLocaleFromStorage();
      Get.updateLocale(Locale(storageCode));

      await setLocaleToStorage(code: storageCode)
          .then((_) => _langCode.value = storageCode);
      // notifyListeners();
    } else {
      ///if pref don't have any locale the set to en_US
      final String lang = Platform.localeName;
      Get.updateLocale(Locale(lang));
      await setLocaleToStorage(code: lang).then((_) => _langCode.value = lang);
      // notifyListeners();
    }
    if (Platform.isAndroid) {
      setLocaleToNative();
    }
  }

  Future<void> changeLocale(
      {required String languageCode, required BuildContext context}) async {
    final authService = Get.find<AuthenticationService>();
    _langCode.value = languageCode;
    await setLocaleToStorage(code: languageCode);
    Get.updateLocale(Locale(languageCode));
    if (!authService.isFromSignup) {
      // final homeController = Get.find<HomeController>();
      // homeController.getTransaction();
      final paymentController = Get.find<PaymentTabController>();
      paymentController.getTransferPaymentData();
    }
    // notifyListeners();
  }

  Future<void> setLocaleToStorage({required String code}) async {
    _langCode.value = code;
    _sharedPreferences.setString('lang', code);
    // notifyListeners();
    if (Platform.isAndroid) {
      setLocaleToNative();
    }
  }

  Future<String> getLocaleFromStorage() async {
    _sharedPreferences = await SharedPreferences.getInstance();

    String? storageCode = _sharedPreferences.getString('lang');

    if (storageCode == null) {
      ///default set to en_US
      _langCode.value = Platform.localeName;
      Get.updateLocale(Locale(_langCode.value));
      // notifyListeners();
      return _langCode.value;
    } else {
      Get.updateLocale(Locale(storageCode));
      _langCode.value = storageCode;
      // notifyListeners();
      return storageCode;
    }
  }

  void setLocaleToNative() async {
    // await nativeChannel.invokeMethod(GlobalConstant.setLocale, {"langCode": convertLocale(setLangCode(langCode.value))});
  }

  String getSelectedLang() {
    return GlobalConstant
            .langCodes[convertLocale(setLangCode(langCode.value))] ??
        convertLocale(setLangCode(Platform.localeName));
  }

  Locale getCurrentLocale() {
    return Locale(convertLocale(_langCode.value));
  }

  String convertLocale(String code) {
    return code.split('_')[0];
  }
}
