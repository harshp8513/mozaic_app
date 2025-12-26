import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/passwordless_auth_view.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

import '../../../routes/app_pages.dart';
import '../controllers/passwordless_auth_controller.dart';

class PasswordLessAuthLoginView extends StatefulWidget {
  const PasswordLessAuthLoginView({Key? key}) : super(key: key);

  @override
  State<PasswordLessAuthLoginView> createState() => _PasswordLessAuthLoginState();
}

class _PasswordLessAuthLoginState extends State<PasswordLessAuthLoginView> {
  final _c = Get.put(PasswordLessAuthController());

  bool fromWaitList = false;

  @override
  void initState() {
    _c.errorText.value = false;
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PasswordLessAuthLogin');
    _c.loginEmail.value.clear();
    fromWaitList = Get.parameters['fromWaitlist'] == 'true';
  }

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: false,
        actions: [
          KeyboardActionsItem(
            focusNode: _c.isSms.isFalse ? _c.emailNode : _c.phoneNode,
          ),
        ]);
  }

  @override
  Widget build(BuildContext context) {
    String isFromLogout = Get.parameters['isFromLogout'].toString();
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      body: Obx(
        () => Stack(
          children: [
            Image.asset(
              AppImages.appBackground,
              fit: BoxFit.cover,
              width: kWidth,
              height: kHeight,
            ),
            Theme(
              data: keyboardToolbarTheme(context),
              child: KeyboardActions(
                tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                config: _buildConfig(context),
                child: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: isFromLogout != 'true'
                              ? IconButton(
                                  onPressed: () {
                                    _c.loginEmail.value.clear();
                                    _c.loginPhone.value.clear();
                                    _c.isSms.value = false;
                                    _c.errorText.value = false;
                                    _c.onTabBarChanged(0);
                                    if (fromWaitList) {
                                      Get.offAll(() => Auth0SignUpView());
                                    } else {
                                      Get.back();
                                    }
                                  },
                                  icon: SizedBox(
                                    height: 30.w,
                                    width: 30.w,
                                    child: Image.asset(
                                      AppImages.back,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                )
                              : SizedBox(height: 25.w),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              'signin'.tr,
                              style: interTextStyle.copyWith(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 24.sp),
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Form(
                              key: _c.loginFormKey.value,
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 20.0),
                                child: Column(children: [
                                  CustomTextFormField(
                                    controller: _c.loginEmail.value,
                                    focusNode: _c.emailNode,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                    ],
                                    textInputAction: TextInputAction.done,
                                    textCapitalization: TextCapitalization.none,
                                    labelText: 'email'.tr,
                                    hintText: 'johnsmith@gmail.com',
                                    keyboardType: TextInputType.emailAddress,
                                    errorStyle: errorTextStyle.copyWith(
                                      fontSize: 0,
                                      fontWeight: FontWeight.w100,
                                    ),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF364670),
                                        width: 2.0,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF364670),
                                        width: 2.0,
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF364670),
                                        width: 2.0,
                                      ),
                                    ),
                                    onFieldSubmitted: (value) {
                                      _c.sendOtp(false);
                                    },
                                    textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                    labelStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return '';
                                      } else if (value.isValidEmail() == false) {
                                        return ''.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                  Obx(() => _c.errorText.value
                                      ? Padding(
                                          padding: const EdgeInsets.only(top: 4, right: 50),
                                          child: RichText(
                                              textAlign: TextAlign.start,
                                              text: TextSpan(
                                                  text: 'pleaseEnterValidEmailOrApply'.tr,
                                                  style: interTextStyle.copyWith(
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: 14.sp,
                                                      color: AppColors.closeAccountColor,
                                                      decoration: TextDecoration.none),
                                                  children: <TextSpan>[
                                                    TextSpan(
                                                        text: 'privatePreview'.tr + ' ',
                                                        style: interTextStyle.copyWith(
                                                            fontSize: 14.sp,
                                                            fontWeight: FontWeight.w700,
                                                            color: AppColors.closeAccountColor,
                                                            decorationStyle: TextDecorationStyle.solid,
                                                            decoration: TextDecoration.underline),
                                                        recognizer: TapGestureRecognizer()
                                                          ..onTap = () {
                                                            _c.authService.isFromSignup = true;
                                                            _c.isSms.value = false;
                                                            Get.offNamed(Routes.PASSWORD_LESS_AUTH);
                                                            _c.loginEmail.value.clear();
                                                            _c.loginPhone.value.clear();
                                                          })
                                                  ])),
                                        )
                                      : SizedBox.shrink())
                                ]),
                              )),
                          SizedBox(height: 16.h),
                          CustomButton(
                            height: 48.h,
                            elevation: 0,
                            margin: EdgeInsets.only(left: 20.w, right: 20.w),
                            borderSide: const BorderSide(width: 0),
                            buttonLabel: '',
                            gradientDecoration: true,
                            onPressed: () {
                              _c.authService.isFromSignup = false;
                              _c.sendOtp(false);
                              // _c.checkUserExists();
                            },
                            child: Center(
                              child: Text(
                                'signin'.tr,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          SizedBox(height: 16.0.h),
                          Center(child: _signUp()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                AppImages.authBottom,
                fit: BoxFit.cover,
                width: kWidth,
              ),
            ),
            getLoaderBack(_c.isLoading.value),
            getLoader(_c.isLoading.value),
          ],
        ),
      ),
    );
  }

  _signUp() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'dontHaveAnAccount'.tr,
        style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, height: 1.4),
        children: <TextSpan>[
          TextSpan(
            text: '\n' + 'applyNow'.tr,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: const Color(0xFF82F4FB),
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                _c.authService.isFromSignup = true;
                Get.off(PasswordLessAuthView());
                _c.loginEmail.value.clear();
                _c.loginPhone.value.clear();
                _c.isSms.value = false;
              },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _c.errorText.value = false;
    super.dispose();
  }
}
