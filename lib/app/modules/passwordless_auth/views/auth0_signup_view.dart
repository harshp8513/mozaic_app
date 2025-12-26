import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/modules/waitlist/apply_waitlist.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

import '../../../data/app_images.dart';
import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../../widgets/custom_button.dart';
import '../controllers/passwordless_auth_controller.dart';

class Auth0SignUpView extends StatefulWidget {
  const Auth0SignUpView({super.key});

  @override
  State<Auth0SignUpView> createState() => _Auth0SignUpViewState();
}

class _Auth0SignUpViewState extends State<Auth0SignUpView> {
  final _c = Get.put(PasswordLessAuthController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'Auth0SignupView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: (60 + topInset).h),
                child: SvgPicture.asset(
                  AppImages.mozaicOnboardLogo,
                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  height: kHeight * 0.07,
                ),
              ),
              SizedBox(height: 130.0.h),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 40.w),
                          child: Text(
                            'simplifiedPaymentsForCreatorsEverywhere'.tr,
                            textAlign: TextAlign.center,
                            style: interTextStyle.copyWith(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w600,
                                height: 1.35),
                          ),
                        ),
                        SizedBox(height: 32.0.h),
                        // Padding(
                        //   padding: EdgeInsets.symmetric(horizontal: 24.w),
                        //   child: CustomButton(
                        //     height: 48.h,
                        //     elevation: 0,
                        //     borderSide: const BorderSide(width: 0),
                        //     buttonLabel: 'createAccount'.tr,
                        //     onPressed: () async {
                        //       _c.authService.isFromSignup = true;
                        //       _c.isSms.value = false;
                        //       Get.toNamed(Routes.PASSWORD_LESS_AUTH);
                        //     },
                        //     child: Center(
                        //       child: Text(
                        //         'createAccount'.tr,
                        //         style: interTextStyle.copyWith(
                        //             fontSize: 16.sp,
                        //             fontWeight: FontWeight.w700,
                        //             height: 1.5),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(height: 16.0.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: CustomButton(
                            height: 48.h,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            borderRadius: 100,
                            borderSide: BorderSide(
                                width: 1, color: AppColors.whiteColor),
                            buttonLabel: 'signin'.tr,
                            child: Center(
                              child: Text(
                                'signin'.tr,
                                textAlign: TextAlign.center,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            onPressed: () {
                              _c.authService.isFromSignup = false;
                              Get.toNamed(Routes.PASSWORD_LESS_AUTH_LOGIN);
                            },
                          ),
                        ),
                        SizedBox(height: 40.0.h),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                  child: Divider(
                                      height: 1,
                                      color: AppColors.dividerColor)),
                              Text(
                                'noInvite'.tr,
                                textAlign: TextAlign.center,
                                style: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Expanded(
                                  child: Divider(
                                      height: 1,
                                      color: AppColors.dividerColor)),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.0.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w),
                          child: CustomButton(
                            height: 48.h,
                            borderSide: BorderSide.none,
                            buttonLabel: '',
                            onPressed: () {
                              _c.authService.isFromSignup = true;
                              _c.isSms.value = false;
                              Get.toNamed(Routes.PASSWORD_LESS_AUTH);
                            },
                            child: Text(
                              'applyPrivatePreview'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 24.0.h),
                        GestureDetector(
                          onTap: (){
                            Get.toNamed(Routes.CHECK_WAITLIST_STATUS_VIEW);
                          },
                          child: Text('checkMyStatus'.tr,
                              style: interTextStyle.copyWith(
                                decoration: TextDecoration.underline,
                                decorationStyle: TextDecorationStyle.solid,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              )),
                        ),

                        SizedBox(height: 100.h),
                        _important()
                      ],
                    ),

                    // _important(),

                    Image.asset(
                      AppImages.signupBottom,
                      fit: BoxFit.cover,
                      width: kWidth,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Obx(() => getLoaderBack(_c.isLoading.value)),
          Obx(() => getLoader(_c.isLoading.value)),
        ],
      ),
    );
  }

  _important() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
              text: 'termsofService'.tr,
              style: interTextStyle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.whiteColor,
                  decorationStyle: TextDecorationStyle.solid,
                  decoration: TextDecoration.underline),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  /* Open terms of service */
                  openLink(
                      GlobalConstant.webUrl, GlobalConstant.termsOfService);
                },
              children: <TextSpan>[
                TextSpan(
                  text: '\t|\t'.tr,
                  style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                      color: AppColors.dividerColor,
                      decoration: TextDecoration.none),
                ),
                TextSpan(
                    text: 'privacyPolicy'.tr + ' ',
                    style: interTextStyle.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.whiteColor,
                        decorationStyle: TextDecorationStyle.solid,
                        decoration: TextDecoration.underline),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        /* Open privacy policy  */
                        openLink(GlobalConstant.webUrl,
                            GlobalConstant.privacyPolicy);
                      }),
                TextSpan(
                  text: '\t|\t'.tr,
                  style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                      color: AppColors.dividerColor,
                      decoration: TextDecoration.none),
                ),
                TextSpan(
                    text: 'cookiesPolicy'.tr + '.',
                    style: interTextStyle.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.whiteColor,
                        decorationStyle: TextDecorationStyle.solid,
                        decoration: TextDecoration.underline),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        /* Open privacy policy  */
                        openLink(GlobalConstant.webUrl,
                            GlobalConstant.privacyPolicy);
                      }),
              ])),
    );
  }
}
