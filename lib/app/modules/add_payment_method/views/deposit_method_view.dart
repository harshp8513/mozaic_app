import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/add_payment_method/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

class DepositMethodView extends StatefulWidget {
  const DepositMethodView({super.key});

  @override
  State<DepositMethodView> createState() => _DepositMethodViewState();
}

class _DepositMethodViewState extends State<DepositMethodView> {
  List<Map> data = [
    {
      'icon': AppImages.bankPng,
      'title': 'bank',
      'description': 'noFeeForSendingMoney',
    },
    {
      'icon': AppImages.walletPng,
      'title': 'debitCard',
      'description': 'feeForSendingMoney',
    },
  ];
  final c = Get.put(IdentificationController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'DepositMethodView');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.0.h),
            paymentMethodFlowHeadings(
              text: 'selectPaymentMethodType'.tr,
            ),
            SizedBox(height: 32.0.h),
            ListView.builder(
              itemCount: data.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) => Obx(
                () => GestureDetector(
                  onTap: () {
                    c.selectedDepositMethodIndex.value = index;
                  },
                  child: _methodOption(
                    index: index,
                    icon: data[index]['icon'],
                    title: data[index]['title'],
                    description: data[index]['description'],
                  ),
                ),
              ),
            ),
            // _linkACardOrBank(),
          ],
        ),
      ),
    );
  }

  _methodOption({
    required int index,
    required String icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: EdgeInsets.all(12.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: AppColors.disableButtonColor,
        borderRadius: BorderRadius.circular(12.0),
        border: c.selectedDepositMethodIndex.value == index
            ? const GradientBoxBorder(
                width: 2.0,
                gradient: LinearGradient(
                  stops: [0, 1],
                  begin: Alignment(0.26, -1.4),
                  end: Alignment(0.29, 1.4),
                  colors: [
                    Color(0xFF9821FF),
                    Color(0xFF54BFFF),
                  ],
                ),
              )
            : Border.all(
                color: Colors.transparent,
                width: 2.0,
              ),
      ),
      child: listTile(
        leading: Container(
          height: 45.0.h,
          width: 45.0.w,
          padding: EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF364670),
          ),
          child: Container(
            padding: EdgeInsets.all(9.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF1D2335),
            ),
            child: Image.asset(
              icon,
              color: AppColors.lightPurpleColor,
            ),
          ),
        ),
        title: Text(
          title.tr,
          style: interTextStyle.copyWith(
            fontSize: 16.0.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        spaceLeadingTitle: 12.0,
        spaceTitleSubTitle: 0,
      ),
    );
  }
}
