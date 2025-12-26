import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import '../../data/over_and_loading.dart';
import '../../data/storage_key.dart';
import '../../data/utils.dart';

import '../../services/authentication_service/authentication_service.dart';
import '../../services/storage_services/storage_services.dart';

class WaitlistView extends StatefulWidget {
  const WaitlistView({super.key});

  @override
  State<WaitlistView> createState() => _WaitlistViewState();
}

class _WaitlistViewState extends State<WaitlistView> {
  final authService = Get.find<AuthenticationService>();
  final storage = Get.find<StorageService>();
  @override
  void initState() {
    FireBaseAnalytics.logEvent(page: 'WaitlistView');
    storage.writeBool(key: StorageKey.isCheckWaitlist, value: true);
    authService.checkWaitlist();
    super.initState();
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
          Padding(
            padding: EdgeInsets.all(20.0.w),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 216.h,
                  ),
                  SvgPicture.asset(
                    AppImages.mozaicWaitlistSVG,
                    height: 120.h,
                    width: 120.w,
                  ),
                  SizedBox(height: 20.0.h),
                  Text(
                    'youAreOnTheList'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      fontSize: 24.0.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.whiteColor,
                    ),
                  ),
                  SizedBox(height: 16.0.h),
                  Text(
                    'getInTouchToStart'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Divider(color: AppColors.dividerColor, thickness: 1),
                  SizedBox(height: 24.0.h),
                  Text(
                    'ourWaitlistGrowingFast'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.whiteColor,
                    ),
                  ),
                  SizedBox(height: 12.0.h),
                  Image.asset(
                    width: 232,
                    AppImages.avatars,
                  ),

                  // CustomButton(
                  //   buttonLabel: '',
                  //   borderSide: BorderSide.none,
                  //   backgroundColor: AppColors.buttonColor,
                  //   child: Center(
                  //     child: Text(
                  //       'exitToMozaicIo'.tr,
                  //       style: interTextStyle.copyWith(
                  //         fontSize: 16.0.sp,
                  //         fontWeight: FontWeight.w700,
                  //         color: AppColors.textWhiteColor,
                  //       ),
                  //     ),
                  //   ),
                  //   onPressed: () {
                  //     authService.logout();
                  //   },
                  // ),
                  // SizedBox(height: 22.0.h),
                  // Obx(() => authService.isRemoveWaitlist.value
                  //     ? TextButton(
                  //         onPressed: () {
                  //           removeFromWaitlist();
                  //         },
                  //         child: Text(
                  //           'noThanksPleaseRemoveMeFromTheWaitlist'.tr,
                  //           style: interTextStyle.copyWith(
                  //             color: Color(0xFFC3B8FA),
                  //             fontSize: 14.0.sp,
                  //             fontWeight: FontWeight.w500,
                  //           ),
                  //         ))
                  //     : SizedBox.shrink()),
                  // SizedBox(height: 20.0.h),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.0.h),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: CustomButton(
                height: 48.h,
                buttonLabel: '',
                borderSide: BorderSide.none,
                backgroundColor: AppColors.buttonColor,
                child: Center(
                  child: Text(
                    'done'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhiteColor,
                    ),
                  ),
                ),
                onPressed: () {
                  storage.writeBool(
                      key: StorageKey.isCheckWaitlist, value: false);
                  authService.logout();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  removeFromWaitlist() {
    return Get.dialog(
      barrierDismissible: false,
      SimpleDialog(
        backgroundColor: Color(0xFF1d2336),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        children: [
          SizedBox(height: 20.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'removeFromWaitingList'.tr,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.sp,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'removeFromWaitingListMessage'.tr,
              style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 20.0.h),
          Divider(
            color: Color(0xFF364670),
            thickness: 1.5,
          ),
          SizedBox(height: 10.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        border: Border.all(color: Color(0xFF99A0A7)),
                      ),
                      child: Center(
                        child: Text(
                          'cancel'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.0.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      LoadingOverlay.of().show();
                      await authService.removeFromWaitlist().then((_) {
                        LoadingOverlay.of().hide();
                      });

                      Get.back();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Center(
                        child: Text(
                          'removeMeFromWaitingList'.tr,
                          textAlign: TextAlign.center,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
