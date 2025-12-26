import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

Widget sendMessage({
  required String message,
  required String image,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 10.0),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: kWidth * 0.6,
          padding: EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(12.0),
              topLeft: Radius.circular(12.0),
              bottomLeft: Radius.circular(12.0),
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: 0.8,
            ),
          ),
          child: Text(
            message,
            style: interTextStyle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(width: 10.0),
        Container(
          height: 55.0.h,
          width: 55.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
          ),
          clipBehavior: Clip.antiAlias,
          child: networkImage(
            imageUrl: image,
            boxFit: BoxFit.cover,
          ),
        ),
      ],
    ),
  );
}

Widget receiveMessage({
  required String message,
  required String image,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 10.0),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Image.asset(
          AppImages.icAI,
          height: 55.0.h,
          width: 55.0.w,
        ),
        SizedBox(width: 10.0),
        SizedBox(
          width: kWidth * 0.6,
          child: Text(
            message,
            style: interTextStyle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}
