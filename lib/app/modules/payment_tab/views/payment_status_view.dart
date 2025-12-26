import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class PaymentStatusView extends StatefulWidget {
  const PaymentStatusView({super.key});

  @override
  State<PaymentStatusView> createState() => _PaymentStatusViewState();
}

class _PaymentStatusViewState extends State<PaymentStatusView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentStatusView');
  }

  final sendMoneyController = Get.find<SendMoneyController>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Image.asset(
              AppImages.appBackground,
              fit: BoxFit.cover,
              width: kWidth,
              height: kHeight,
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(),
                Column(
                  children: [
                    _statusIcon(
                        status:
                            sendMoneyController.transferPayment.value.status ??
                                'Suspended'),
                    SizedBox(height: 32.0.h),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Text(
                        'paymentSubmitted'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 24.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.0.h),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        sendMoneyController
                                .selectedContactDisplayName.value.isEmpty
                            ? sendMoneyController.selectedContactEmail.value +
                                ' ' +
                                'willBeNotified'.tr
                            : sendMoneyController
                                    .selectedContactDisplayName.value +
                                ' ' +
                                'willBeNotified'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0.h),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 20.0),
                      padding: EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                        color: Color(0xFF2A334C),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                                  imageUrl: sendMoneyController
                                      .selectedContactImage.value,
                                  boxFit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 12.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    sendMoneyController
                                            .selectedContactDisplayName
                                            .value
                                            .isNotEmpty
                                        ? Text(
                                            sendMoneyController
                                                .selectedContactDisplayName
                                                .value,
                                            overflow: TextOverflow.ellipsis,
                                            style: interTextStyle.copyWith(
                                              color: AppColors.whiteColor,
                                              fontSize: 16.0.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        : const SizedBox(),
                                    Text(
                                      sendMoneyController
                                          .selectedContactEmail.value,
                                      overflow: TextOverflow.ellipsis,
                                      style: sendMoneyController
                                              .selectedContactDisplayName
                                              .value
                                              .isNotEmpty
                                          ? interTextStyle.copyWith(
                                              color:
                                                  AppColors.secondaryTextColor,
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
                          SizedBox(height: 13.0.h),
                          Divider(color: Color(0xFF364670)),
                          SizedBox(height: 13.0.h),
                          _info(
                            property: 'totalTransfer'.tr,
                            value: sendMoneyController.transferPayment.value.originalAmount!.formattedQuantity.toString(),
                          ),
                          if(sendMoneyController.memoController.text.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 12.0),
                                Divider(color: Color(0xFF364670), thickness: 1.5),
                                SizedBox(height: 12.0),
                                Container(
                                  // Adjust width as you like. If you want it to fill the parent, use width: double.infinity.
                                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: Color(0x206154FD), // Pick any color you prefer
                                    borderRadius: BorderRadius.circular(8.0),
                                    // border: Border.all(color: Colors.black,width: 1)
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min, // or MainAxisSize.max if you want full width
                                    crossAxisAlignment: sendMoneyController.memoController.text.length > 75 ?CrossAxisAlignment.start:CrossAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding:  EdgeInsets.only(top: sendMoneyController.memoController.text.length > 75 ?6:0),
                                        child: ImageIcon(AssetImage(AppImages.icMemo),size: 16.0,color: Colors.white,),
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
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CustomButton(
                    buttonLabel: '',
                    borderSide: BorderSide.none,
                    backgroundColor: AppColors.buttonColor,
                    child: Center(
                      child: Text(
                        'backToHome'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textWhiteColor,
                        ),
                      ),
                    ),
                    onPressed: () {
                      Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusIcon({
    required String status,
  }) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(
            color: Color(0xFF22C55E).withOpacity(0.2),
            shape: BoxShape.circle),
        child: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Icon(
            CupertinoIcons.checkmark_circle_fill,
            color: Color(0xFF22C55E),
            size: 120.0,
          ),
        ),
      ),
    );
  }

  Widget _info({
    required String property,
    required String value,
    Color? propertyColor,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          property,
          style: interTextStyle.copyWith(
            fontSize: 15.0.sp,
            fontWeight: FontWeight.w500,
            color: propertyColor ?? AppColors.secondaryTextColor,
          ),
        ),
        Text(
          value,
          style: interTextStyle.copyWith(
            fontSize: 15.0.sp,
            fontWeight: FontWeight.w500,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}
