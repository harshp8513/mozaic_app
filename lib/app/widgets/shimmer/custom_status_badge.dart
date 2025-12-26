import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

///green round badge
Widget greenRoundBadge() {
  return Container(
    height: 14.0.h,
    width: 14.0.w,
    padding: const EdgeInsets.all(3.0),
    decoration: BoxDecoration(
      color: const Color(0xFF22C55E).withOpacity(0.4),
      shape: BoxShape.circle,
    ),
    child: Container(
      decoration: const BoxDecoration(
        color: Color(0xFF22C55E),
        shape: BoxShape.circle,
      ),
    ),
  );
}

///red round badge
Widget redRoundBadge() {
  return Container(
    height: 14.0.h,
    width: 14.0.w,
    padding: const EdgeInsets.all(3.0),
    decoration: BoxDecoration(
      color: const Color(0xFFEB1414).withOpacity(0.4),
      shape: BoxShape.circle,
    ),
    child: Container(
      decoration: const BoxDecoration(
        color: Color(0xFFEB1414),
        shape: BoxShape.circle,
      ),
    ),
  );
}
