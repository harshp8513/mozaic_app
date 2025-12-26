import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

import '../../../data/utils.dart';

TabBar contactTabBar({
  required TabController controller,
  required List<Widget> tabs,
  required void Function(int) onTap,
}) {
  return TabBar(
    controller: controller,
    padding: EdgeInsets.zero,
    tabAlignment: TabAlignment.fill,
    labelPadding: const EdgeInsets.all(0),
    indicatorColor: AppColors.buttonColor,
    dividerColor: Color(0xFF364670),
    labelColor: Colors.white,
    unselectedLabelColor: Color(0xFF747C91),
    indicatorSize: TabBarIndicatorSize.tab,
    onTap: onTap,
    indicatorWeight: 2.5,
    labelStyle: interTextStyle.copyWith(
      fontSize: 15.sp,
      fontWeight: FontWeight.w600,
    ),
    tabs: tabs,
  );
}

Widget userContactDetail({
  required String avatar,
  required String name,
  required String status,
  required String email,
  required File img,
  required void Function() avatarOnTap,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 20.0),
    child: listTile(
      leading: GestureDetector(
        onTap: status == 'invited' ? () {} : () {},
        child: SizedBox(
          height: 100.0.h,
          width: 100.0.w,
          child: Stack(
            children: [
              Container(
                height: 90.0.h,
                width: 85.0.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: img.path != ''
                    ? CircleAvatar(
                        radius: 5.w,
                        backgroundImage: FileImage(img),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(100.0),
                        child: networkImage(
                          imageUrl: avatar,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      title: Text(
        capitalizeWords(name),
        maxLines: 1,
        style: interTextStyle.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 20.0.sp,
          color: Colors.white,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      subTitle: status == 'invited'
          ? Text(
              status == 'invited' ? 'invited'.tr : 'accepted'.tr,
              maxLines: 1,
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14.0.sp,
                color: status == 'invited' ? Color(0xFF82F4FB) : Color(0xFFDDF88B),
                overflow: TextOverflow.ellipsis,
              ),
            )
          : Text(
              email,
              maxLines: 1,
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14.0.sp,
                color: AppColors.secondaryTextColor,
                overflow: TextOverflow.ellipsis,
              ),
            ),
      spaceLeadingTitle: 10.0,
      spaceTitleSubTitle: 2.0,
    ),
  );
}

Widget contactDetailField({
  required TextEditingController controller,
  required String hintText,
  required String labelText,
  required void Function(String) onChanged,
  required String? Function(String?) validator,
  int maxLines = 1,
  bool alignLabelWithHint = false,
  TextInputType keyboardType = TextInputType.text,
  Widget? prefixIcon,
  bool readOnly = false,
  bool enabled = false,
}) {
  return TextFormField(
    controller: controller,
    cursorColor: Colors.white,
    readOnly: readOnly,
    keyboardType: keyboardType,
    enabled: enabled,
    style: interTextStyle.copyWith(
      fontSize: 16.0.sp,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    ),
    maxLines: maxLines,
    decoration: InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
      alignLabelWithHint: alignLabelWithHint,
      labelText: labelText,
      labelStyle: interTextStyle.copyWith(
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
        color: Color(0xFF747C91),
      ),
      hintStyle: interTextStyle.copyWith(
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
        color: Color(0xFF747C91),
      ),
      contentPadding: EdgeInsets.fromLTRB(16.0.w, 8.0.h, 6.0.w, 8.0.h),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF364670), width: 2.0),
        borderRadius: BorderRadius.circular(8.0.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF364670), width: 2.0),
        borderRadius: BorderRadius.circular(8.0.w),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFF364670),
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFF364670),
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
    ),
    onChanged: onChanged,
    validator: validator,
  );
}

Widget resendEmailText({
  required void Function() onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Row(
      children: [
        Image.asset(
          AppImages.mail,
          color: AppColors.lightPurpleColor,
          height: 20.0.h,
          width: 20.0.w,
        ),
        SizedBox(width: 6.0.w),
        Text(
          'resendEmailInvite'.tr,
          style: interTextStyle.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 14.0.sp,
            color: AppColors.lightPurpleColor,
          ),
        ),
      ],
    ),
  );
}

Widget infoForUserBox({required String userName}) {
  return Container(
    padding: EdgeInsets.all(12.0),
    decoration: BoxDecoration(
      border: Border.all(color: Color(0xFF82F4FB)),
      borderRadius: BorderRadius.circular(12.0),
    ),
    child: listTile(
      leading: Container(
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: Color(0xFF82F4FB).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          AppImages.subtract,
          height: 20.0.h,
          width: 20.0.w,
        ),
      ),
      title: RichText(
        text: TextSpan(
          text: '$userName ' + 'managesTheseDetails'.tr,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      spaceTitleSubTitle: 0,
      spaceLeadingTitle: 12.0,
    ),
  );
}

Widget emptyPaymentMethod() {
  return Column(
    children: [
      Image.asset(
        AppImages.noPaymentMethod,
        height: 100.0.h,
        width: 100.0.w,
      ),
      SizedBox(height: 24.0.h),
      Text(
        'noPaymentMethod'.tr,
        style: interTextStyle.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 16.0.sp,
        ),
      ),
      SizedBox(height: 4.0.h),
      Text(
        'thisUserDoesNotHaveAPayoutMethodOnFileYet'.tr,
        textAlign: TextAlign.center,
        style: interTextStyle.copyWith(
          color: AppColors.secondaryTextColor,
          fontWeight: FontWeight.w500,
          fontSize: 14.0.sp,
        ),
      ),
    ],
  );
}
