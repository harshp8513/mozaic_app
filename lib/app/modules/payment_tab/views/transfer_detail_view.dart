import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/flavors/build_config.dart';

class TransferDetailView extends StatefulWidget {
  const TransferDetailView({super.key});

  @override
  State<TransferDetailView> createState() => _TransferDetailViewState();
}

class _TransferDetailViewState extends State<TransferDetailView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TransferDetailView');
  }

  final sendMoneyController = Get.put(SendMoneyController());
  final authService = Get.find<AuthenticationService>();

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sendMoneyFlowHeadings(text: 'reviewTransfer'.tr),
              SizedBox(height: 20.0.h),
              Container(
                width: kWidth,
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                decoration: BoxDecoration(
                  color: Color(0xFF2A334C),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldEntry(
                        key: 'paymentMethod'.tr,
                        value: sendMoneyController
                                .paymentList[0].paymentMethodType ??
                            'Wallet'),
                  ],
                ),
              ),
              SizedBox(height: 8.0.w),
              Container(
                width: kWidth,
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                    Row(
                      children: [
                        Container(
                          height: 50.0,
                          width: 50.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: networkImage(
                            imageUrl:
                                '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${authService.user.value.accountId}?avatar-type=profile#',
                            boxFit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                authService.user.value.entityType ==
                                        'organization'
                                    ? '${authService.user.value.representativeFirstname ?? ''} ${authService.user.value.representativeLastName ?? ''}'
                                    : authService.user.value.firstName != null
                                        ? '${authService.user.value.firstName ?? ''} ${authService.user.value.lastName ?? ''}'
                                        : 'N/A'
                                            '',
                                overflow: TextOverflow.ellipsis,
                                style: interTextStyle.copyWith(
                                  color: AppColors.whiteColor,
                                  fontSize: 16.0.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              authService.user.value.email != null
                                  ? Text(
                                      authService.user.value.email ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      style: interTextStyle.copyWith(
                                        color: AppColors.secondaryTextColor,
                                        fontSize: 14.0.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      ],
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
                    Row(
                      children: [
                        Container(
                          height: 50.0,
                          width: 50.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: networkImage(
                            imageUrl:
                                sendMoneyController.selectedContactImage.value,
                            boxFit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              sendMoneyController.selectedContactDisplayName
                                      .value.isNotEmpty
                                  ? Text(
                                      sendMoneyController
                                          .selectedContactDisplayName.value,
                                      overflow: TextOverflow.ellipsis,
                                      style: interTextStyle.copyWith(
                                        color: AppColors.whiteColor,
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : const SizedBox(),
                              Text(
                                sendMoneyController.selectedContactEmail.value,
                                overflow: TextOverflow.ellipsis,
                                style: sendMoneyController
                                        .selectedContactDisplayName
                                        .value
                                        .isNotEmpty
                                    ? interTextStyle.copyWith(
                                        color: AppColors.secondaryTextColor,
                                        fontSize: 14.0.sp,
                                        fontWeight: FontWeight.w500,
                                      )
                                    : interTextStyle.copyWith(
                                        color: AppColors.whiteColor,
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
// If memo is not empty, show divider + memo text
                    if (sendMoneyController.memoController.text.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 12.0),
                          Divider(color: Color(0xFF364670), thickness: 1.5),
                          SizedBox(height: 12.0),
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
                              crossAxisAlignment: sendMoneyController
                                          .memoController.text.length >
                                      75
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                      top: sendMoneyController
                                                  .memoController.text.length >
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
                                    sendMoneyController.memoController.text,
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
              ),
              SizedBox(height: 8.0.w),
              Container(
                width: kWidth,
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
                    SizedBox(height: 13.0.w),
                    fieldEntry(
                        key: 'originalAmount'.tr,
                        value:
                            '${formatTotal(double.parse(sendMoneyController.sendMoneyController.value.text.replaceAll(',', '')))} USD'),
                    SizedBox(height: 12.0.w),
                    fieldEntry(
                        key: 'fees'.tr,
                        value:
                            sendMoneyController.includedFeeDisplayAmount.value),
                    SizedBox(height: 12.0.w),
                    fieldEntry(
                        key: 'netAmount'.tr,
                        value:
                            '${formatTotal((double.parse(sendMoneyController.recipientAmount.value) - double.parse(sendMoneyController.includedFeeAmount.value)))} USD'),
                  ],
                ),
              ),
            ],
          ),
        ));
  }

  Widget fieldEntry({
    required String key,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            key + ' ',
            style: interTextStyle.copyWith(
              color: AppColors.secondaryTextColor,
              fontWeight: FontWeight.w500,
              fontSize: 16.0.sp,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w500,
              fontSize: 16.0.sp,
            ),
          ),
        ),
      ],
    );
  }
}
