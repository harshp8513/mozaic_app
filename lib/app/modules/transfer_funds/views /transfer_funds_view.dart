import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/controller/transfer_funds_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/widgets/common_widgets.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_payment_method.dart';
import 'package:mozaic/app/widgets/shimmer/single_payment_method_shimmer.dart';

class TransferFundsView extends StatefulWidget {
  TransferFundsView({Key? key}) : super(key: key);

  @override
  State<TransferFundsView> createState() => _TransferFundsViewState();
}

class _TransferFundsViewState extends State<TransferFundsView> {
  final transferFundsCon = Get.put(TransferFundsController());
  final authService = Get.find<AuthenticationService>();
  final dashboardController = Get.put(DashboardController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TransferFundsView');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
                    padding: EdgeInsets.only(bottom: 16.h),
                    leadingWidget: GestureDetector(
                      onTap: () => Get.back(),
                      child: SizedBox(
                        height: 30.w,
                        width: 30.w,
                        child: Image.asset(
                          AppImages.back,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    middleWidget: Text(
                      'transferFunds'.tr,
                      style: interTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                    ),
                    trailingWidget: SizedBox(
                      height: 30.w,
                      width: 30.w,
                    ),
                  ),
                ),
                Text(
                  'amount'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.secondaryTextColor,
                  ),
                ),
                Text(
                  '${authService.user.value.balance == null || authService.user.value.balance!.available.toString() == "0.0 USD" ? 0 : NumberFormat('#,##0.00').format(authService.user.value.balance!.available!)} USD',
                  maxLines: 1,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 32.0.sp,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Obx(
                  () => !transferFundsCon.isFundsAvailable.value
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'fundsNotAvailable'.tr,
                            style: interTextStyle.copyWith(
                              color: AppColors.redColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 12.0,
                            ),
                          ),
                        )
                      : const SizedBox(),
                ),
                SizedBox(height: 20.h),
                Text(
                  'transferMethod'.tr,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: kWidth,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.disableButtonColor,
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'standard'.tr,
                        style: interTextStyle.copyWith(
                          color: Colors.white,
                          fontSize: 18.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '3to5BusinessDay'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 14.sp,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Obx(
                  () => Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'paymentMethod'.tr,
                            style: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 50.0),
                          transferFundsCon.isLoading.value
                              ? const SizedBox(height: 48.0)
                              : addAccountTextButton(
                                  onPressed: () {
                                    disposeKeyboard();
                                    if (transferFundsCon.payoutList.isNotEmpty) {
                                      _replacePaymentMethod();
                                    } else {
                                      Get.toNamed('/add-payment-method-view')!.then((value) {
                                        transferFundsCon.getWalletPaymentMethods();
                                      });
                                    }
                                  },
                                ),
                        ],
                      ),
                      transferFundsCon.isLoading.value
                          ? SinglePaymentMethodViewShimmer()
                          : transferFundsCon.payoutList.isEmpty
                              ? Text(
                                  'noPaymentMethodAdded'.tr,
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.0.sp,
                                    color: Colors.white,
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: transferFundsCon.payoutList.length,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final paymentMethod = transferFundsCon.payoutList[index];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: paymentMethod.payoutMethodType == 'Card'
                                          ? paymentPayoutMethodUI(
                                              title: paymentMethod.brand ?? '',
                                              brand: paymentMethod.brand ?? '',
                                              lastFour: paymentMethod.lastFour ?? '',
                                              paymentMethodType: paymentMethod.payoutMethodType ?? '',
                                              expDate: '${paymentMethod.exp!.month}/${paymentMethod.exp!.year}',
                                              shouldCallWallet: true,
                                            )
                                          : paymentPayoutMethodUI(
                                              title: paymentMethod.accountBankName ?? '',
                                              brand: paymentMethod.brand ?? '',
                                              lastFour: paymentMethod.lastFour ?? '',
                                              paymentMethodType: paymentMethod.payoutMethodType ?? '',
                                              expDate: '',
                                              isVerified: 'created',
                                              shouldCallWallet: true,
                                              isFrom: 'transfer',
                                            ),
                                    );
                                  },
                                ),
                    ],
                  ),
                ),
                Spacer(),
                Obx(
                  () => transferFundsCon.isLoading.value
                      ? const SizedBox()
                      : Padding(
                          padding: EdgeInsets.only(bottom: Platform.isAndroid ? 10.0 : 0),
                          child: CustomButton(
                            height: 48.h,
                            backgroundColor: authService.user.value.balance == null || authService.user.value.balance!.available! <= 0.0
                                ? AppColors.disableButtonColor
                                : transferFundsCon.payoutList[0].verificationStatus == 'created'
                                    ? AppColors.disableButtonColor
                                    : AppColors.buttonColor,
                            buttonLabel: '',
                            borderSide: const BorderSide(width: 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  AppImages.arrow_right_left,
                                  width: 20.h,
                                  height: 20.h,
                                  color: authService.user.value.balance == null || authService.user.value.balance!.available! <= 0.0
                                      ? AppColors.disableFontColor
                                      : transferFundsCon.payoutList[0].verificationStatus == 'created'
                                          ? AppColors.disableFontColor
                                          : AppColors.whiteColor,
                                ),
                                SizedBox(width: 10.0.w),
                                RichText(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    text: 'transfer'.tr,
                                    style: interTextStyle.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.sp,
                                      color: authService.user.value.balance == null || authService.user.value.balance!.available! <= 0.0
                                          ? AppColors.disableFontColor
                                          : transferFundsCon.payoutList[0].verificationStatus == 'created'
                                              ? AppColors.disableFontColor
                                              : AppColors.whiteColor,
                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            ' ${authService.user.value.balance == null || authService.user.value.balance!.available! <= 0.0 ? 0 : transferFundsCon.payoutList[0].verificationStatus == 'created' ? 0 : NumberFormat('#,##0.00').format(authService.user.value.balance!.available!)} USD',
                                        style: interTextStyle.copyWith(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                          color: authService.user.value.balance == null || authService.user.value.balance!.available! <= 0.0
                                              ? AppColors.disableFontColor
                                              : transferFundsCon.payoutList[0].verificationStatus == 'created'
                                                  ? AppColors.disableFontColor
                                                  : AppColors.whiteColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            onPressed: transferFundsCon.payoutList.isEmpty
                                ? null
                                : () {
                                    if (transferFundsCon.payoutList[0].payoutMethodType == 'BankAccount') {
                                      if (authService.user.value.balance != null && authService.user.value.balance!.available! > 0.0) {
                                        transferFundsCon.isFundsAvailable.value = true;
                                        setState(() {});
                                        transferFundsCon.transferFunds();
                                      } else {
                                        if (authService.user.value.balance!.available! >= 0.0 || authService.user.value.balance == null) {
                                          transferFundsCon.isFundsAvailable.value = false;
                                        }
                                      }
                                    } else {
                                      if (authService.user.value.balance != null && authService.user.value.balance!.available! > 0.0) {
                                        transferFundsCon.isFundsAvailable.value = true;
                                        setState(() {});
                                        transferFundsCon.transferFunds();
                                      } else {
                                        if (authService.user.value.balance!.available! >= 0.0 || authService.user.value.balance == null) {
                                          transferFundsCon.isFundsAvailable.value = false;
                                        }
                                      }
                                    }
                                  },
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

  _replacePaymentMethod() {
    return Get.dialog(
      barrierDismissible: false,
      SimpleDialog(
        backgroundColor: Color(0xFF1d2336),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        children: [
          SizedBox(height: 20.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'replacePaymentMethod'.tr,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    style: interTextStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 20.0.sp,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'replacePaymentMethodInfo'.tr,
              style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 18.0.h),
          Divider(
            color: Color(0xFF364670),
            thickness: 1.5,
          ),
          SizedBox(height: 10.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(50.0),
                          border: Border.all(
                            color: AppColors.whiteColor,
                            width: 1.0,
                          )),
                      child: Center(
                        child: Text(
                          'cancel'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.0.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      Get.toNamed('/add-payment-method-view')!.then((value) {
                        transferFundsCon.getWalletPaymentMethods();
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Center(
                        child: Text(
                          'add'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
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
}
