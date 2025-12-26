import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

TextStyle customButtonTextStyle = const TextStyle(
  color: AppColors.textWhiteColor,
  fontWeight: FontWeight.w600,
  fontSize: 12,
  fontFamily: 'Inter',
);

TextStyle interTextStyle = const TextStyle(
  color: AppColors.textWhiteColor,
  fontWeight: FontWeight.w400,
  fontFamily: 'Inter',
);

TextStyle errorTextStyle = interTextStyle.copyWith(
  color: Color(0xFFFE768E),
);

dynamic border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(8.h)),
    borderSide: BorderSide(width: 2.w, color: AppColors.dividerColor));

dynamic errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(10.h)),
    borderSide: BorderSide(
      width: 1.w,
      color: Color(0xFFFE768E),
    ));

dynamic focusedErrorBorder = errorBorder;
