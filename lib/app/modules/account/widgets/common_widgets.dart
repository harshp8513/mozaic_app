import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

accountUserInfo(
    {required String userImage,
    required String name,
    required String nickname,
    required bool shoTag}) {
  return Row(
    children: [
      Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: const GradientBoxBorder(
            gradient: LinearGradient(
              colors: [
                Color(0xFF991EFF),
                Color(0xFF42E9FF),
              ],
            ),
          ),
        ),
        child: Container(
            margin: EdgeInsets.all(5.6),
            height: 72.w,
            width: 72.w,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(200.0.w))),
            child: userImage == ''
                ? Image.asset(
                    AppImages.profile,
                    fit: BoxFit.cover,
                  )
                : networkImage(imageUrl: userImage)),
      ),
      SizedBox(
        width: 14.w,
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nickname == 'null' ? 'N/A' : nickname,
              style: interTextStyle.copyWith(
                  color: AppColors.textWhiteColor, fontSize: 24.sp),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryTextColor,
                fontSize: 18.sp,
              ),
            ),
            SizedBox(
              height: 8.h,
            ),
            Container(
              padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
              decoration: BoxDecoration(
                  color: Color(0xFFDDF88B).withOpacity(0.10),
                  borderRadius: BorderRadius.circular(25)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  shoTag
                      ? SvgPicture.asset(
                          AppImages.verifiedLemon,
                          height: 18,
                        )
                      : SizedBox.shrink(),
                  SizedBox(
                    width: 6.w,
                  ),
                  Text(
                    shoTag ? 'verified'.tr : 'notVerified'.tr,
                    style: interTextStyle.copyWith(
                        color: shoTag ? Color(0xFFDDF88B) : Color(0xFF82F4FB),
                        fontWeight: FontWeight.w500,
                        fontSize: 16.sp),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    ],
  );
}

paymentUserInfo({required String name}) {
  return Container(
    padding: EdgeInsets.only(left: 10, right: 10, bottom: 5, top: 5),
    decoration: BoxDecoration(
        color: Color(0xFFDDF88B).withOpacity(0.10),
        borderRadius: BorderRadius.circular(25)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          AppImages.verifiedLemon,
          height: 18,
        ),
        SizedBox(
          width: 6.w,
        ),
        Text(
          name,
          style: interTextStyle.copyWith(
              color: Color(0xFFDDF88B),
              fontWeight: FontWeight.w500,
              fontSize: 12.sp),
        ),
      ],
    ),
  );
}

imgSelectionOption({
  required IconData optionIcon,
  required String optionText,
  required void Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        color: AppColors.disableButtonColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            optionIcon,
            color: Colors.white,
            size: 24.0,
          ),
          Text(
            optionText,
            style: interTextStyle.copyWith(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
