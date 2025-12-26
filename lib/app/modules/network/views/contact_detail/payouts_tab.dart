import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/network/controllers/contact_detail_controller.dart';
import 'package:mozaic/app/modules/network/widgets/contact_detail_widgets.dart';

class PayoutsTab extends StatefulWidget {
  const PayoutsTab({super.key});

  @override
  State<PayoutsTab> createState() => _PayoutsTabState();
}

class _PayoutsTabState extends State<PayoutsTab> {
  ContactDetailController controller = Get.put(ContactDetailController());
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.0.h),
          Text(
            'cardInformation'.tr,
            style: interTextStyle.copyWith(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.0.h),
          infoForUserBox(userName: controller.userData.value.displayName ?? ''),
          SizedBox(height: 50.0.h),
          Center(child: emptyPaymentMethod()),
        ],
      ),
    );
  }
}
