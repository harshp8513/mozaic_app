import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:url_launcher/url_launcher.dart';

class ForceUpgradeView extends StatefulWidget {
  const ForceUpgradeView({super.key});

  @override
  State<ForceUpgradeView> createState() => _ForceUpgradeViewState();
}

class _ForceUpgradeViewState extends State<ForceUpgradeView> {
  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ForceUpgradeView');
  }
  final Uri appStoreUrl = Uri.parse('https://apps.apple.com/app/mozaic.app/6479639979');

  // final Uri playStoreLink = Uri.parse('https://play.google.com/store/apps/details?id=com.app.mozaic');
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
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 80.0.h),
                  child: Image.asset(
                    AppImages.mozaicCreateMoreLogo,
                    fit: BoxFit.cover,
                    height: 55.0.h,
                  ),
                ),
                Column(
                  children: [
                    Image.asset(
                      AppImages.appUpgradeImage,
                      fit: BoxFit.cover,
                      height: 200.0.h,
                    ),
                    SizedBox(height: 20.0.h),
                    Text(
                      'itISTimeToUpgrade'.tr,
                      style: interTextStyle.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontSize: 24.0.sp,
                      ),
                    ),
                    SizedBox(height: 16.0.h),
                    Text(
                      'upgradeMessage'.tr,
                      textAlign: TextAlign.center,
                      style: interTextStyle.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.secondaryTextColor,
                        fontSize: 16.0.sp,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: CustomButton(
                    onPressed: () async {
                      if (Platform.isIOS) {
                        if (!await launchUrl(appStoreUrl, mode: LaunchMode.externalApplication)) {
                          throw 'Could not launch $appStoreUrl';
                        }
                      } else {
                        // if (!await launchUrl(playStoreLink, mode: LaunchMode.externalApplication)) {
                        //   throw 'Could not launch $playStoreLink';
                        // }
                      }
                    },
                    buttonLabel: '',
                    borderSide: const BorderSide(width: 0),
                    elevation: 0,
                    child: Text(
                      'upgradeNow'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 17.0.sp,
                        color: AppColors.appWhiteColor,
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
    );
  }
}
