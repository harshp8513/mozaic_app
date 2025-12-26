import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_images.dart';
import '../../../data/text_styles.dart';
import '../../../widgets/custom_button.dart';

class PaymentWaitlistView extends StatelessWidget {
  const PaymentWaitlistView({super.key});

  @override
  Widget build(BuildContext context) {
    FireBaseAnalytics.logEvent(page: 'PaymentWaitlistView');
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppImages.appBackground),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(),
                Column(
                  children: [
                    Image.asset(
                      AppImages.mozaicWaitlist,
                      height: 120.h,
                      width: 120.w,
                    ),
                    SizedBox(height: 32.0.h),
                    Text(
                      'We see you!',
                      style: interTextStyle.copyWith(
                        fontSize: 24.0.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.whiteColor,
                      ),
                    ),
                    SizedBox(height: 8.0.h),
                    Text(
                      'Thanks for your interest in using Mozaic’s premium payment features. Our team will reach out via email with next steps.',
                      textAlign: TextAlign.center,
                      style: interTextStyle.copyWith(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFCED4E8),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomButton(
                    buttonLabel: '',
                    borderSide: BorderSide(color: Colors.white),
                    backgroundColor: Colors.transparent,
                    child: Center(
                      child: Text(
                        'Close',
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textWhiteColor,
                        ),
                      ),
                    ),
                    onPressed: () {
                      Get.back();
                    },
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
