import 'package:flutter/material.dart';

import '../data/app_colors.dart';
import '../data/text_styles.dart';
import '../data/utils.dart';

class CustomButton extends StatelessWidget {
  final Widget? child;
  final String buttonLabel;
  final void Function()? onPressed;
  final Color? backgroundColor;
  final double? width, height, elevation,borderRadius;
  final EdgeInsetsGeometry? padding, margin;
  final ButtonStyle? buttonStyle;
  final Widget? iconWidget;
  final BorderSide? borderSide;
  final bool gradientDecoration;
  final bool isDisable;


  const CustomButton({
    super.key,
    this.child,
    required this.buttonLabel,
    required this.onPressed,
    this.iconWidget,
    this.borderRadius,
    this.backgroundColor,
    this.width,
    this.height,
    this.padding,
    this.elevation,
    this.margin,
    this.buttonStyle,
    this.borderSide,
    this.gradientDecoration = false,
    this.isDisable = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        height: height ?? 50,
        width: width ?? kWidth * 0.95,
        margin: margin,
        padding: padding,
        child: ElevatedButton(
          onPressed: onPressed,
          style: buttonStyle ??
              ElevatedButton.styleFrom(
                elevation: elevation ?? 5,
                textStyle: customButtonTextStyle,
                backgroundColor: backgroundColor ?? AppColors.buttonColor,
                splashFactory: isDisable
                    ? NoSplash.splashFactory
                    : InkRipple.splashFactory,
                side: borderSide ??
                    const BorderSide(width: 1, color: AppColors.textWhiteColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius ??50),
                ),
              ),
          child: child ??
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: iconWidget ?? const SizedBox.shrink(),
                  ),
                  Text(
                    buttonLabel,
                    style: customButtonTextStyle,
                  ),
                ],
              ),
        ),
      ),
    );
  }
}
