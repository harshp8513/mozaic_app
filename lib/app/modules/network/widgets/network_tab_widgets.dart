import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';

Widget networkTabAppBar({
  required void Function() onTap,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 24.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'contacts'.tr,
          style: interTextStyle.copyWith(
            fontSize: 20.0.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        // GestureDetector(
        //   onTap: onTap,
        //   child: Container(
        //     padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        //     decoration: BoxDecoration(
        //       color: AppColors.buttonColor,
        //       shape: BoxShape.circle,
        //     ),
        //     child: Icon(Icons.add_rounded),
        //   ),
        // ),
      ],
    ),
  );
}


Widget searchField({
  required void Function(String) onChanged,
  required TextEditingController controller,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 24.0),
    child: TextFormField(
      controller: controller,
      cursorColor: Colors.white,
      keyboardType: TextInputType.text,
      style: interTextStyle.copyWith(
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0),
        ),
        hintText: 'search'.tr,
        hintStyle: interTextStyle.copyWith(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.w500,
          color: Color(0xFF747C91),
        ),
        prefixIcon: const Icon(CupertinoIcons.search),
        prefixIconColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.focused) ? Colors.white : Colors.grey),
        contentPadding: EdgeInsets.fromLTRB(6.0.w, 8.0.h, 6.0.w, 8.0.h),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0.w),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0.w),
        ),
      ),
      onChanged: onChanged,
    ),
  );
}

Future invitationDeclineDialog({
  required void Function() yesTap,
  required void Function() cancelTap,
}) {
  return Get.dialog(
    barrierDismissible: false,
    SimpleDialog(
      backgroundColor: Color(0xFF1d2336),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      children: [
        SizedBox(height: 20.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'declineContact'.tr,
                style: interTextStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.sp,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.0.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'doYouWantToDeclineThisContact'.tr,
            style: interTextStyle.copyWith(
              color: AppColors.secondaryTextColor,
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(height: 20.0.h),
        Divider(
          color: Color(0xFF364670),
          thickness: 1.5,
        ),
        SizedBox(height: 10.0.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: cancelTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      border: Border.all(color: Color(0xFF99A0A7)),
                    ),
                    child: Center(
                      child: Text(
                        'cancel'.tr,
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
              SizedBox(width: 16.0.w),
              Expanded(
                child: GestureDetector(
                  onTap: yesTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    decoration: BoxDecoration(
                      color: AppColors.buttonColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Center(
                      child: Text(
                        'yes'.tr,
                        style: interTextStyle.copyWith(
                          color: Colors.white,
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
        ),
      ],
    ),
  );
}
