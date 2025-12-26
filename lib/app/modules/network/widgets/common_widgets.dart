import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

invitesView(
    {required String avatar,
    required String name,
    required String emailAddress,
    required bool isAccepted,
    required void Function() acceptOnTap,
    required void Function() declineOnTap,
    bool isForImpUpdate = false}) {
  return isAccepted
      ? const SizedBox()
      : Container(
          padding: EdgeInsets.all(16.0),
          margin: EdgeInsets.only(bottom: 8.0),
          decoration: BoxDecoration(
            color: Color(0xFF2A334C),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Column(
            children: [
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
                  name,
                  maxLines: isForImpUpdate ? 3 : 1,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.0.sp,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                subTitle: Text(
                  emailAddress,
                  maxLines: isForImpUpdate ? 3 : 1,
                  style: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0.sp,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                spaceLeadingTitle: 8.0,
                spaceTitleSubTitle: 4.0,
              ),
              SizedBox(height: isAccepted || isForImpUpdate ? 0 : 12.0.h),
              isAccepted
                  ? const SizedBox()
                  : isForImpUpdate
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            GestureDetector(
                              onTap: declineOnTap,
                              child: Container(
                                margin: EdgeInsets.only(top: 12.h, right: 8.w),
                                height: 31.h,
                                child: Center(
                                  child: Text(
                                    'decline'.tr,
                                    style: interTextStyle.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.sp,
                                        color: AppColors.whiteColor,
                                        height: 1.45),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: acceptOnTap,
                              child: Container(
                                margin: EdgeInsets.only(top: 12.h),
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                height: 31.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30.w),
                                  border: Border.all(
                                    color: AppColors.lightPurpleColor,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline,
                                        size: 18.w,
                                        color: AppColors.lightPurpleColor),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'accept'.tr,
                                      style: interTextStyle.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.sp,
                                          color: AppColors.lightPurpleColor,
                                          height: 1.45),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: acceptOnTap,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 8.0, horizontal: 20.0),
                                  decoration: BoxDecoration(
                                    color: AppColors.buttonColor,
                                    borderRadius: BorderRadius.circular(50.0),
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        isAccepted
                                            ? Padding(
                                                padding: EdgeInsets.only(
                                                    right: 5.0.w),
                                                child: Icon(
                                                  Icons
                                                      .check_circle_outline_rounded,
                                                  color: Colors.white,
                                                  size: 20.0.sp,
                                                ),
                                              )
                                            : const SizedBox(),
                                        Text(
                                          isAccepted ? 'Accepted' : 'Accept',
                                          style: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 14.0.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.0.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: declineOnTap,
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50.0),
                                    border:
                                        Border.all(color: Color(0xFF99A0A7)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Decline',
                                      style: interTextStyle.copyWith(
                                        color: AppColors.secondaryTextColor,
                                        fontSize: 14.0.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
            ],
          ),
        );
}
