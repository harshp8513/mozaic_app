import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

Widget paymentMethodFlowHeadings({
  required String text,
}) {
  return Text(
    text,
    style: interTextStyle.copyWith(
      fontSize: 24.0.sp,
      fontWeight: FontWeight.w600,
    ),
  );
}

Widget errorMessage({String errorMessage = ''}) {
  return Container(
    padding: EdgeInsets.all(12.0),
    decoration: BoxDecoration(
      border: Border.all(
        color: Color(0xFFFE768E),
      ),
      borderRadius: BorderRadius.circular(12.0),
    ),
    child: listTile(
      leading: Container(
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFFE768E).withOpacity(0.1),
        ),
        child: Align(
          alignment: Alignment.center,
          child: Icon(
            CupertinoIcons.clear_thick_circled,
            color: Color(0xFFFE768E),
            size: 16.0,
          ),
        ),
      ),
      title: Text(
        errorMessage.isNotEmpty
            ? errorMessage
            : 'thisAccountOrDebitCardCannotBeAdded'.tr,
        style: interTextStyle.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 14.0.sp,
          color: Colors.white,
        ),
      ),
      trailing: Icon(
        CupertinoIcons.clear_thick,
        size: 20.0,
        color: Color(0xFF99A0A7),
      ),
      spaceLeadingTitle: 12.0,
      spaceTitleSubTitle: 0,
    ),
  );
}
