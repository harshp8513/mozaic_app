import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/contract_status/controllers/contract_review_controller.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

splitAndTransactionsTab({
  required TabController controller,
  required List<Widget> tabs,
  required void Function(int)? onTap,
}) {
  return Container(
    height: 40.h,
    decoration: BoxDecoration(
      color: const Color(0xFF1D2335),
      borderRadius: BorderRadius.circular(30.w),
    ),
    child: TabBar(
      controller: controller,
      padding: EdgeInsets.zero,
      tabAlignment: TabAlignment.fill,
      labelPadding: const EdgeInsets.all(0),
      indicatorColor: Colors.transparent,
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(50),
      ),
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.secondaryTextColor,
      indicatorSize: TabBarIndicatorSize.tab,
      onTap: onTap,
      labelStyle: interTextStyle.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      tabs: tabs,
    ),
  );
}

selectedRange({
  required String date,
}) {
  return Padding(
    padding: const EdgeInsets.only(
      left: 20.0,
      right: 20.0,
    ),
    child: Row(
      children: [
        Image.asset(
          AppImages.calendar,
          color: Colors.white,
          height: 24.0.h,
        ),
        SizedBox(width: 8.w),
        Text(
          date,
          style: interTextStyle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
          ),
        ),
      ],
    ),
  );
}

typeTab({
  required TabController controller,
  required List<Widget> tabs,
  required void Function(int)? onTap,
}) {
  return Container(
    height: 55.h,
    decoration: BoxDecoration(
      color: const Color(0xFF2A334C),
      borderRadius: BorderRadius.circular(30.w),
    ),
    child: TabBar(
      controller: controller,
      padding: EdgeInsets.zero,
      tabAlignment: TabAlignment.fill,
      labelPadding: const EdgeInsets.all(0),
      indicatorColor: Colors.transparent,
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(50),
      ),
      
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.secondaryTextColor,
      indicatorSize: TabBarIndicatorSize.tab,
      onTap: onTap,
      labelStyle: interTextStyle.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      tabs: tabs,
    ),
  );
}

graphTab({
  required TabController controller,
  required List<Widget> tabs,
  required void Function(int)? onTap,
}) {
  return Container(
    height: 32.h,
    decoration: BoxDecoration(
      color: const Color(0xFF1D2335),
      borderRadius: BorderRadius.circular(30.w),
    ),
    child: TabBar(
      controller: controller,
      padding: EdgeInsets.zero,
      tabAlignment: TabAlignment.fill,
      labelPadding: const EdgeInsets.all(0),
      indicatorColor: Colors.transparent,
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(50),
      ),
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.secondaryTextColor,
      indicatorSize: TabBarIndicatorSize.tab,
      onTap: onTap,
      labelStyle: interTextStyle.copyWith(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      tabs: tabs,
    ),
  );
}

Widget bottomNavLine() {
  return Align(
    alignment: Alignment.bottomCenter,
    child: Container(
      height: 3.h,
      width: kWidth,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF991EFF),
            Color(0xFF7D60FF),
          ],
        ),
      ),
    ),
  );
}

currentBalanceBox({
  required void Function()? onPressed,
  required String amount,
}) {
  return Container(
    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16.w),
      color: AppColors.buttonColor,
    ),
    child: listTile(
      title: Text(
        'yourBalance'.tr,
        style: interTextStyle.copyWith(
            fontSize: 12.sp,
            height: 1.33,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.5)),
      ),
      subTitle: FittedBox(
        fit: BoxFit.fitWidth,
        child: Text(
          amount,
          style: interTextStyle.copyWith(
            fontSize: 20.sp,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      trailing: TextButton(
        onPressed: onPressed,
        child: Container(
          height: 36.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(50.w)),
            color: Colors.transparent,
            border: Border.all(
              width: 1.38.w,
              color: Colors.white,
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Text(
              'transfer'.tr,
              textAlign: TextAlign.center,
              style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.43,
              ),
            ),
          ),
        ),
      ),
      spaceLeadingTitle: 0,
      spaceTitleSubTitle: 0,
    ),
  );
}

splitsCard({
  required String imageUrl,
  required String title,
  required bool isActive,
  required int index,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(12.w),
    ),
    margin: EdgeInsets.only(bottom: 8.h, right: 20.w, left: 20.w),
    height: kIsIPad ? 108.h : 98.h,
    padding: EdgeInsets.only(left: 8.w),
    child: Row(
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0.w)),
          height: 80.h,
          width: 80.h,
          child: networkImage(imageUrl: imageUrl),
        ),
        SizedBox(width: 16.0.w),
        Container(
          padding: EdgeInsets.only(top: 8.h),
          color: Colors.transparent,
          width: kIsIPad ? kWidth * 0.8 : kWidth - 155.w,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    isActive ? 'splits'.tr : 'newSplitInvite'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      height: 1.33,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  isActive
                      ? const SizedBox()
                      : Image.asset(
                          AppImages.notificationIndicator,
                          fit: BoxFit.fill,
                          height: 15.w,
                          width: 15.w,
                        ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                title,
                style: interTextStyle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: 800,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.fromLTRB(10.w, 3.h, 10.w, 3.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                        color: isActive
                            ? const Color(0xFF5DFE98)
                            : const Color(0xFFFFCA63),
                        border: Border.all(
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          isActive ? 'active'.tr : 'pending'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        final controller = Get.put(ContractReviewController());
                        controller.setIsPending(isActive == false);
                        controller.setSelectedContractIndex(index);
                        Get.toNamed('/contract-review-view');
                      }, //{showContractDetails(context)},
                      child: Container(
                        height: 28.h,
                        width: 80.w,
                        decoration: BoxDecoration(
                          border: GradientBoxBorder(
                            width: 1.0,
                            gradient: LinearGradient(
                              colors: [Color(0xFF991EFF), Color(0xFF42E9FF)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(1.0),
                          decoration: BoxDecoration(
                            color: AppColors.disableButtonColor,
                            border: Border.all(color: Colors.transparent),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Text(
                              'review'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.45,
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
        ),
      ],
    ),
  );
}

moneyInOutBox({
  required String status,
  required IconData statusIcon,
  required String percentage,
  required String amount,
  required Color statusColor,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            status,
            style: interTextStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
            ),
          ),
          SizedBox(width: 4.w),
          Icon(statusIcon, color: statusColor, size: 18.w), //trending_down
          SizedBox(width: 4.w),
          Text(
            percentage,
            style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: statusColor,
                height: 1.33),
          ),
        ],
      ),
      Text(
        amount,
        style: interTextStyle.copyWith(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ],
  );
}
