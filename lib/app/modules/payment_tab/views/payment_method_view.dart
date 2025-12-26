import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_payment_method.dart';
import 'package:mozaic/app/widgets/shimmer/contact_view_shimmer.dart';

class PaymentMethodView extends StatefulWidget {
  const PaymentMethodView({super.key});

  @override
  State<PaymentMethodView> createState() => _PaymentMethodViewState();
}

class _PaymentMethodViewState extends State<PaymentMethodView> {
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());


  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentMethodView');
    setPaymentMethodsController.getWalletPaymentMethods();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          setPaymentMethodsController.getWalletPaymentMethods();
        },
        child: Column(
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  bottom: 16.h,
                  top: Platform.isAndroid ? 10.0 : 10.0),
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
                'paymentMethodAccount'.tr,
                style: interTextStyle.copyWith(
                    fontSize: 20.sp, fontWeight: FontWeight.w600),
              ),
              trailingWidget: const SizedBox(
                height: 30.0,
                width: 30.0,
              ),
              bottomSafeArea: false,
            ),
            SizedBox(height: 10.0.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'paymentMethodMessage'.tr,
                style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 15.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 16.0.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: infoForUserBox(),
            ),
            SizedBox(height: 16.0.h),
            Obx(
              () => Expanded(
                child: setPaymentMethodsController.isLoading.value
                    ? Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: ContactViewShimmer(),
                            ),
                          ),
                        ],
                      )
                    : setPaymentMethodsController.paymentMethodList.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.disableButtonColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset(
                                  AppImages.cardRemovePng,
                                  height: 60.h,
                                  width: 60.w,
                                ),
                              ),
                              SizedBox(height: 24.0.h),
                              Text(
                                'noPaymentMethodAdded'.tr,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.0.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'addPaymentMethodFirst'.tr,
                                style: interTextStyle.copyWith(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.secondaryTextColor,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            itemCount: setPaymentMethodsController
                                .paymentMethodList.length,
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            itemBuilder: (context, index) {
                              final paymentMethod = setPaymentMethodsController
                                  .paymentMethodList[index];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 8.0),
                                child: paymentMethod.paymentMethodType == 'Card'
                                    ? paymentPayoutMethodUI(
                                        title: paymentMethod.brand ?? '',
                                        brand: paymentMethod.brand ?? '',
                                        lastFour: paymentMethod.lastFour ?? '',
                                        paymentMethodType:
                                            paymentMethod.paymentMethodType ??
                                                '',
                                        expDate:
                                            '${paymentMethod.exp!.month}/${paymentMethod.exp!.year}',
                                        shouldCallWallet: false,
                                      )
                                    : paymentPayoutMethodUI(
                                        title: paymentMethod.name != null &&
                                                paymentMethod.name != ''
                                            ? paymentMethod.name ?? ''
                                            : paymentMethod.accountBankName ??
                                                '',
                                        // paymentMethod.name ?? '',
                                        // paymentMethod.accountBankName ?? '',
                                        brand: paymentMethod.brand ?? '',
                                        lastFour: paymentMethod.lastFour ?? '',
                                        paymentMethodType:
                                            paymentMethod.paymentMethodType ??
                                                '',
                                        expDate: '',
                                        isVerified:
                                            paymentMethod.verificationStatus ??
                                                '',
                                        shouldCallWallet: false,
                                        isFrom: 'account',
                                        id: paymentMethod.id!,
                                      ),
                              );
                            },
                          ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Obx(
                () => Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                      border:
                          Border(top: BorderSide(color: Color(0xFF364670)))),
                  child: CustomButton(
                    height: 52.h,
                    backgroundColor: Colors.transparent,
                    onPressed: setPaymentMethodsController.isLoading.value
                        ? () {}
                        : setPaymentMethodsController
                                .paymentMethodList.isNotEmpty
                            ? () {
                                _replacePaymentMethod();
                              }
                            : () {
                                Get.toNamed('/add-payment-method-view')!
                                    .then((value) {
                                  setPaymentMethodsController
                                      .getWalletPaymentMethods();
                                });
                              },
                    buttonLabel: '',
                    borderSide: const BorderSide(width: 1, color: Colors.white),
                    child: Text(
                      '+ ' + 'addPaymentMethods'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 16.sp,
                        color: setPaymentMethodsController.isLoading.value
                            ? AppColors.disableFontColor
                            : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _replacePaymentMethod() {
    return Get.dialog(
      barrierDismissible: false,
      SimpleDialog(
        backgroundColor: Color(0xFF1d2336),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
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
                        setPaymentMethodsController.getWalletPaymentMethods();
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

  Widget infoForUserBox() {
    return Container(
      padding: EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF82F4FB)),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: listTile(
        leading: Container(
          padding: EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: Color(0xFF82F4FB).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            AppImages.subtract,
            height: 20.0.h,
            width: 20.0.w,
          ),
        ),
        title: Text(
          'paymentMethodInfo'.tr,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        spaceTitleSubTitle: 0,
        spaceLeadingTitle: 12.0,
      ),
    );
  }
}
