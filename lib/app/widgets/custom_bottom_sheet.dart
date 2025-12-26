import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';

import '../data/text_styles.dart';

class CustomBottomSheet {
  show(
      {required BuildContext context,
      required Widget Function(BuildContext) builder}) async {
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Color(0xFF1D2335),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.0),
          topRight: Radius.circular(30.0),
        ),
      ),
      builder: builder,
    );
  }
}

class CustomGetBottomSheet {
  show({
    required BuildContext context,
    required Widget Function(BuildContext) builder,
    bool? showDragHandle,
  }) async {
    return Get.bottomSheet(
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: BottomSheet(
          onClosing: () {},
          enableDrag: true,
          backgroundColor: AppColors.backgroundColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          builder: builder,
          showDragHandle: showDragHandle ?? false,
        ),
      ),
      isDismissible: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
    );
  }
}

Widget BottomSheetHeader({required String title}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      SizedBox(
        height: 30.w,
        width: 30.w,
      ),
      Expanded(
        child: Text(
          title,
          style: interTextStyle.copyWith(
              fontSize: 20.sp, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ),
      GestureDetector(
        onTap: () {
          Get.back();
        },
        child: Container(
          margin: EdgeInsets.only(left: 24.w),
          padding: const EdgeInsets.all(6),
          child: const Icon(Icons.close_rounded),
        ),
      ),
    ],
  );
}
