import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_stroke_text.dart';

Container cardWidget({
  required String title,
  required String subTitle,
  required bool isSelected,
  String exp = '',
  String brand = '',
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.disableButtonColor,
      borderRadius: BorderRadius.circular(14.w),
      border: isSelected
          ? GradientBoxBorder(
              gradient: const LinearGradient(
                stops: [0, 1],
                begin: Alignment(0.26, -1.4),
                end: Alignment(0.29, 1.4),
                colors: [
                  Color(0xFF991EFF),
                  Color(0xFF56BBFF),
                ],
              ),
              width: 2.w,
            )
          : Border.all(
              color: AppColors.disableButtonColor,
              width: 2.w,
            ),
    ),
    padding: EdgeInsets.all(12.0),
    child: listTile(
      leading: Container(
        height: 45.0.h,
        width: 45.0.w,
        padding: EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF364670),
        ),
        child: Container(
          padding: EdgeInsets.all(9.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF1D2335),
          ),
          child: getCardImage(brand),
        ),
      ),
      title: Text(
        title,
        style: interTextStyle.copyWith(
          color: Colors.white,
          fontSize: 16.0.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      subTitle: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            subTitle,
            style: interTextStyle.copyWith(
              color: AppColors.secondaryTextColor,
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          exp.isNotEmpty
              ? Text(
                  'EXP $exp',
                  style: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 12.0.sp,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : const SizedBox(),
        ],
      ),
      spaceLeadingTitle: 12.0,
      spaceTitleSubTitle: 0,
    ),
  );
}

Widget getCardImage(String brand) {
  switch (brand) {
    case 'Visa':
      return Image.asset(
        AppImages.visa_card,
        fit: BoxFit.cover,
      );
    case 'MasterCard':
      return Image.asset(
        AppImages.master_card,
        fit: BoxFit.cover,
      );

    case 'Discover':
      return Image.asset(
        AppImages.master_card,
        fit: BoxFit.cover,
      );
    case 'Mozaic':
      return Image.asset(
        AppImages.mozaicM,
        fit: BoxFit.cover,
      );
    case '':
      return Image.asset(
        AppImages.bankPng,
        fit: BoxFit.cover,
      );
    default:
      return FittedBox(
          child: Icon(
        Icons.credit_card,
        size: 48.w,
      ));
  }
}

Widget successStatusBlock({
  required String amount,
  String status = '',
}) {
  return Column(
    children: [
      Container(
        padding: EdgeInsets.only(left: 3, right: 3, top: 4, bottom: 3),
        decoration: BoxDecoration(
            color: status == 'posted' || status == 'sent' || status == 'completed' || status == 'received'
                ? Color(0xFF22C55E).withOpacity(0.2)
                : status == 'pending' || status == 'processing'
                    ? Color(0xFF31E1F9).withOpacity(0.2)
                    : status == 'declined' || status == 'suspended'
                        ? Color(0xFFFFCA63).withOpacity(0.2)
                        : Color(0xFFFFCA63).withOpacity(0.2),
            shape: BoxShape.circle),
        child: Center(
          child: status == 'posted' || status == 'sent' || status == 'completed' || status == 'received'
              ? Icon(
                  CupertinoIcons.checkmark_circle_fill,
                  color: Color(0xFF22C55E),
                  size: 28.0,
                )
              : status == 'pending' || status == 'processing'
                  ? Icon(
                      CupertinoIcons.clock_fill,
                      color: Color(0xFF31E1F9),
                      size: 28.0,
                    )
                  : status == 'declined' || status == 'suspended'
                      ? Icon(
                          Icons.cancel,
                          color: Color(0xFFFE768E),
                          size: 28.0,
                        )
                      : Icon(
                          Icons.cancel,
                          color: Color(0xFFFE768E),
                          size: 28.0,
                        ),
        ),
      ),
      SizedBox(height: 12.0.h),
      StrokeText(
        text: status == 'posted' || status == 'sent' || status == 'completed' || status == 'received'
            ? 'transferSuccess'.tr
            : status == 'pending' || status == 'processing'
                ? 'transferPending'.tr
                : status == 'declined' || status == 'suspended'
                    ? 'failed'.tr
                    : 'failed'.tr,
        textStyle: interTextStyle.copyWith(
          fontSize: 18.sp,
          color: status == 'posted' || status == 'sent' || status == 'completed' || status == 'received'
              ? Color(0xFF22C55E)
              : status == 'pending' || status == 'processing'
                  ? Color(0xFF31E1F9)
                  : status == 'declined' || status == 'suspended'
                      ? Color(0xFFFE768E)
                      : Color(0xFFFE768E),
          fontWeight: FontWeight.w600,
        ),
        strokeColor: Colors.black,
        strokeWidth: 2.0,
      ),
      Text(
        amount,
        style: interTextStyle.copyWith(
          fontSize: 24.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ],
  );
}

Widget addAccountTextButton({
  required void Function()? onPressed,
}) {
  return TextButton(
    onPressed: onPressed,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.add_rounded,
          color: AppColors.lightPurpleColor,
          size: 14.0.sp,
        ),
        SizedBox(width: 6.0.w),
        Text(
          'add'.tr,
          style: interTextStyle.copyWith(
            color: AppColors.lightPurpleColor,
            fontSize: 14.0.sp,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
            height: 1.0,
            decorationColor: AppColors.lightPurpleColor,
          ),
        ),
      ],
    ),
  );
}
