import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/integrate_funding_controller/integrate_funding_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class IntegrateFundingSourceView extends StatefulWidget {
  const IntegrateFundingSourceView({super.key});

  @override
  State<IntegrateFundingSourceView> createState() =>
      _IntegrateFundingSourceViewState();
}

class _IntegrateFundingSourceViewState
    extends State<IntegrateFundingSourceView> {
  final controller = Get.put(IntegrateFundingController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SplitDetailView');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
        body: Stack(
          children: [
            Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SizedBox(
              height: kHeight,
              width: kWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
                    padding:
                        EdgeInsets.only(top: Platform.isAndroid ? 10.0 : 10.0),
                    leadingWidget: GestureDetector(
                      onTap: () => Get.back(),
                      child: SizedBox(
                        height: 30.w,
                        width: 30.w,
                        child: Image.asset(
                          AppImages.back,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    middleWidget: Text(
                      'connectAccounts'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailingWidget: const SizedBox(
                      height: 30.0,
                      width: 30.0,
                    ),
                    bottomSafeArea: false,
                  ),
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.dividerColor),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: Container(
                              margin: EdgeInsets.all(4.0),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.0, vertical: 10.0),
                              decoration: BoxDecoration(
                                color: Color(0xFF2A334C),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Image.asset(
                                AppImages.google_adsense_logo,
                                height: 45.0.h,
                                width: 45.0.w,
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Image.asset(
                              AppImages.arrow_right_left,
                              height: 34.0.h,
                              width: 34.0.w,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          Container(
                            child: ClipRRect(
                              child: Image.asset(
                                AppImages.mozaicSquareLogo,
                                height: 64.0,
                                width: 64.0,
                              ),
                            ),
                            padding: EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.dividerColor),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Image.asset(
                              AppImages.arrow_right_left,
                              height: 34.0.h,
                              width: 34.0.w,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.dividerColor),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: Container(
                              margin: EdgeInsets.all(4.0),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.0, vertical: 10.0),
                              decoration: BoxDecoration(
                                color: Color(0xFF2A334C),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: Image.asset(
                                AppImages.icYoutube,
                                height: 45.0.h,
                                width: 45.0.w,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.0.h),
                      Text(
                        textAlign: TextAlign.center,
                        'connectYourChannels'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 20.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8.0.h),
                      Text(
                        'connectYouTubeAndGoogleAds'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    ],
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 10.0),
                    child: CustomButton(
                      height: 48.h,
                      backgroundColor: AppColors.buttonColor,
                      onPressed: () {
                        // Get.toNamed(Routes.SELECT_ASSETS_VIEW, arguments: [false, '']);
                        if (!controller.isLoading.value) {
                          controller.youtubeAuth();
                        }
                      },
                      buttonLabel: '',
                      borderSide: const BorderSide(width: 0),
                      margin: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text(
                        'getStarted'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
            Obx(() => controller.isLoading.value
                ? Container(
                    color: Colors.transparent.withOpacity(0.5),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.buttonColor,
                      ),
                    ),
                  )
                : SizedBox()),
          ],
        ),
      ),
    );
  }
}
