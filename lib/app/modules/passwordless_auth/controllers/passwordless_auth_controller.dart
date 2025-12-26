import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/tokenmodel.dart';
import 'package:mozaic/app/models/usermodel.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class PasswordLessAuthController extends GetxController {
  final apiService = Get.find<ApiServices>();
  final storage = Get.find<StorageService>();
  final authService = Get.find<AuthenticationService>();

  Rx<TextEditingController> email = TextEditingController().obs;
  Rx<TextEditingController> phone = TextEditingController().obs;
  Rx<TextEditingController> otp = TextEditingController().obs;

  Rx<TextEditingController> loginEmail = TextEditingController().obs;
  Rx<TextEditingController> loginPhone = TextEditingController().obs;

  RxBool errorText = false.obs;
  RxString emailOrPhoneValue = ''.obs;

  RxInt tabBarIndex = 0.obs;
  RxBool isOTPSend = false.obs;
  RxBool isLoading = false.obs;
  RxBool isWaitlist = false.obs;
  RxBool isSms = false.obs;
  RxString selectedCountry = '+1'.obs;

  // RxString selectedCountryFlag = '🇺🇸'.obs;
  Rx<Country> country = Country.from(json: {
    'e164_cc': '1',
    'iso2_cc': 'US',
    'e164_sc': 0,
    'geographic': true,
    'level': 1,
    'name': 'United States',
    'example': '2012345678',
    'display_name': 'United States (US) [+1]',
    'full_example_with_plus_sign': '+12012345678',
    'display_name_no_e164_cc': 'United States (US)',
    'e164_key': '1-US-0',
    'capital': 'Washington, D.C.',
    'language': 'English',
    'currency': {'name': 'US Dollar', 'code': 'USD', 'symbol': '\$'},
    'popular_sports': ['American Football', 'Basketball', 'Baseball'],
    'calling_code': '+1',
    'time_zone': 'Multiple Time Zones',
    'region': 'Americas',
    'subregion': 'Northern America',
    'demonym': 'American',
    'internet_tld': '.us',
    'flag_emoji': '🇺🇸'
  }).obs;

  final formKey = GlobalKey<FormState>().obs;
  final verifyOTPFormKey = GlobalKey<FormState>().obs;
  final phoneFormKey = GlobalKey<FormState>().obs;
  final loginFormKey = GlobalKey<FormState>().obs;

  FocusNode emailNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode otpNode = FocusNode();

  RxInt resendSeconds = GlobalConstant.otpResendSeconds.obs;
  Timer? resendTimer;
  RxBool isOtpFilled = false.obs;
  RxBool isOtpIncorrect = false.obs;

  @override
  void onInit() {
    String? isForSms = Get.parameters['isForSms'];
    if (isForSms != null) {
      isSms.value = isForSms == 'true';
    }
    checkNotification();
    super.onInit();
  }

  void checkNotification() {
    if (Platform.isIOS) {
      GlobalConstant.nativeChannel
          .invokeMethod('CheckPermission')
          .then((value) async {
        Log.d('permission is == $value');
        authService.notificationService.isNotificationGranted =
            value == 'granted';
      });
    } else {
      authService.notificationService.checkPermissionStatus();
    }
  }

  void startResendTimer() {
    resendSeconds.value = GlobalConstant.otpResendSeconds;
    resendTimer?.cancel();

    resendTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      resendSeconds.value -= 1;
      if (resendSeconds.value == 0) {
        resendTimer?.cancel();
      }
    });
  }

  String getQueryParams() {
    return isSms.isTrue
        ? GlobalConstant.searchPhoneQuery.replaceAll('!@#',
            '$selectedCountry${toNumericString(loginPhone.value.text.trim())}')
        : GlobalConstant.searchEmailQuery
            .replaceAll('!@#', loginEmail.value.text.trim());
  }

  // https://auth0.com/docs/api/authentication?http#passwordless
  void sendOtp(bool isResend) {
    final formState = authService.isFromSignup
        ? isSms.isTrue
            ? phoneFormKey.value
            : formKey.value
        : loginFormKey.value;
    if (formState.currentState!.validate()) {
      errorText.value = false;
      update();
      isOTPSend.value = true;
      isLoading.value = true;
      Map<String, dynamic> data = {
        'client_id': GlobalConstant.clientId,
        'client_secret': GlobalConstant.clientSecret, // for web applications
        'email': authService.isFromSignup
            ? email.value.text.trim()
            : loginEmail.value.text.trim(), //set for connection=email
        'connection':
            isSms.isTrue ? GlobalConstant.smsType : GlobalConstant.emailType,
        'phone_number':
            '$selectedCountry${toNumericString(authService.isFromSignup ? phone.value.text.trim() : loginPhone.value.text.trim())}', //set for connection=sms
        'send': GlobalConstant.codeTypeOtp, //if left null defaults to link
        'authParams': {
          // any authentication parameters that you would like to add
          'scope': GlobalConstant.scope,
        }
      };

      Map<String, dynamic> dataUpdated = {
        'user_name': authService.isFromSignup
            ? email.value.text.trim()
            : loginEmail.value.text.trim(),
      };
      if (isSms.isTrue) {
        data.remove('email');
      } else {
        data.remove('phone_number');
      }

      Log.d('sendOtp payload ==== $data');
      Log.d('sendOtp payload ==== Updated :: $dataUpdated');

      apiService
          .authPost(
        endPoint: ApiEndpoints.mozaicAuthSendOtp,
        reqData: dataUpdated,
      )
          .then((reqOtpRes) {
        isLoading.value = false;
        startResendTimer();
        if (reqOtpRes != null &&
            reqOtpRes.data != null &&
            reqOtpRes.data['_id'] != null &&
            isResend == false) {
          final route = authService.isFromSignup
              ? Routes.VERIFY_OTP
              : Routes.VERIFY_OTP_LOGIN;
          Get.toNamed(route, arguments: {
            'emailORPhone': authService.isFromSignup
                ? isSms.isTrue
                    ? '$selectedCountry ${authService.isFromSignup ? phone.value.text.trim() : loginPhone.value.text.trim()}'
                    : email.value.text.trim()
                : tabBarIndex.value == 0
                    ? loginEmail.value.text
                    : '+${country.value.phoneCode} ${authService.isFromSignup ? phone.value.text : loginPhone.value.text}',
          });
        }
      }).catchError((error) {
        isLoading.value = false;
        Log.d('ERROR :: ${error.toString()}');
        // if (error.toString() == 'User is blocked') {
        if (error?.toString().contains('(10010)') ?? false) {
          Get.toNamed(Routes.BLOCKED_USER_VIEW);
          return true;
        }
        if (error is DioException && error.response?.data['message'] != null) {
          showErrorDialog(error.response!.data['message']);
        } else {
          showErrorDialog(error.toString());
        }
      });
    } else {
      errorText.value = true;
      emailNode.requestFocus();
      update();
    }
  }

  void verifyOtp() {
    if (isOTPSend.isTrue) {
      isLoading.value = true;

      Map<String, dynamic> data = {
        'grant_type': GlobalConstant.grantType,
        'client_id': GlobalConstant.clientId,
        'client_secret': GlobalConstant.clientSecret,
        // for web applications
        'otp': otp.value.text.trim(),
        'realm':
            isSms.isTrue ? GlobalConstant.smsType : GlobalConstant.emailType,
        //email or sms
        'username': isSms.isTrue
            ? '$selectedCountry${toNumericString(authService.isFromSignup ? phone.value.text : loginPhone.value.text)}'
            : authService.isFromSignup
                ? email.value.text
                : loginEmail.value.text,
        // email or phone-number
        'scope': GlobalConstant.scope,
        'redirect_uri': Platform.isAndroid
            ? GlobalConstant.androidRedirectUri
            : GlobalConstant.iOSRedirectUri,
        // according to iOS and Android
        'audience': GlobalConstant.audience
      };

      Map<String, dynamic> dataUpdated = {
        'user_name': isSms.isTrue
            ? '$selectedCountry${toNumericString(authService.isFromSignup ? phone.value.text : loginPhone.value.text)}'
            : authService.isFromSignup
                ? email.value.text
                : loginEmail.value.text,
        'verification_code': otp.value.text.trim(),
      };

      Log.d('verifyOtp payload ==== $data');
      Log.d('verifyOtp payload ==== Updated :: $dataUpdated');

      apiService
          .authPost(
              endPoint: ApiEndpoints.mozaicAuthVerifyOtp, reqData: dataUpdated)
          .then((verifyOtpRes) async {
        if (verifyOtpRes != null && verifyOtpRes.data != null) {
          Map<String, dynamic> data = <String, dynamic>{};
          data['scope'] = verifyOtpRes.data['scope'] ?? '';
          data['expiresInTimestamp'] =
              verifyOtpRes.data['expiresInTimestamp'] ?? '0';
          data['expiresIn'] = verifyOtpRes.data['expires_in'].toString();
          data['idToken'] = verifyOtpRes.data['id_token'] ?? '';
          data['accessToken'] = verifyOtpRes.data['access_token'] ?? '';
          data['tokenType'] = verifyOtpRes.data['token_type'] ?? '';
          data['refreshToken'] = verifyOtpRes.data['refresh_token'] ?? '';

          parseLoginResponse(data);
        }
      }).catchError((error) {
        isLoading.value = false;
        Log.d('showErrorDialog :: ${error}');
        showErrorDialog(error!);
        isOtpIncorrect.value = true;
        // showErrorDialog((error as DioException).message!);
      });
    }
    // }
  }

  void parseLoginResponse(Map<String, dynamic> data) async {
    TokenModel token = TokenModel.fromJson(data);
    final userProfile = await apiService.getAuth0(
        endPoint: ApiEndpoints.getAuth0UserProfile, token: token.accessToken);
    Map<String, dynamic> userDetails = json.decode(userProfile.toString());
    // Store token details into SharedPreferences
    storage.writeString(
        key: StorageKey.auth0TokenData, value: jsonEncode(data));
    authService.user = UserModel.fromJson(userDetails).obs;
    String tokenValue = token.accessToken;
    storage.writeString(key: StorageKey.bearerToken, value: tokenValue);
    final success = await Future.wait([
      authService.getTenant(),
      authService.getTenant(),
      authService.getTaskList(),
    ]);
    bool checkStatus =
        await authService.hasPaymentsOrContracts(isWaitlist.value);
    if (checkStatus) {
      if (success[1]) {
        if (authService.isFromSignup) {
          if (authService.isOnboarded.isTrue) {
            authService.isFromSignup = false;
            authService.isIdentified = false;
            Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
          } else {
            authService.isFromSignup = true;
            authService.isIdentified = false;
            Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
          }
        } else {
          authService.isFromSignup = false;
          Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
        }
      } else {
        isLoading.value = false;
        Get.offAll(const Auth0SignUpView());
      }
    }
  }

  void onTabBarChanged(int value) async {
    tabBarIndex.value = value;
    Timer(const Duration(milliseconds: 300), () {
      isSms.value = value == 1;
    });
  }
}
