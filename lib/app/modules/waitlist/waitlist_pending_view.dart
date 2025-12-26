import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

import '../../data/app_colors.dart';
import '../../data/app_images.dart';
import '../../data/text_styles.dart';
import '../../data/utils.dart';
import '../../widgets/custom_button.dart';

class WaitlistPendingView extends StatefulWidget {
  const WaitlistPendingView({super.key});

  @override
  State<WaitlistPendingView> createState() => _WaitlistPendingViewState();
}

class _WaitlistPendingViewState extends State<WaitlistPendingView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'WaitlistPendingView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(children: [
          SafeArea(
              child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 201.h,
                    ),
                    SvgPicture.asset(
                      AppImages.pendingWaitlist,
                      height: 198.h,
                      width: kWidth,
                    ),
                    SizedBox(
                      height: 32.h,
                    ),
                    Text(
                      'notYet'.tr,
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
                      'applyForPrivatePreviewAccess'.tr,
                      textAlign: TextAlign.center,
                      style: interTextStyle.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 14.0.sp,
                        color: AppColors.secondaryTextColor,
                      ),
                    ),
                  ]),
            ),
          )),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: CustomButton(
                height: 48.h,
                borderSide: BorderSide.none,
                backgroundColor: AppColors.buttonColor,
                buttonLabel: '',
                onPressed: () {},
                child: Text(
                  'applyNow'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ]));
  }
}
