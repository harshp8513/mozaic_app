import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class PendingPaymentVerificationView extends StatelessWidget {
  const PendingPaymentVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    FireBaseAnalytics.logEvent(page: 'PendingPaymentVerificationView');
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        body: Stack(
          children: [
            Image.asset(
              AppImages.appBackground,
              fit: BoxFit.cover,
              width: kWidth,
              height: kHeight,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: kHeight * 0.1),
                  Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(15.0),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFCA63).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          AppImages.pendingVerification,
                          color: Color(0xFFFFCA63),
                          height: 90.0.h,
                          width: 90.0.w,
                        ),
                      ),
                      SizedBox(height: 24.0.h),
                      Text(
                        'pendingVerification'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.appWhiteColor,
                          fontSize: 24.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12.0.h),
                      Text(
                        'pendingVerificationInfo'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 15.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: CustomButton(
                      height: 48.h,
                      backgroundColor: AppColors.buttonColor,
                      onPressed: () {
                        Get.toNamed('/payment-verification-view', arguments: ['', false]);
                      },
                      buttonLabel: '',
                      borderSide: const BorderSide(width: 0),
                      margin: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text(
                        'next'.tr,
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
          ],
        ),
      ),
    );
  }
}
