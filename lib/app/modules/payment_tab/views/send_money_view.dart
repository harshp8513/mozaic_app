import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/gradient_progress_bar/src/linear/animated_progress_bar.dart';

import '../../../data/over_and_loading.dart';

class SendMoneyView extends StatefulWidget {
  const SendMoneyView({super.key});

  @override
  State<SendMoneyView> createState() => _SendMoneyViewState();
}

class _SendMoneyViewState extends State<SendMoneyView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SendMoneyView');
  }

  final c = Get.put(SendMoneyController());

  bool isKeyboardOpen(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: GestureDetector(
        onTap: () => disposeKeyboard(),
        child: Scaffold(
          // resizeToAvoidBottomInset: false,
          body: Obx(
            () => Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomAppBar(
                      isLeadingWidget: true,
                      isMiddleWidget: false,
                      isTrailingWidget: false,
                      bottomSafeArea: false,
                      padding: EdgeInsets.only(
                        top: 10.0.h,
                        left: 20.w,
                        right: 20.w,
                        bottom: 20.0.h,
                      ),
                      leadingWidget: GestureDetector(
                        onTap: () {
                          if (c.currentPageIndex != 0) {
                            if (c.currentPageIndex == 1) {
                              c.sendMoneyController.value.text = '';
                              c.recipientAmount.value = '';
                              c.includedFeeDisplayAmount.value = '';
                              c.includedFeeAmount.value = '0.0';
                              c.memoController.text = '';
                              c.memoLength.value = 0;
                            }
                            c.decreasePageProgressValue();
                            c.pageController.value.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            Get.back();
                          }
                        },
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
                        '',
                        style: interTextStyle.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailingWidget: SizedBox(
                        height: 30.w,
                        width: 30.w,
                      ),
                    ),
                    AnimatedProgressBar(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      value: c.pageProgressValue.value,
                      width: kWidth,
                      height: 6.0,
                      backgroundColor: Color(0xFF364670),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xff991EFF), Color(0xff42E9FF)],
                      ),
                    ),
                    SizedBox(height: 20.0.h),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        (c.currentPageIndex.value + 1).toString() + ' ' + 'of'.tr + ' ' + (c.pages.length).toString(),
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 16.0.sp,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.0.h),
                    Expanded(
                      child: PageView.builder(
                        controller: c.pageController.value,
                        onPageChanged: (value) {
                          c.currentPageIndex.value = value;
                        },
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: c.pages.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return c.pages[index];
                        },
                      ),
                    ),
                    isKeyboardOpen(context) ? SizedBox.shrink() : SizedBox(height: 100.0.h),
                  ],
                ),
                isKeyboardOpen(context)
                    ? SizedBox.shrink()
                    : Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          color: AppColors.surfaceBackground,
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              c.currentPageIndex.value == 0
                                  ? c.isNewContact.value
                                      ? Text(
                                          'invitationConfirmation'.tr,
                                          textAlign: TextAlign.center,
                                          style: interTextStyle.copyWith(
                                            fontSize: 12.0.sp,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.secondaryTextColor,
                                          ),
                                        )
                                      : SizedBox()
                                  : c.currentPageIndex.value == 2
                                      ? SizedBox()
                                      : SizedBox(),
                              SizedBox(height: 12.w),
                              CustomButton(
                                buttonLabel: '',
                                borderSide: BorderSide.none,
                                backgroundColor: c.currentPageIndex.value == 0
                                    ? c.selectedContactEmail.value.isEmpty
                                        ? AppColors.disableButtonColor
                                        : AppColors.buttonColor
                                    : c.paymentList[0].verificationStatus == 'created'
                                        ? AppColors.disableButtonColor
                                        : AppColors.buttonColor,
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 40.w, right: 40.w),
                                    child: Text(
                                      c.currentPageIndex.value == 0
                                          ? c.isNewContact.value
                                              ? 'selectAndInvite'.tr
                                              : 'next'.tr
                                          : c.currentPageIndex.value == 2
                                              ? 'send'.tr + ' ${formatTotal(double.parse(c.recipientAmount.value))} USD'
                                              : 'next'.tr,
                                      maxLines: 1,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: interTextStyle.copyWith(
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w700,
                                        color: c.currentPageIndex.value == 0
                                            ? c.selectedContactEmail.value.isEmpty
                                                ? AppColors.disableFontColor
                                                : AppColors.textWhiteColor
                                            : AppColors.textWhiteColor,
                                      ),
                                    ),
                                  ),
                                ),
                                onPressed: () async {
                                  if (c.currentPageIndex.value == 0) {
                                    disposeKeyboard();
                                    if (c.selectedContactEmail.value.isNotEmpty) {
                                      Timer(const Duration(milliseconds: 200), () {
                                        if (c.selectedContactEmail.value.isValidEmail()) {
                                          if (c.isFirstPayment.value) {
                                            c.isNewEmailValid.value = true;
                                            confirmationSheet(
                                              image: c.selectedContactImage.value,
                                              displayName: c.selectedContactDisplayName.value,
                                              emailAddress: c.selectedContactEmail.value,
                                            );
                                          } else {
                                            c.pageController.value.nextPage(
                                              duration: const Duration(milliseconds: 300),
                                              curve: Curves.easeInOut,
                                            );
                                            c.increasePageProgressValue();
                                          }
                                        } else {
                                          c.isNewEmailValid.value = false;
                                        }
                                      });
                                    } else {}
                                  } else {}
                                  if (c.currentPageIndex.value == 1) {
                                    if (c.paymentList[0].paymentMethodType == 'Bank') {
                                      if (c.paymentList[0].verificationStatus == 'verified') {
                                        if (c.amountFormKey.currentState!.validate() && c.paymentList.isNotEmpty) {
                                          disposeKeyboard();
                                          Timer(const Duration(milliseconds: 200), () {
                                            c.pageController.value.nextPage(
                                              duration: const Duration(milliseconds: 300),
                                              curve: Curves.easeInOut,
                                            );
                                            c.increasePageProgressValue();
                                          });
                                        } else {
                                          if (c.paymentList.isEmpty) {
                                            Toast.infoToast(message: 'Payment method not found!');
                                          }
                                        }
                                      }
                                    } else {
                                      if (c.amountFormKey.currentState!.validate() && c.paymentList.isNotEmpty) {
                                        disposeKeyboard();
                                        Timer(const Duration(milliseconds: 200), () {
                                          c.pageController.value.nextPage(
                                            duration: const Duration(milliseconds: 300),
                                            curve: Curves.easeInOut,
                                          );
                                          c.increasePageProgressValue();
                                        });
                                      } else {
                                        if (c.paymentList.isEmpty) {
                                          Toast.infoToast(message: 'Payment method not found!');
                                        }
                                      }
                                    }
                                  } else {}
                                  if (c.currentPageIndex.value == 2) {
                                    if (c.recipientAmount.value.isNotEmpty) {
                                      await c.pushPayment();
                                    }
                                  } else {}
                                },
                              ),
                            ],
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

  confirmationSheet({
    required String image,
    required String displayName,
    required String emailAddress,
  }) {
    return Get.bottomSheet(
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16.0.h),
              Container(
                height: 5.0.h,
                width: 40.0.w,
                decoration: BoxDecoration(
                  color: Color(0xFFD0D5DD).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              SizedBox(height: 24.0.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'confirmation'.tr,
                      style: interTextStyle.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.0.sp,
                        color: Colors.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close_rounded,
                        size: 24.0,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28.0.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'thisIsTheFirstTimeYouAreSendingMoneyToThisRecipientPleaseConfirmTheRecipientIsCorrect'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryTextColor,
                  ),
                ),
              ),
              SizedBox(height: 8.0.h),
              Container(
                padding: EdgeInsets.all(12.0),
                margin: EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  color: Color(0xFF6154FD).withOpacity(0.2),
                ),
                child: image.isEmpty
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              emailAddress,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16.0.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      )
                    : listTile(
                        leading: Container(
                          height: 45.0.h,
                          width: 45.0.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: networkImage(
                            imageUrl: image,
                          ),
                        ),
                        title: Text(
                          displayName,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.0.sp,
                          ),
                        ),
                        subTitle: Text(
                          emailAddress,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0.sp,
                          ),
                        ),
                        spaceLeadingTitle: 12.0,
                        spaceTitleSubTitle: 0,
                      ),
              ),
              SizedBox(height: 20.0.h),
              Divider(
                color: Color(0xFF364670),
                thickness: 1.5,
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: GestureDetector(
                  onTap: () {
                    Get.back();
                    c.increasePageProgressValue();
                    c.pageController.value.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: AppColors.buttonColor,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Center(
                      child: Text(
                        'confirm'.tr,
                        style: interTextStyle.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16.0.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.0.h),
            ],
          ),
        ),
      ),
    );
  }
}
