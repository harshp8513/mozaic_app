import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_verification_payment_flow_controller.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/controller/transfer_funds_controller.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

class PaymentVerificationSuccessView extends StatefulWidget {
  const PaymentVerificationSuccessView({super.key});

  @override
  State<PaymentVerificationSuccessView> createState() => _PaymentVerificationSuccessViewState();
}

class _PaymentVerificationSuccessViewState extends State<PaymentVerificationSuccessView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentVerificationSuccessView');
  }

  PaymentVerificationPaymentFlowController controller = Get.find<PaymentVerificationPaymentFlowController>();
  final sendMoneyController = Get.put(SendMoneyController());
  final transferFundsCon = Get.put(TransferFundsController());
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: kHeight * 0.07),
                Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(15.0),
                      decoration: BoxDecoration(
                        color: Color(0xFF22C55E).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.checkmark_circle_fill,
                        color: Color(0xFF22C55E),
                        size: 80.0,
                      ),
                    ),
                    SizedBox(height: 24.0.h),
                    Text(
                      'verificationSuccessful'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.appWhiteColor,
                        fontSize: 24.0.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 5.0.h),
                    Text(
                      'bankAccountValid'.tr,
                      textAlign: TextAlign.center,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontSize: 15.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 24.0.h),
                    Container(
                      padding: EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Color(0xFF1D2335),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Column(
                        children: [
                          option(
                            title: 'nameAtBank'.tr,
                            subTitle: controller.title.value,
                          ),
                          SizedBox(height: 13.0.h),
                          option(
                            title: 'accountNumber'.tr,
                            subTitle: controller.lastDigits.value,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                    Get.back();
                    if (controller.isFrom.value == 'pay') {
                      sendMoneyController.getWalletPaymentMethods();
                    } else if (controller.isFrom.value == 'account') {
                      setPaymentMethodsController.getWalletPaymentMethods();
                    } else {
                      transferFundsCon.getWalletPaymentMethods();
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      border: Border.all(color: AppColors.whiteColor),
                    ),
                    child: Center(
                      child: Text(
                        'done'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  option({
    required String title,
    required String subTitle,
  }) {
    return listTile(
      title: Text(
        title,
        style: interTextStyle.copyWith(
          color: AppColors.secondaryTextColor,
          fontSize: 14.0.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      subTitle: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            subTitle,
            style: interTextStyle.copyWith(
              color: AppColors.whiteColor,
              fontSize: 18.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          Icon(
            CupertinoIcons.checkmark_alt,
            color: Color(0xFF22C55E),
            size: 16.0,
          ),
        ],
      ),
      spaceLeadingTitle: 0,
      spaceTitleSubTitle: 0,
    );
  }
}
