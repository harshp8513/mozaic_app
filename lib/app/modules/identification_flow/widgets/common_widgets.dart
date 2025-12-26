import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';

Widget identificationFlowHeadings({
  required String text,
}) {
  return Text(
    text,
    style: interTextStyle.copyWith(
      fontSize: 24.0.sp,
      fontWeight: FontWeight.w600,
    ),
  );
}

Widget selectedTypeToggle({
  required String icon,
  required String type,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: 14.0,
      vertical: 8.0,
    ),
    decoration: BoxDecoration(
      color: AppColors.disableButtonColor,
      borderRadius: BorderRadius.circular(50.0),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          icon,
          height: 20.0.h,
          width: 20.0.h,
        ),
        SizedBox(width: 8.0.w),
        Text(
          type,
          style: interTextStyle.copyWith(
            fontSize: 14.0.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
