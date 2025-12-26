import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/transfer_funds/controller/transfer_funds_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class TransferFundsStatusView extends StatefulWidget {
  TransferFundsStatusView({Key? key}) : super(key: key);

  @override
  State<TransferFundsStatusView> createState() =>
      _TransferFundsStatusViewState();
}

class _TransferFundsStatusViewState extends State<TransferFundsStatusView> {
  final transferFundsCon = Get.find<TransferFundsController>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TransferFundsStatusView');
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 20.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
                        },
                        child: Icon(
                          Icons.close_rounded,
                          size: 30.0.sp,
                          color: Colors.white,
                        ),
                      ),
                      Column(
                        children: [
                          successStatusBlock(
                            amount: transferFundsCon
                                .withdrawAmount.value.amount!.formattedQuantity,
                            status: transferFundsCon.withdrawAmount.value.status
                                .toLowerCase(),
                          ),
                        ],
                      ),
                      SizedBox(width: 24.0.w, height: 24.0.h),
                    ],
                  ),
                ),
                Container(
                  width: kWidth,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  margin: EdgeInsets.symmetric(horizontal: 24.0),
                  decoration: BoxDecoration(
                    color: Color(0xFF2A334C),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'transactionID'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4.0),
                      Text(
                        transferFundsCon.withdrawAmount.value.shortId,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12.0),
                      Divider(color: Color(0xFF364670), thickness: 1.5),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'status'.tr,
                          value: transferFundsCon.withdrawAmount.value.status),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'date'.tr,
                          value: DateFormat('yyyy-MM-dd').format(DateTime.parse(
                              transferFundsCon
                                  .withdrawAmount.value.createdAt))),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'time'.tr,
                          value: transferFundsCon
                              .withdrawAmount.value.transactionTime),
                      // fieldEntry(key: 'time'.tr, value: '${DateFormat('hh:mm:ss').format(DateTime.parse(transferFundsCon.withdrawAmount.value.createdAt))} UTC'),
                      SizedBox(height: 12.0),
                      Divider(color: Color(0xFF364670), thickness: 1.5),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'transactionType'.tr, value: 'Funds Transfer'),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'transferred'.tr,
                          value:
                              '${transferFundsCon.withdrawAmount.value.amount!.formattedQuantity}'),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'paymentMethod'.tr,
                          value: transferFundsCon.withdrawAmount.value
                              .paymentProcessingDetails!.paymentMethod),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'last4Digits'.tr,
                          value: transferFundsCon.withdrawAmount.value
                                      .paymentProcessingDetails ==
                                  null
                              ? '-'
                              : transferFundsCon.withdrawAmount.value
                                  .paymentProcessingDetails!.last4CardDigits),
                      SizedBox(height: 12.0),
                      Divider(color: Color(0xFF364670), thickness: 1.5),
                      SizedBox(height: 12.0),
                      fieldEntry(
                          key: 'total'.tr,
                          value:
                              '${transferFundsCon.withdrawAmount.value.amount!.formattedQuantity}'),
                    ],
                  ),
                ),
                SizedBox(height: 20.0.w),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 20.0, right: 20.0, bottom: 20.0),
                  child: CustomButton(
                    borderSide: BorderSide.none,
                    buttonLabel: '',
                    onPressed: () {
                      Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
                    },
                    child: Text(
                      'close'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget fieldEntry({
    required String key,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: interTextStyle.copyWith(
            color: AppColors.secondaryTextColor,
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
          ),
        ),
        SizedBox(width: 10.0.w),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: interTextStyle.copyWith(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.w500,
                fontSize: 16.0.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
