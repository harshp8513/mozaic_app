import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/transaction_detail_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/flavors/build_config.dart';

import '../../../widgets/custom_list_tile.dart';

class TransactionDetailsView extends StatefulWidget {
  TransactionDetailsView({Key? key}) : super(key: key);

  @override
  State<TransactionDetailsView> createState() => _TransactionDetailsViewState();
}

class _TransactionDetailsViewState extends State<TransactionDetailsView> {
  final controller = Get.put(TransactionDetailController());
  bool isForPendingList = false;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TransactionDetailsView');
    List args = Get.arguments ?? [];
    isForPendingList = args.length > 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => controller.isLoading.value
              ? Center(child: CircularProgressIndicator())
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return controller.transactionDetail.value.paymentDisplayStatus != null
        ? controller.transactionDetail.value.paymentDisplayStatus!
                        .toLowerCase() ==
                    'posted' ||
                controller.transactionDetail.value.paymentDisplayStatus!
                        .toLowerCase() ==
                    'sent' ||
                controller.transactionDetail.value.paymentDisplayStatus!
                        .toLowerCase() ==
                    'completed' ||
                controller.transactionDetail.value.paymentDisplayStatus!
                        .toLowerCase() ==
                    'received'
            ? _successOrTransfer()
            : controller.transactionDetail.value.paymentDisplayStatus!
                            .toLowerCase() ==
                        'pending' ||
                    controller.transactionDetail.value.paymentDisplayStatus!
                            .toLowerCase() ==
                        'processing'
                ? _successOrTransfer()
                : controller.transactionDetail.value.paymentDisplayStatus!
                                .toLowerCase() ==
                            'declined' ||
                        controller.transactionDetail.value.paymentDisplayStatus!
                                .toLowerCase() ==
                            'suspended'
                    ? _suspended()
                    : _suspended()
        : SizedBox.shrink();
  }

  Widget _suspended() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.back();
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
                      amount: controller
                          .transactionDetail.value.amount!.formattedQuantity!
                          .toString(),
                      status: controller
                          .transactionDetail.value.paymentDisplayStatus!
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
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                  controller.transactionDetail.value.shortID ?? '',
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
                  value: paymentStatus(
                      status: controller
                          .transactionDetail.value.paymentDisplayStatus!),
                ),
                SizedBox(height: 12.0),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'date'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 16.0.sp,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('yyyy-MM-dd').format(DateTime.parse(
                              controller.transactionDetail.value.createdAt ??
                                  '')),
                          style: interTextStyle.copyWith(
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                          ),
                        ),
                        Text(
                          controller.transactionDetail.value.transactionTime!,
                          style: interTextStyle.copyWith(
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'fundingType'.tr,
                    value:
                        controller.transactionDetail.value.fundingType ?? ''),
              ],
            ),
          ),
          controller.transactionDetail.value.from!.name!.isNotEmpty &&
                  controller.transactionDetail.value.to!.name!.isNotEmpty
              ? Container(
                  width: kWidth,
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  margin: EdgeInsets.only(left: 24.0, right: 24.0, top: 8.0),
                  decoration: BoxDecoration(
                    color: Color(0xFF2A334C),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'from'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8.0.h),
                      listTile(
                        leading: Container(
                          height: 50.0,
                          width: 50.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: NetworkImage(
                                  '${BuildConfig.instance.config.baseUrl}/api/contacts/${controller.transactionDetail.value.from!.personaId ?? ''}/image'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(
                          controller.transactionDetail.value.from!.name ?? '',
                          style: interTextStyle.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subTitle: Text(
                          controller.transactionDetail.value.from!.email ?? '',
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        spaceLeadingTitle: 12.0,
                        spaceTitleSubTitle: 0,
                      ),
                      SizedBox(height: 12.0),
                      Divider(color: Color(0xFF364670), thickness: 1.5),
                      SizedBox(height: 12.0),
                      Text(
                        'to'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8.0.h),
                      listTile(
                        leading: Container(
                          height: 50.0,
                          width: 50.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: NetworkImage(
                                  '${BuildConfig.instance.config.baseUrl}/api/contacts/${controller.transactionDetail.value.to!.personaId ?? ''}/image'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(
                          controller.transactionDetail.value.to!.name ?? '',
                          style: interTextStyle.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subTitle: Text(
                          controller.transactionDetail.value.to!.email ?? '',
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        spaceLeadingTitle: 12.0,
                        spaceTitleSubTitle: 0,
                      ),
                      if (controller.transactionDetail.value.memo != null &&
                          controller.transactionDetail.value.memo!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 12.0),
                            // Divider(color: Color(0xFF364670), thickness: 1.5),
                            // SizedBox(height: 12.0),
                            Container(
                              // Adjust width as you like. If you want it to fill the parent, use width: double.infinity.
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                color: Color(
                                    0x206154FD), // Pick any color you prefer
                                borderRadius: BorderRadius.circular(8.0),
                                // border: Border.all(color: Colors.black,width: 1)
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize
                                    .min, // or MainAxisSize.max if you want full width
                                crossAxisAlignment: controller.transactionDetail
                                            .value.memo!.length >
                                        75
                                    ? CrossAxisAlignment.start
                                    : CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: controller.transactionDetail.value
                                                    .memo!.length >
                                                75
                                            ? 6
                                            : 0),
                                    child: ImageIcon(
                                      AssetImage(AppImages.icMemo),
                                      size: 16.0,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8.0),
                                  Expanded(
                                    child: Text(
                                      controller.transactionDetail.value.memo ??
                                          '',
                                      style: interTextStyle.copyWith(
                                        color: Colors.white,
                                        fontSize: 14.0.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                )
              : const SizedBox(),
          SizedBox(height: 8.0.w),
          Container(
            width: kWidth,
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            margin: EdgeInsets.symmetric(horizontal: 24.0),
            decoration: BoxDecoration(
              color: Color(0xFF2A334C),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'amount'.tr,
                  style: interTextStyle.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                controller.transactionDetail.value.originalAmount != null
                    ? Padding(
                        padding: const EdgeInsets.only(top: 13.0),
                        child: fieldEntry(
                            key: 'originalAmount'.tr,
                            value: controller.transactionDetail.value
                                    .originalAmount!.formattedQuantity ??
                                ''),
                      )
                    : const SizedBox(),
                controller.transactionDetail.value.fees != null
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: fieldEntry(
                            key: 'fees'.tr,
                            value: controller.transactionDetail.value.fees![0]
                                    .amount!.formattedQuantity ??
                                ''),
                      )
                    : const SizedBox(),
                SizedBox(height: 12.0.w),
                fieldEntry(
                    key: 'netAmount'.tr,
                    value: controller.transactionDetail.value.amount!
                            .formattedQuantity ??
                        ''),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _successOrTransfer() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.back();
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
                      amount: controller
                          .transactionDetail.value.amount!.formattedQuantity!,
                      status: controller
                          .transactionDetail.value.paymentDisplayStatus!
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
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                  controller.transactionDetail.value.shortID ?? '',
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
                  value:
                      controller.transactionDetail.value.paymentDisplayStatus!,
                ),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'date'.tr,
                    value: DateFormat('yyyy-MM-dd').format(DateTime.parse(
                        controller.transactionDetail.value.createdAt!))),
                SizedBox(height: 12.0),
                fieldEntry(
                  key: 'time'.tr,
                  value: controller.transactionDetail.value.transactionTime!,
                  // '${DateFormat('hh:mm:ss').format(DateTime.parse(controller.transactionDetail.value.createdAt!))} UTC'
                ),
                SizedBox(height: 12.0),
                Divider(color: Color(0xFF364670), thickness: 1.5),
                SizedBox(height: 12.0),
                fieldEntry(key: 'transactionType'.tr, value: 'Funds Transfer'),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'transferred'.tr,
                    value: controller
                        .transactionDetail.value.amount!.formattedQuantity!),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'paymentMethod'.tr,
                    value: controller.transactionDetail.value
                                .paymentProcessingDetail ==
                            null
                        ? 'N/A'
                        : controller.transactionDetail.value
                                .paymentProcessingDetail!.paymentMethod ??
                            'N/A'),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'last4Digits'.tr,
                    value: controller.transactionDetail.value
                                .paymentProcessingDetail ==
                            null
                        ? 'N/A'
                        : controller.transactionDetail.value
                                .paymentProcessingDetail!.lastCardDigit ??
                            'N/A'),
                if (controller.transactionDetail.value.memo != null &&
                    controller.transactionDetail.value.memo!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.0),
                      // Divider(color: Color(0xFF364670), thickness: 1.5),
                      // SizedBox(height: 12.0),
                      Container(
                        // Adjust width as you like. If you want it to fill the parent, use width: double.infinity.
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: Color(0x206154FD), // Pick any color you prefer
                          borderRadius: BorderRadius.circular(8.0),
                          // border: Border.all(color: Colors.black,width: 1)
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize
                              .min, // or MainAxisSize.max if you want full width
                          crossAxisAlignment:
                              controller.transactionDetail.value.memo!.length >
                                      75
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                  top: controller.transactionDetail.value.memo!
                                              .length >
                                          75
                                      ? 6
                                      : 0),
                              child: ImageIcon(
                                AssetImage(AppImages.icMemo),
                                size: 16.0,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                controller.transactionDetail.value.memo!,
                                maxLines: 5,
                                style: interTextStyle.copyWith(
                                  color: Colors.white,
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                SizedBox(height: 12.0),
                Divider(color: Color(0xFF364670), thickness: 1.5),
                SizedBox(height: 12.0),
                fieldEntry(
                    key: 'total'.tr,
                    value: controller.transactionDetail.value.amount!
                            .formattedQuantity ??
                        ''),
              ],
            ),
          ),
          SizedBox(height: 20.0.w),
          controller.transactionDetail.value.paymentDisplayStatus!
                          .toLowerCase() ==
                      'posted' ||
                  controller.transactionDetail.value.paymentDisplayStatus!
                          .toLowerCase() ==
                      'sent' ||
                  controller.transactionDetail.value.paymentDisplayStatus!
                          .toLowerCase() ==
                      'completed' ||
                  controller.transactionDetail.value.paymentDisplayStatus!
                          .toLowerCase() ==
                      'received'
              ? Padding(
                  padding: const EdgeInsets.only(
                      left: 20.0, right: 20.0, bottom: 20.0),
                  child: CustomButton(
                    borderSide: BorderSide.none,
                    buttonLabel: '',
                    onPressed: () {
                      Get.back();
                    },
                    child: Text(
                      'close'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : const SizedBox(),
        ],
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
