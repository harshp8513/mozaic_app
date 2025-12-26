import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import '../../data/app_colors.dart';
import '../../data/app_images.dart';
import '../../data/storage_key.dart';
import '../../data/text_styles.dart';
import '../../data/utils.dart';
import '../../routes/app_pages.dart';
import '../../services/storage_services/storage_services.dart';
import '../../widgets/custom_button.dart';

class WaitlistCompletedView extends StatefulWidget {
  const WaitlistCompletedView({super.key});
  @override
  State<WaitlistCompletedView> createState() => _WaitlistCompletedViewState();
}

class _WaitlistCompletedViewState extends State<WaitlistCompletedView> {
  final storage = Get.find<StorageService>();
  @override
  void initState() {
    FireBaseAnalytics.logEvent(page: 'WaitlistCompletedView');
    storage.writeBool(key: StorageKey.isCheckWaitlist, value: true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          SafeArea(
              child: Center(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 163.h,
                  ),
                  SvgPicture.asset(
                    AppImages.welcome,
                    // height: 228.h,
                    width: kWidth,
                  ),
                  Text(
                    'welcomeToMozaic'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 24.0.sp,
                      color: AppColors.whiteColor,
                    ),
                  ),
                  SizedBox(
                    height: 8.h,
                  ),
                  Text(
                    'startExploringToday'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.0.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  Spacer(),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.all(20.0.h),
                      child: CustomButton(
                        height: 48.h,
                        margin: EdgeInsets.only(left: 20.w, right: 20.w),
                        elevation: 0,
                        borderSide: const BorderSide(width: 0),
                        buttonLabel: '',
                        gradientDecoration: true,
                        onPressed: () {
                          storage.writeBool(
                              key: StorageKey.isCheckWaitlist, value: false);

                          Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
                        },
                        child: Text(
                          'startUsingMozaic'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
          )),
        ]));
  }
}
