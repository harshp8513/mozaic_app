import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/app_colors.dart';

class CustomTextFormField extends StatelessWidget {
  final bool? autocorrect;
  final InputBorder? focusedBorder, enabledBorder, errorBorder;
  final InputDecoration? decoration;
  final BoxConstraints? boxConstraints;
  final Widget? prefixIcon, suffixIcon, prefix, suffix;
  final String? hintText, labelText, prefixText;
  final Color? fillColor, cursorColor;
  final bool? filled, obscureText;
  final TextStyle? textStyle, hintStyle, labelStyle;
  final TextInputType? keyboardType;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final Function(PointerDownEvent)? onTapOutside;
  final Function(String)? onChanged;
  final void Function()? onTap;
  final String? Function(String?)? validator;
  final Function(String?)? onSaved;
  final Function(String)? onFieldSubmitted;
  final double? height;
  final List<TextInputFormatter> inputFormatters;
  final AutovalidateMode? autoValidateMode;
  final TextStyle? errorStyle;
  final InputBorder? focusedErrorBorder;
  final InputBorder? border;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final int? errorMaxLines;
  final bool? isDense;
  final EdgeInsetsGeometry? contentPadding;
  final TextCapitalization? textCapitalization;
  final TextInputAction? textInputAction;
  final bool? readOnly;
  final bool? enabled;

  const CustomTextFormField({
    Key? key,
    this.hintText,
    this.labelText,
    this.prefixText,
    required this.controller,
    this.focusNode,
    this.onTapOutside,
    this.onChanged,
    this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.focusedBorder,
    this.enabledBorder,
    this.errorBorder,
    this.decoration,
    this.boxConstraints,
    this.fillColor,
    this.filled,
    this.cursorColor,
    this.textStyle,
    this.hintStyle,
    this.labelStyle,
    this.obscureText,
    this.keyboardType,
    this.validator,
    this.onSaved,
    this.onFieldSubmitted,
    this.height,
    this.autoValidateMode,
    this.inputFormatters = const [],
    this.errorStyle,
    this.focusedErrorBorder,
    this.border,
    this.maxLength,
    this.maxLines,
    this.minLines,
    this.errorMaxLines,
    this.isDense,
    this.contentPadding,
    this.textCapitalization,
    this.textInputAction,
    this.readOnly,
    this.enabled,
    this.autocorrect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      cursorColor: cursorColor ?? Colors.white,
      keyboardType: keyboardType,
      autocorrect: autocorrect ?? true,
      enableSuggestions: false,
      style: textStyle,
      focusNode: focusNode,
      maxLength: maxLength,
      maxLines: maxLines ?? 1,
      minLines: minLines ?? 1,
      obscureText: obscureText ?? false,
      obscuringCharacter: '*',
      onChanged: onChanged,
      enabled: enabled,
      onTap: onTap,
      onFieldSubmitted: onFieldSubmitted,
      textInputAction: textInputAction ?? TextInputAction.next,
      textCapitalization: textCapitalization ?? TextCapitalization.sentences,
      decoration: InputDecoration(
        fillColor: fillColor,
        filled: filled,
        counterText: '',
        contentPadding: contentPadding,
        hintText: hintText,
        hintStyle: hintStyle,
        labelStyle: labelStyle,
        prefixText: prefixText,
        border: border ??
            OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.h)), borderSide: BorderSide(width: 2.w, color: AppColors.dividerColor)),
        focusedBorder: focusedBorder ??
            OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.h)), borderSide: BorderSide(width: 2.w, color: AppColors.dividerColor)),
        enabledBorder: enabledBorder ??
            OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(8.h)), borderSide: BorderSide(width: 2.w, color: AppColors.dividerColor)),
        // focusedBorder: focusedBorder,
        // enabledBorder: enabledBorder,
        errorStyle: errorStyle,
        errorBorder: errorBorder,
        focusedErrorBorder: focusedErrorBorder,
        labelText: labelText,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        suffix: suffix,
        prefix: prefix,
        errorMaxLines: errorMaxLines,
        isDense: isDense,
        prefixIconConstraints: boxConstraints ??
    BoxConstraints(
    minWidth: 48.0,
    minHeight: 48.0,
    )
      ),
      readOnly: readOnly ?? false,
      inputFormatters: inputFormatters,
      validator: validator,
    );
  }
}
