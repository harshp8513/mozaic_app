import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import '../../../data/app_colors.dart';
import '../../../data/app_images.dart';
import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../../widgets/custom_appbar.dart';
import '../controllers/notification_setting_controller.dart';

class NotificationSettingView extends GetView<NotificationSettingController> {
  const NotificationSettingView({super.key});
  @override
  Widget build(BuildContext context) {
    FireBaseAnalytics.logEvent(page: 'NotificationSettingView');
    final c = Get.put(NotificationSettingController());
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                bottom: 16.h,
                top: 10.h,
              ),
              leadingWidget: GestureDetector(
                onTap: () => Get.back(),
                child: SizedBox(
                  height: 30.h,
                  width: 30.w,
                  child: Image.asset(
                    AppImages.back,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              middleWidget: Text(
                'notifications'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailingWidget: SizedBox(
                height: 30.h,
                width: 30.w,
              ),
            ),
            Obx(
              () => Container(
                width: kWidth,
                margin: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 14.h,
                ),
                padding: EdgeInsets.all(
                  20,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF2A334C),
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'pushNotifications'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.0.sp,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Switch(
                          value: c.isNotification.value,
                          thumbColor: WidgetStateProperty.resolveWith<Color>(
                              (Set<WidgetState> states) {
                            return AppColors.whiteColor;
                          }),
                          activeColor: AppColors.buttonColor,
                          onChanged: (value) {
                            c.putNotificationDetails(value);
                            c.onNotificationToggle(value);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
