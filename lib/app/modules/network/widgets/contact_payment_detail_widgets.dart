import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

Widget amountBox({
  required String amount,
  required String includesAmount,
}) {
  return Container(
    width: kWidth,
    padding: EdgeInsets.all(16.0),
    margin: EdgeInsets.symmetric(horizontal: 24.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8.0),
      color: Color(0xFF2A334C),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount',
          style: interTextStyle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16.0.sp,
          ),
        ),
        SizedBox(height: 7.0.h),
        Text(
          amount,
          style: interTextStyle.copyWith(
            fontSize: 24.0.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget fromBox({
  required String avatar,
  required String name,
  required String companyName,
  required String email,
  required String phoneNumber,
  required String paymentMethod,
  required String address,
}) {
  return Container(
    padding: EdgeInsets.all(16.0),
    margin: EdgeInsets.symmetric(horizontal: 24.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8.0),
      color: Color(0xFF2A334C),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'from'.tr,
          style: interTextStyle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16.0.sp,
          ),
        ),
        SizedBox(height: 13.0.h),
        listTile(
          leading: Container(
            height: 45.0.h,
            width: 45.0.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: networkImage(
              imageUrl: avatar,
              boxFit: BoxFit.cover,
            ),
          ),
          title: Text(
            capitalizeWords(name),
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.0.sp,
              color: Colors.white,
            ),
          ),
          spaceLeadingTitle: 12.0,
          spaceTitleSubTitle: 0,
        ),
        SizedBox(height: 5.0.h),
        Divider(color: const Color(0xFF364670)),
        SizedBox(height: 5.0.h),
        contactInfo(
          icon: AppImages.mail,
          text: email,
        ),
      ],
    ),
  );
}

Widget toBox({
  required String avatar,
  required String name,
  required String companyName,
  required String email,
  required String phoneNumber,
  required String paymentMethod,
  required String address,
}) {
  return Container(
    padding: EdgeInsets.all(16.0),
    margin: EdgeInsets.symmetric(horizontal: 24.0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8.0),
      color: Color(0xFF2A334C),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'to'.tr,
          style: interTextStyle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16.0.sp,
          ),
        ),
        SizedBox(height: 13.0.h),
        listTile(
          leading: Container(
            height: 45.0.h,
            width: 45.0.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: networkImage(
              imageUrl: avatar,
              boxFit: BoxFit.cover,
            ),
          ),
          title: Text(
            capitalizeWords(name),
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.0.sp,
              color: Colors.white,
            ),
          ),
          spaceLeadingTitle: 12.0,
          spaceTitleSubTitle: 0,
        ),
        SizedBox(height: 5.0.h),
        Divider(color: const Color(0xFF364670)),
        SizedBox(height: 5.0.h),
        contactInfo(
          icon: AppImages.mail,
          text: email,
        ),
      ],
    ),
  );
}

Widget contactInfo({
  required String icon,
  required String text,
}) {
  return Row(
    children: [
      Image.asset(
        icon,
        height: 16.0.h,
        width: 16.0.w,
        color: Color(0xFFC3B8FA),
      ),
      SizedBox(width: 6.0),
      Text(
        text,
        style: interTextStyle.copyWith(
          fontSize: 12.0.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    ],
  );
}
