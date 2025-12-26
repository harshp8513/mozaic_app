import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';

Widget earnings({
  required String earningsType,
  required String amount,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        earningsType.tr,
        style: interTextStyle.copyWith(
          fontSize: 12.sp,
          fontWeight: FontWeight.w500,
          color: const Color.fromRGBO(255, 255, 255, 0.70),
          height: 1.4,
        ),
      ),
      SizedBox(height: 4.h),
      Text(
        amount,
        textAlign: TextAlign.center,
        style: interTextStyle.copyWith(
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.4,
        ),
      ),
    ],
  );
}

Widget splitsWidget({
  required Color badgeColor,
  required String splits,
  required String value,
}) {
  return Padding(
    padding: EdgeInsets.only(top: 5.h, bottom: 5.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              height: 12,
              width: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.w),
                color: badgeColor,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 5.w),
              child: Text(
                splits,
                style: interTextStyle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        Text(
          value,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.5),
          ),
        )
      ],
    ),
  );
}

Widget projectsWidget({
  required Color badgeColor,
  required String projects,
  required String value,
}) {
  return Padding(
    padding: EdgeInsets.fromLTRB(0.0, 5.h, 0.0, 5.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              height: 12,
              width: 12,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.w), color: badgeColor),
            ),
            const Padding(
              padding: EdgeInsets.only(
                right: 5,
              ),
            ),
            Text(
              projects,
              style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.5),
          ),
        )
      ],
    ),
  );
}
