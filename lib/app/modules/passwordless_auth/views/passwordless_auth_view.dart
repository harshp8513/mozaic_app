import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/passwordless-auth-login.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

import '../controllers/passwordless_auth_controller.dart';

class PasswordLessAuthView extends StatefulWidget {
  const PasswordLessAuthView({Key? key}) : super(key: key);

  @override
  State<PasswordLessAuthView> createState() => _PasswordLessAuthState();
}

class _PasswordLessAuthState extends State<PasswordLessAuthView>
    with SingleTickerProviderStateMixin {
  final _c = Get.put(PasswordLessAuthController());
  bool fromWaitList = false;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PasswordLessAuthView');
    _c.email.value.clear();

    fromWaitList = Get.parameters['fromWaitlist'] == 'true';
  }

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: false,
        actions: [
          KeyboardActionsItem(
            focusNode: _c.emailNode,
          ),
        ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
                            child: IconButton(
                              onPressed: () {
                                _c.loginEmail.value.clear();
                                _c.loginPhone.value.clear();
                                _c.email.value.clear();
                                _c.isSms.value = false;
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
                            )),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              'createAnAccount'.tr,
                              textAlign: TextAlign.left,
                              style: interTextStyle.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 24.sp,
                                height: 1.35,
                              ),
                            ),
                          ),
                          SizedBox(height: 28.h),
                          Form(
                            key: _c.formKey.value,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 20.0),
                              child: CustomTextFormField(
                                controller: _c.email.value,
                                focusNode: _c.emailNode,
                                onFieldSubmitted: (value) {
                                  _c.sendOtp(false);
                                },
                                textInputAction: TextInputAction.done,
                                textCapitalization: TextCapitalization.none,
                                labelText: 'email'.tr,
                                hintText: 'johnsmith@gmail.com',
                                inputFormatters: [
                                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                ],
                                keyboardType: TextInputType.emailAddress,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 16.sp),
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
                                maxLines: 1,
                                textStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                labelStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'pleaseEnterEmail'.tr;
                                  } else if (value.isValidEmail() == false) {
                                    return 'pleaseEnterValidEmail'.tr;
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          CustomButton(
                            height: 48.h,
                            margin: EdgeInsets.only(left: 20.w, right: 20.w),
                            elevation: 0,
                            borderSide: const BorderSide(width: 0),
                            buttonLabel: '',
                            gradientDecoration: true,
                            onPressed: () {
                              _c.sendOtp(false);
                            },
                            child: Text(
                              'signup'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          SizedBox(height: 16.h),
                          _signIn(),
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

  _signIn() {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          text: 'alreadyHaveAccount'.tr,
          style: interTextStyle.copyWith(
              fontSize: 14.sp, fontWeight: FontWeight.w500, height: 1.4),
          children: <TextSpan>[
            TextSpan(
              text: '\n' + 'signin'.tr,
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                color: const Color(0xFF82F4FB),
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  _c.authService.isFromSignup = false;
                  // Get.toNamed('/passwordless-auth-login');
                  Get.off(PasswordLessAuthLoginView());
                  _c.loginEmail.value.clear();
                  _c.loginPhone.value.clear();
                },
            ),
          ],
        ),
      ),
    );
  }
  @override
  void dispose() {
    _c.errorText.value = false;
    _c.email.value.clear();
    super.dispose();
  }
}
