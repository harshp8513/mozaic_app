import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/utils.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double? height, width;
  final Widget? leadingWidget, middleWidget, trailingWidget;
  final bool isLeadingWidget,
      isMiddleWidget,
      isTrailingWidget,
      needCenteredLogo;
  final bool? bottomSafeArea;
  final Color? backgroundColor;
  final Decoration? decoration;
  final EdgeInsetsGeometry? margin, padding;

  const CustomAppBar({
    super.key,
    required this.isLeadingWidget,
    required this.isMiddleWidget,
    required this.isTrailingWidget,
    this.needCenteredLogo = false,
    this.bottomSafeArea,
    this.height,
    this.width,
    this.leadingWidget,
    this.middleWidget,
    this.trailingWidget,
    this.backgroundColor,
    this.decoration,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: height ?? 60,
      margin: margin,
      padding:
          padding ?? EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h),
      decoration: decoration ??
          BoxDecoration(color: backgroundColor ?? Colors.transparent),
      // color: Colors.amber,
      width: width ?? Get.mediaQuery.size.width,
      child: SafeArea(
        bottom: bottomSafeArea ?? true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isLeadingWidget) leadingWidget!,
            if (isMiddleWidget) middleWidget!,
            if (needCenteredLogo)
              SizedBox(
                height: kIsIPad ? 38.h : 28.h,
                width: kIsIPad ? 126.w : 116.w,
                child: Image.asset(
                  AppImages.gradientLogo,
                  fit: BoxFit.fill,
                ),
              ),
            if (isTrailingWidget) trailingWidget!,
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height ?? 60);
}
