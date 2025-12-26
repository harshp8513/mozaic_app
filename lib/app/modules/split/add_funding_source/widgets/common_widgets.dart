import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

Widget paymentMethodFlowHeadings({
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

Widget accountDetails({String title = '', description, bool showIcon = false}) {
  return Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Container(
      width: kWidth,
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: listTile(
        title: Text(
          title,
          style: interTextStyle.copyWith(
            color: AppColors.secondaryTextColor,
            fontWeight: FontWeight.w500,
            fontSize: 14.0.sp,
          ),
        ),
        subTitle: Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: interTextStyle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.whiteColor,
          ),
        ),
        trailing: showIcon
            ? Padding(
              padding: const EdgeInsets.only(left: 14.0),
              child: GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: description)).then((value) {
                    Toast.successToast(message: 'Copied to clipboard');
                  });
                },
                child: SvgPicture.asset(
                  AppImages.copyIcon,
                  width: 22.w,
                  height: 22.h,
                ),
              ),
            )
            : SizedBox.shrink(),
        spaceLeadingTitle: 0,
        spaceTitleSubTitle: 5.0,
      ),
      // child: Row(
      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //   children: [
      //     Expanded(
      //       flex: 4,
      //       child: Column(
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           Text(
      //             title,
      //             style: interTextStyle.copyWith(
      //               color: AppColors.secondaryTextColor,
      //               fontWeight: FontWeight.w500,
      //               fontSize: 14.0.sp,
      //             ),
      //           ),
      //           SizedBox(height: 5),
      //           Text(
      //             description,
      //             maxLines: 2,
      //             softWrap: true,
      //             textAlign: TextAlign.start,
      //             style: interTextStyle.copyWith(
      //               fontSize: 16.sp,
      //               fontWeight: FontWeight.w600,
      //               color: AppColors.whiteColor,
      //             ),
      //           ),
      //         ],
      //       ),
      //     ),
      //     showIcon
      //         ? Expanded(
      //             child: Column(
      //             mainAxisAlignment: MainAxisAlignment.end,
      //             crossAxisAlignment: CrossAxisAlignment.end,
      //             children: [
      //               SvgPicture.asset(
      //                 AppImages.copyIcon,
      //                 width: 22.w,
      //                 height: 22.h,
      //               ),
      //             ],
      //           ))
      //         : SizedBox.shrink(),
      //   ],
      // ),
    ),
  );
}

Widget adsenseInformation({String title = '', description, bool isRichText = false, void Function()? launchAdSenseUrl}) {
  return Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title.',
          style: interTextStyle.copyWith(
            fontSize: 16.sp,
            color: AppColors.whiteColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 8), // Space between number and text
        isRichText
            ? Expanded(
                child: RichText(
                  text: TextSpan(
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(text: 'goToThe'.tr),
                      TextSpan(
                        text: 'googleAdSenseWebsite'.tr,
                        style: TextStyle(
                          color: AppColors.lightPurpleColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = launchAdSenseUrl,
                      ),
                      TextSpan(
                          text: 'andLogUsingGoogleAccountCredentials'.tr,
                          style: TextStyle(
                            decoration: TextDecoration.none,
                          )),
                    ],
                  ),
                  softWrap: true,
                ),
              )
            : Expanded(
                child: Text(
                  description,
                  style: interTextStyle.copyWith(
                    fontSize: 16.sp,
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      ],
    ),
  );
}

Widget bankCardDetails({String cardNumber = '', cardName, bool isSelected = false}) {
  return isSelected
      ? Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Color(0x206154FD),
            border: Border.all(color: AppColors.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2), // Border width
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.dividerColor, // 💠 Your desired border color
                    width: 1.w,
                  ),
                ),

                child: CircleAvatar(
                    backgroundColor: Color(0xFF1D2335),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset(
                        AppImages.bankPng,
                        width: 24,
                      ),
                    )),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cardNumber,
                      style: interTextStyle.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      cardName,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(
                AppImages.roundedCircleWhite,
                width: 24.w,
              ),
            ],
          ),
        )
      : Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF2A334C),
            // border: Border.all(color: AppColors.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2), // Border width
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.dividerColor, // 💠 Your desired border color
                    width: 1.w,
                  ),
                ),

                child: CircleAvatar(
                    backgroundColor: Color(0xFF1D2335),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset(
                        AppImages.bankPng,
                        width: 24,
                      ),
                    )),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cardNumber,
                      style: interTextStyle.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      cardName,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(
                AppImages.roundedCircleBlank,
                width: 24.w,
              ),
            ],
          ),
        );
}

Widget addCustomButton({String title = '', required void Function() onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: kWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppColors.dividerColor,
          width: 1.sp,
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add,
            color: AppColors.whiteColor,
            size: 24.w,
          ),
          SizedBox(width: 12.w),
          Text(
            title,
            style: interTextStyle.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  );
}
