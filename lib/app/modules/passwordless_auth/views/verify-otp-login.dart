import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/passwordless_auth/controllers/passwordless_auth_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerifyOtpLoginView extends StatefulWidget {
  VerifyOtpLoginView({Key? key}) : super(key: key);

  @override
  State<VerifyOtpLoginView> createState() => _VerifyOtpLoginViewState();
}

class _VerifyOtpLoginViewState extends State<VerifyOtpLoginView> {
  final c = Get.put(PasswordLessAuthController());

  final TextEditingController otpField = TextEditingController();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'VerifyOtpLoginView');
  }

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: false,
        actions: [
          KeyboardActionsItem(
            focusNode: c.otpNode,
          ),
        ]);
  }

  Widget resendCodeSeconds() {
    return RichText(
      textAlign: TextAlign.left,
      text: TextSpan(
        text: 'requestNewOTPCodeIn'.tr,
        style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppColors.secondaryTextColor),
        children: <TextSpan>[
          TextSpan(
            text: '${c.resendSeconds.value} ' +
                (c.resendSeconds.value <= 1 ? 'second'.tr : 'seconds'.tr),
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget resendCodeButton() {
    return RichText(
      textAlign: TextAlign.left,
      text: TextSpan(
        text: 'didNotGetTheCode'.tr,
        style: interTextStyle.copyWith(
            fontSize: 14.sp, fontWeight: FontWeight.w500, height: 1.4),
        children: <TextSpan>[
          TextSpan(
              text: '  ' + 'resendCode'.tr,
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14.sp,
                color: const Color(0xFF82F4FB),
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  c.otp.value.clear();
                  otpField.clear();
                  c.sendOtp(true);
                }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ModalRoute.of(context)!.settings.arguments as Map;
    c.emailOrPhoneValue.value = data['emailORPhone'];
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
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
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () {
                              c.isSms.value = false;
                              c.loginPhone.value.clear();
                              c.isOtpIncorrect.value = false;
                              c.onTabBarChanged(0);
                              Get.back();
                            },
                            icon: SizedBox(
                              height: 30.w,
                              width: 30.w,
                              child: Image.asset(
                                AppImages.back,
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h, width: kWidth),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          c.isSms.isFalse
                              ? 'checkYourEmail'.tr
                              : 'enterYourVerificationCode'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 24.sp,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          'weSentVerificationCode'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          c.emailOrPhoneValue.value,
                          style: interTextStyle.copyWith(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: 24.0,
                          right: 24.0,
                          top: 32.0,
                          bottom: c.isOtpIncorrect.value ? 20 : 16,
                        ),
                        child: Form(
                          key: c.verifyOTPFormKey.value,
                          child: PinCodeTextField(
                            appContext: context,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            length: 6,
                            cursorColor: Colors.white,
                            controller: otpField,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius: BorderRadius.circular(8.w),
                              fieldHeight: 55.h,
                              fieldWidth: 55.w,
                              errorBorderColor: AppColors.closeAccountColor,
                              selectedColor: c.isOtpIncorrect.value
                                  ? AppColors.closeAccountColor
                                  : AppColors.appWhiteColor,
                              inactiveColor: c.isOtpIncorrect.value
                                  ? AppColors.closeAccountColor
                                  : Color(0xFF364670),
                              activeColor: c.isOtpIncorrect.value
                                  ? AppColors.closeAccountColor
                                  : AppColors.appWhiteColor,
                            ),
                            keyboardType: TextInputType.number,
                            onCompleted: (code) {
                              c.otp.value.text = code.trim();
                            },
                            onChanged: (code) {
                              c.isOtpFilled.value = code.length == 6;
                            },
                            beforeTextPaste: (text) {
                              return true;
                            },
                            errorTextSpace: c.isOtpIncorrect.value ? 25 : 16,
                            validator: (value) {
                              if (c.isOtpIncorrect.value) {
                                return 'incorrectCode'.tr;
                              }
                              return null;
                            },
                            autoFocus: true,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: SizedBox(
                          width: kWidth - 48.w,
                          child: c.resendSeconds.value == 0
                              ? resendCodeButton()
                              : resendCodeSeconds(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: CustomButton(
                          height: 48.h,
                          backgroundColor: c.isOtpFilled.isTrue
                              ? AppColors.buttonColor
                              : AppColors.disableButtonColor,
                          elevation: 0,
                          margin: EdgeInsets.only(top: 32.h),
                          borderSide: const BorderSide(width: 0),
                          buttonLabel: '',
                          gradientDecoration: true,
                          onPressed: () {
                            if (c.isOtpFilled.isTrue) {
                              c.verifyOtp();
                            }
                          },
                          child: Center(
                            child: Text(
                              'verifyCode'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: c.isOtpFilled.isTrue
                                    ? Colors.white
                                    : AppColors.disableFontColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Obx(() => c.isLoading.isTrue
                ? const Opacity(
                    opacity: 0.8,
                    child:
                        ModalBarrier(dismissible: false, color: Colors.black),
                  )
                : const Stack()),
            Obx(
              () => c.isLoading.isTrue
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : const Stack(),
            ),
          ],
        ),
      ),
    );
  }
}
