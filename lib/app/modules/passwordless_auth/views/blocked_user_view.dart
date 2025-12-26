import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/routes/app_pages.dart';

class blockedUserView extends StatefulWidget {
  const blockedUserView({super.key});

  @override
  State<blockedUserView> createState() => _blockedUserViewState();
}

class _blockedUserViewState extends State<blockedUserView> {
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    FireBaseAnalytics.logEvent(page: 'blockedUserView');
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
            padding: EdgeInsets.all(16.0.w),
            child: Column(
              children: [
                SizedBox(height: 40.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () {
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
                Expanded(
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 216.h,
                        ),
                        SvgPicture.asset(
                          AppImages.errorWarning,
                          height: 120.h,
                          width: 120.w,
                        ),
                        SizedBox(height: 20.0.h),
                        Text(
                          'accountDeleted'.tr,
                          textAlign: TextAlign.center,
                          style: interTextStyle.copyWith(
                            fontSize: 24.0.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        SizedBox(height: 8.0.h),
                        Text(
                          'blockUserMsg'.tr,
                          textAlign: TextAlign.center,
                          style: interTextStyle.copyWith(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        SizedBox(height: 24.0.h),
                      ],
                    ),
                  ),
                ),
              ],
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
                    'contactSupport'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhiteColor,
                    ),
                  ),
                ),
                onPressed: () {
                  openMailComposer(GlobalConstant.contactUsEmailId);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
