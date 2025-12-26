import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/transfer_funds/widgets/common_widgets.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

Widget paymentPayoutMethodUI({
  required String brand,
  required String title,
  required String lastFour,
  required String expDate,
  required String paymentMethodType,
  String isVerified = '',
  String id = '',
  String isFrom = '',
  required bool shouldCallWallet,
}) {
  return Container(
    padding: EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Color(0xFF2A334C),
      borderRadius: BorderRadius.circular(8.0),
    ),
    child: Column(
      children: [
        leadingTopListTile(
          leading: Container(
            height: 45.0,
            width: 45.0,
            padding: EdgeInsets.all(9.0),
            decoration: BoxDecoration(
              color: Color(0xFF1D2335),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: getCardImage(brand),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 10.0.w),
              isFrom == 'transfer' ? Container(
                padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: Color(0xFF5DFE98),
                  borderRadius: BorderRadius.circular(50.0),
                ),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.check_mark_circled,
                      color: Colors.black,
                      size: 15.0.sp,
                    ),
                    SizedBox(width: 4.0.w),
                    Text(
                      'verified'.tr,
                      style: interTextStyle.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 13.0.sp,
                        color: Colors.black,
                      ),
                    ),
                  ],
                )
              ) : paymentMethodType == 'Bank'
                  ? Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: isVerified == 'verified' ? Color(0xFF5DFE98) : Color(0xFFFE768E),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: isVerified == 'verified'
                          ? Row(
                              children: [
                                Icon(
                                  CupertinoIcons.check_mark_circled,
                                  color: Colors.black,
                                  size: 15.0.sp,
                                ),
                                SizedBox(width: 4.0.w),
                                Text(
                                  'verified'.tr,
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.0.sp,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            )
                          : isVerified.isNotEmpty
                              ? Text(
                                  'unverified'.tr,
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.0.sp,
                                    color: Colors.black,
                                  ),
                                )
                              : const SizedBox(),
                    )
                  : const SizedBox(),
            ],
          ),
          subTitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paymentMethodType == 'Card' ? 'cardNumber'.tr : 'accountNumber'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 13.0.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  Text(
                    paymentMethodType == 'Card' ? '**** **** **** $lastFour' : '*******$lastFour',
                    style: interTextStyle.copyWith(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.whiteColor,
                    ),
                  )
                ],
              ),
              expDate.isNotEmpty
                  ? Row(
                      children: [
                        SizedBox(
                          height: 28.0.h,
                          child: VerticalDivider(
                            color: Color(0xFF364670),
                            thickness: 1.5,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'expDate'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 13.0.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                            Text(
                              expDate,
                              style: interTextStyle.copyWith(
                                fontSize: 15.0.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.whiteColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox(),
            ],
          ),
          spaceLeadingTitle: 12.0,
          spaceTitleSubTitle: 4.0,
        ),
        isVerified == 'created' && paymentMethodType == 'Bank'
            ? GestureDetector(
                onTap: () {
                  if (shouldCallWallet) {
                    Get.toNamed('/payment-verification-view-payment-flow', arguments: [title, lastFour, id, isFrom]);
                  } else {
                    // Get.toNamed('/payment-verification-view', arguments: [lastFour, shouldCallWallet]);
                    Get.toNamed('/payment-verification-view-payment-flow', arguments: [title, lastFour, id, isFrom]);
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(16.0),
                  margin: EdgeInsets.only(top: 16.0),
                  decoration: BoxDecoration(
                    color: AppColors.appWhiteColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            AppImages.warningRound,
                            height: 20.0.h,
                            width: 20.0.w,
                          ),
                          SizedBox(width: 6.0.w),
                          Text(
                            'verifyPaymentMethod'.tr,
                            style: interTextStyle.copyWith(
                              color: Color(0xFFFFCA63),
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.0.w),
                      Text(
                        'verifyPaymentMethodInfo'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 15.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.0.w),
                      Container(
                        height: 40.h,
                        width: 130.w,
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Center(
                          child: Text(
                            'verifyNow'.tr,
                            style: interTextStyle.copyWith(
                              fontSize: 16.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : SizedBox(),
      ],
    ),
  );
}
