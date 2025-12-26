import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/passwordless_auth/controllers/passwordless_auth_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerifyOtpView extends GetView<PasswordLessAuthController> {
  VerifyOtpView({Key? key}) : super(key: key);


  final c = Get.find<PasswordLessAuthController>();
  final TextEditingController otpField = TextEditingController();

  @override
  Widget build(BuildContext context) {
    FireBaseAnalytics.logEvent(page: 'VerifyOtpView');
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
            InkWell(
              onTap: () => disposeKeyboard(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.only(top: (20 + topInset).h, left: 16.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Get.back(),
                        splashFactory: NoSplash.splashFactory,
                        highlightColor: Colors.transparent,
                        child: Container(
                          padding: EdgeInsets.only(
                              left: 8.w, right: 8.w, top: 8.h, bottom: 8.h),
                          height: 40.h,
                          width: 40.w,
                          child: Image.asset(
                            AppImages.back,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            left: 24.w, right: 24.w, top: 30.0.h),
                        child: Column(
                          children: [
                            headers(context),
                            Padding(
                              padding: EdgeInsets.only(top: 32.h, bottom: 16.h),
                              child: PinCodeTextField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                appContext: context,
                                length: 6,
                                cursorColor: Colors.white,
                                controller: otpField,
                                pinTheme: PinTheme(
                                  shape: PinCodeFieldShape.box,
                                  borderRadius: BorderRadius.circular(8.w),
                                  fieldHeight: 55.h,
                                  fieldWidth: 55.w,
                                  selectedColor: Colors.white,
                                  inactiveColor: Color(0xFF364670),
                                  activeColor: Color(0xFF364670),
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
                                autoFocus: true,
                              ),
                            ),
                            SizedBox(
                              width: kWidth - 48.w,
                              child: c.resendSeconds.value == 0
                                  ? resendCodeButton()
                                  : resendCodeSeconds(),
                            ),
                            CustomButton(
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
                                  'verify'.tr,
                                  style: interTextStyle.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: c.isOtpFilled.isTrue
                                        ? Colors.white
                                        : AppColors.disableFontColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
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
            getLoaderBack(c.isLoading.value),
            getLoader(c.isLoading.value),
          ],
        ),
      ),
    );
  }

  Widget headers(BuildContext context) {
    final data = ModalRoute.of(context)!.settings.arguments as Map;
    c.emailOrPhoneValue.value = data['emailORPhone'];
    return SizedBox(
      width: kWidth - 48.w,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.isSms.isFalse
                ? 'checkYourEmail'.tr
                : 'enterYourVerificationCode'.tr,
            textAlign: TextAlign.left,
            style: interTextStyle.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 24.sp,
                height: 1.35),
          ),
          SizedBox(height: 12.h),
          Text(
            'weSentVerificationCode'.tr,
            textAlign: TextAlign.left,
            style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontWeight: FontWeight.w500,
                fontSize: 14.sp,
                height: 1.4),
          ),
          Text(
            c.emailOrPhoneValue.value,
            textAlign: TextAlign.left,
            style: interTextStyle.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 16.sp,
                height: 1.5),
          )
        ],
      ),
    );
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
              color: Colors.white,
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
                fontWeight: FontWeight.w600,
                color: const Color(0xFF82F4FB),
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  otpField.clear();
                  c.sendOtp(true);
                }),
        ],
      ),
    );
  }
}
