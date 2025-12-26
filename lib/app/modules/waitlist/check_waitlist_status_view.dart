import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import '../../data/global_constant.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_form_field.dart';
import '../passwordless_auth/controllers/passwordless_auth_controller.dart';

class CheckWaitlistStatusView extends StatefulWidget {
  const CheckWaitlistStatusView({super.key});

  @override
  State<CheckWaitlistStatusView> createState() =>
      _CheckWaitlistStatusViewState();
}

class _CheckWaitlistStatusViewState extends State<CheckWaitlistStatusView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'CheckWaitlistStatusView');
  }

  bool isKeyboardOpen(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  // CheckWaitlistStatusController checklistController =
  //     Get.put(CheckWaitlistStatusController());
  final _c = Get.put(PasswordLessAuthController());
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Obx(
          () => Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 26.w, top: 60.h),
                child: InkWell(
                  onTap: () {
                    _c.isWaitlist.value = false;
                    _c.loginEmail.value.clear();
                    _c.loginPhone.value.clear();
                    _c.errorText.value = false;
                    _c.isSms.value = false;
                    _c.onTabBarChanged(0);
                    Get.back();
                  },
                  splashFactory: NoSplash.splashFactory,
                  highlightColor: Colors.transparent,
                  child: Container(
                    height: 30.h,
                    child: Image.asset(
                      AppImages.back,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 125.h),
                child: Column(
                  children: [
                    Expanded(
                        child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(height: 69.0.h),
                          SvgPicture.asset(AppImages.checkWaitlist),
                          SizedBox(height: 32.0.h),
                          Text(
                            'areYouIN'.tr,
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 24.0.sp,
                              color: AppColors.appWhiteColor,
                            ),
                          ),
                          SizedBox(height: 8.0.h),
                          Text(
                            'checkAccessOurPrivatePreview'.tr,
                            textAlign: TextAlign.center,
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 14.0.sp,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          SizedBox(height: 32.0.h),
                          Form(
                            key: _c.formKey.value,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 20.0),
                              child: CustomTextFormField(
                                controller: _c.email.value,
                                focusNode: _c.emailNode,
                                onFieldSubmitted: (value) {
                                  _c.authService.isFromSignup = true;
                                  _c.isWaitlist.value = true;
                                  _c.sendOtp(false);
                                },
                                inputFormatters: [
                                     FilteringTextInputFormatter.deny(RegExp(r'\s')),
                                ],
                                textInputAction: TextInputAction.done,
                                textCapitalization: TextCapitalization.none,
                                labelText: 'email'.tr,
                                hintText: 'email',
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
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'pleaseEnterEmail'.tr;
                                  } else if (value.isValidEmail() == false) {
                                    return 'pleaseEnterValidEmail'.tr;
                                  }
                                  return null;
                                },
                                maxLines: 1,
                                textStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                labelStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                              ),
                            ),
                          ),
                          SizedBox(height: 24.0.h),
                          CustomButton(
                            height: 48.h,
                            margin: EdgeInsets.only(left: 20.w, right: 20.w),
                            elevation: 0,
                            borderSide: const BorderSide(width: 0),
                            buttonLabel: '',
                            gradientDecoration: true,
                            onPressed: () {
                              _c.authService.isFromSignup = true;
                              _c.isWaitlist.value = true;
                              _c.sendOtp(false);
                            },
                            child: Text(
                              'checkMyStatus'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Spacer(),
                          // SizedBox(
                          //   height: 230.h,
                          // ),
                          //
                          // Obx(() => getLoaderBack(_c.isLoading.value)),
                          // Obx(() => getLoader(_c.isLoading.value)),
                        ],
                      ),
                    )),
                    isKeyboardOpen(context)
                        ? SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                text: 'byProceeding'.tr,
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.sp,
                                  color: AppColors.secondaryTextColor,
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: 'termsofService'.tr,
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        openLink(GlobalConstant.webUrl,
                                            GlobalConstant.termsOfService);
                                      },
                                    style: interTextStyle.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.sp,
                                      color: AppColors.appWhiteColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  TextSpan(
                                      text: ' ${'and'.tr} ',
                                      style: interTextStyle.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.sp,
                                          color: AppColors.secondaryTextColor,
                                          decoration: TextDecoration.none)),
                                  TextSpan(
                                      text: 'privacyPolicy'.tr,
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          openLink(GlobalConstant.webUrl,
                                              GlobalConstant.privacyPolicy);
                                        },
                                      style: interTextStyle.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.sp,
                                        color: AppColors.appWhiteColor,
                                        decoration: TextDecoration.underline,
                                      )),
                                  TextSpan(
                                    text: '.'.tr,
                                    style: interTextStyle.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.sp,
                                      color: AppColors.appWhiteColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                  ],
                ),
              ),
              getLoaderBack(_c.isLoading.value),
              getLoader(_c.isLoading.value),
            ],
          ),
        ),
      ),
    );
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
  void dispose() {
    _c.isWaitlist.value = false;
    _c.loginEmail.value.clear();
    _c.loginPhone.value.clear();
    _c.errorText.value = false;
    _c.isSms.value = false;
    _c.onTabBarChanged(0);
    super.dispose();
  }
}
