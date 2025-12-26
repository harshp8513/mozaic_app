import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/modules/transfer_funds/controller/transfer_funds_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/gradient_progress_bar/src/linear/animated_progress_bar.dart';

class IdentificationView extends StatefulWidget {
  const IdentificationView({super.key});

  @override
  State<IdentificationView> createState() => _IdentificationViewState();
}

class _IdentificationViewState extends State<IdentificationView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'IdentificationView');
  }

  final c = Get.put(IdentificationController());
  final transferFundsCon = Get.put(TransferFundsController());

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: GestureDetector(
        onTap: () => disposeKeyboard(),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Obx(
            () => Stack(
              children: [
                Column(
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
                          if (c.currentPageIndex.value != 0) {
                            if (c.initialPage.value == 4) {
                              Get.back();
                            } else if (c.initialPage.value == 6) {
                              c.paymentMethodProgressValue.value =
                                  c.paymentMethodProgressValue.value - 0.5;
                              if (c.currentPageIndex.value == 6) {
                                Get.back();
                              } else {
                                if (c.currentPageIndex.value == 8) {
                                  c.pageController.value.jumpToPage(6);
                                } else {
                                  c.pageController.value.previousPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                              }
                            } else {
                              c.decreasePageProgressValue();
                              if (c.currentPageIndex.value == 8) {
                                c.pageController.value.jumpToPage(6);
                              } else {
                                if (c.currentPageIndex != 8) {
                                  c.pageController.value.previousPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                } else {}
                              }
                            }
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
                      value: c.initialPage.value == 5
                          ? c.paymentMethodProgressValue.value
                          : c.pageProgressValue.value,
                      width: kWidth,
                      height: 6.0,
                      backgroundColor: Color(0xFF364670),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xff991EFF), Color(0xff42E9FF)],
                      ),
                    ),
                    SizedBox(height: 24.0.h),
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
                    SizedBox(height: 100.0.h),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                      child: Container(
                    color: AppColors.surfaceBackground,
                    padding: EdgeInsets.only(
                        top: c.currentPageIndex.value != 4 ? 20.0.h : 0),
                    child: Obx(
                      () => Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            displayDivider(),
                            Padding(
                              padding:
                                  EdgeInsets.only(left: 20.0.h, right: 20.0.h),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  displayAccept(),
                                  CustomButton(
                                    buttonLabel: '',
                                    borderSide: BorderSide.none,
                                    backgroundColor:
                                        c.currentPageIndex.value == 0
                                            ? c.selectedTypeIndex.value != -1
                                                ? AppColors.buttonColor
                                                : AppColors.disableButtonColor
                                            : c.currentPageIndex.value == 5
                                                ? c.selectedDepositMethodIndex
                                                            .value !=
                                                        -1
                                                    ? AppColors.buttonColor
                                                    : AppColors
                                                        .disableButtonColor
                                                : AppColors.buttonColor,
                                    child: Center(
                                      child: Text(
                                              c.currentPageIndex == 2 &&
                                                      c.selectedType.value ==
                                                          'individual'
                                                  ? 'verify'.tr
                                                  : c.currentPageIndex > 0 &&
                                                          c.currentPageIndex <
                                                              3 &&
                                                          c.selectedType
                                                                  .value !=
                                                              'individual'
                                                      ? 'next'.tr
                                                      : c.currentPageIndex >
                                                                  2 &&
                                                              c.selectedType
                                                                      .value !=
                                                                  'individual'
                                                          ? 'verify'.tr
                                                          : c.currentPageIndex
                                                                      .value ==
                                                                  6
                                                              ? 'saveBankAccount'
                                                                  .tr
                                                              : c.currentPageIndex
                                                                          .value ==
                                                                      7
                                                                  ? 'saveCard'
                                                                      .tr
                                                                  : 'next'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 16.0.sp,
                                                fontWeight: FontWeight.w700,
                                                color: c.currentPageIndex.value ==
                                                            0 &&
                                                        c.selectedTypeIndex.value ==
                                                            -1
                                                    ? AppColors.disableFontColor
                                                    : c.currentPageIndex.value ==
                                                            0
                                                        ? c.selectedCountryCode
                                                                    .value !=
                                                                ''
                                                            ? AppColors
                                                                .textWhiteColor
                                                            : AppColors
                                                                .disableFontColor
                                                        : c.currentPageIndex
                                                                    .value ==
                                                                1
                                                            ? c.selectedTypeIndex
                                                                        .value !=
                                                                    -1
                                                                ? AppColors
                                                                    .textWhiteColor
                                                                : AppColors
                                                                    .disableFontColor
                                                            : c.currentPageIndex
                                                                        .value ==
                                                                    6
                                                                ? c.selectedDepositMethodIndex.value !=
                                                                        -1
                                                                    ? AppColors
                                                                        .textWhiteColor
                                                                    : AppColors
                                                                        .disableFontColor
                                                                : AppColors
                                                                    .textWhiteColor,
                                              ),
                                            ),
                                    ),
                                    onPressed: c.currentPageIndex.value == 0 &&
                                            c.selectedTypeIndex.value == -1
                                        ? null
                                        : _onNext,
                                  )
                                ],
                              ),
                            ),
                          ]),
                    ),
                  )),
                ),
                getLoaderBack(c.isLoading.value),
                getLoader(c.isLoading.value),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget displayDivider() {
    if (c.selectedType.value == 'individual' ||
        (c.selectedType.value != 'individual' &&
            c.currentPageIndex.value != 4)) {
      return SizedBox();
    }
    return Divider(
      height: 1.0.h,
      color: Color(0xFF364670),
    );
  }

  Widget displayAccept() {
    Log.d('displayAccept() called..');
    if (c.selectedType.value == 'individual' ||
        (c.selectedType.value != 'individual' &&
            c.currentPageIndex.value != 3)) {
      return SizedBox();
    }
    Log.d('return checkbox....');
    return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 10.0.h),
          Row(children: [
            Checkbox(
              value: c.isTermsAccepted.value,
              checkColor: Colors.white,
              activeColor: Color(0xFF755CF3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: BorderSide(
                color: AppColors.secondaryTextColor,
                width: 1.5,
              ),
              onChanged: (value) {
                c.isTermsAccepted.value = !c.isTermsAccepted.value;
              },
            ),
            Expanded(
                child: Text(
              'iHaveProvidedAllTheOwners'.tr,
              style: interTextStyle.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  height: 1.4),
            ))
          ]),
          SizedBox(height: 8.0.h)
        ]);
  }

  Future<void> _onNext() async {
    disposeKeyboard();
    if (c.currentPageIndex.value != 7) {
      if (c.currentPageIndex.value == 0) {
        if (c.selectedTypeIndex.value != -1) {
          c.increasePageProgressValue();
          c.pageController.value.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        } else {}
      } else {}
      if (c.currentPageIndex.value == 4) {
        if (c.selectedDepositMethodIndex != -1) {
          if (c.initialPage.value == 4) {
            c.paymentMethodProgressValue.value =
                c.paymentMethodProgressValue.value + 0.5;
          } else {
            c.increasePageProgressValue();
          }
          if (c.selectedDepositMethodIndex.value == 0) {
            c.pageController.value.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } else if (c.selectedDepositMethodIndex.value == 1) {
            c.pageController.value.jumpToPage(8);
          } else {}
        } else {}
      } else {}
      if (c.currentPageIndex.value == 1 ||
          c.currentPageIndex.value == 2 ||
          c.currentPageIndex.value == 3 ||
          c.currentPageIndex.value == 4 ||
          c.currentPageIndex.value == 6) {
        if (c.currentPageIndex.value == 1) {
          if (c.identificationAddressKey.currentState!.validate()) {
            c.increasePageProgressValue();
            c.pageController.value.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } else {}
        } else {}
        if (c.currentPageIndex.value == 2) {
          if (c.identificationNameKey.currentState!.validate()) {
            if (c.selectedType.value == 'individual') {
              c.putTenant((success) {
                if (success) {
                  Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
                }
              });
            } else {
              c.increasePageProgressValue();
              c.pageController.value.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
              c.addRepresentative();
            }
          } else {}
        } else {}
        if (c.currentPageIndex.value == 3) {
          if (c.isTermsAccepted.isTrue) {
            Log.d('selected owners ==== ${c.selectedOwnersList}');
            c.putTenant((success) {
              if (success) {
                Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
              }
            });
          } else if (c.selectedOwnersList.length == 0) {
            Toast.infoToast(message: 'Please add at least one owner');
          } else {
            Toast.infoToast(
                message: 'Check the box to verify ownership details.');
          }
        } else {}
        if (c.currentPageIndex.value == 4) {
          if (c.additionalVerificationKey.currentState!.validate()) {
            c.isLoading.value = true;
            c.authService
                .verifyFullSSN(c.fullSSNController.value.text.trim())
                .then((isVerified) async {
              if (isVerified) {
                await c.authService
                    .updateTaskStatus(0, newStatus: 'force_completed');
                await c.authService.getTenant();
                c.isLoading.value = false;
                Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
              }
            });
          } else {}
        } else {}
        if (c.currentPageIndex.value == 6) {
          if (c.addBankAccountKey.currentState!.validate()) {
            c.authService.isIdentified = true;
            c.generateBankAccountToken();
          } else {}
        } else {}
      } else {}
    } else {
      if (c.addCardKey.currentState!.validate()) {
        c.authService.isIdentified = true;
        transferFundsCon.cardList.forEach((e) => e.isSelected = false);
        transferFundsCon.cardList.add(
          CardModel(
            isSelected: c.authService.isIdentified,
            cardNumber: int.parse(
                c.cardNumberController.value.text.replaceAll('-', '').trim()),
            expDate: c.expController.value.text,
          ),
        );
        c.generateDebitCardToken();
      } else {}
    }
  }
}
