import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/add_payment_method_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_cardnumberinputformatter.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class AddPaymentMethodView extends StatefulWidget {
  const AddPaymentMethodView({super.key});

  @override
  State<AddPaymentMethodView> createState() => _AddPaymentMethodViewState();
}

class _AddPaymentMethodViewState extends State<AddPaymentMethodView> {
  AddPaymentMethodController controller = Get.put(AddPaymentMethodController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddPaymentMethodView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              padding: EdgeInsets.only(top: Platform.isAndroid ? 10.0 : 10.0),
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
                'addNewPaymentMethod'.tr,
                style: interTextStyle.copyWith(
                    fontSize: 20.sp, fontWeight: FontWeight.w600),
              ),
              trailingWidget: const SizedBox(
                height: 30.0,
                width: 30.0,
              ),
              bottomSafeArea: false,
            ),
            SizedBox(height: 20.0.h),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: _paymentMethod(
                      icon: AppImages.banksPng,
                      title: 'bankAccount'.tr,
                      isSelected: controller.selectedMethod.value == 'Bank'
                          ? true
                          : false,
                      onTap: () {
                        controller.selectedMethod.value = 'Bank';
                      },
                    ),
                  ),
                  SizedBox(width: 15.0.w),
                  Expanded(
                    child: _paymentMethod(
                      icon: AppImages.cardsPng,
                      title: 'debitCard'.tr,
                      isSelected: controller.selectedMethod.value == 'Card'
                          ? true
                          : false,
                      onTap: () {
                        controller.selectedMethod.value = 'Card';
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.0.h),
            Obx(
              () => controller.selectedMethod.value == 'Bank'
                  ? _addBank()
                  : _addCard(),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Obx(
                () => CustomButton(
                  height: 48.h,
                  backgroundColor: AppColors.buttonColor,
                  onPressed: () {
                    if (controller.selectedMethod.value == 'Bank') {
                      if (controller.addBankAccountKey.currentState!
                          .validate()) {
                        controller.generateBankStripeToken();
                      }
                    } else {
                      if (controller.addCardKey.currentState!.validate()) {
                        controller.generateCardStripeToken();
                      }
                    }
                  },
                  buttonLabel: '',
                  borderSide: const BorderSide(width: 0),
                  margin: EdgeInsets.symmetric(vertical: 20.0),
                  child: Text(
                    controller.selectedMethod.value == 'Bank'
                        ? 'confirmation'.tr
                        : 'save'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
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

  _paymentMethod({
    required String icon,
    required String title,
    required void Function() onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.0),
        decoration: BoxDecoration(
            color: Color(0xFF2A334C),
            borderRadius: BorderRadius.circular(12.0),
            border: isSelected
                ? GradientBoxBorder(
                    gradient: LinearGradient(
                      stops: [0, 1],
                      begin: Alignment(0.100, -0.7),
                      end: Alignment(0.35, 0.7),
                      colors: [
                        Color(0xFF9821FF),
                        Color(0xFF54BFFF),
                      ],
                    ),
                  )
                : Border.all(
                    color: Color(0xFF2A334C),
                  )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              icon,
              height: 22.0,
              color: AppColors.secondaryTextColor,
            ),
            SizedBox(height: 8.0),
            Text(
              title,
              style: interTextStyle.copyWith(
                color: Colors.white,
                fontSize: 15.0.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _addBank() {
    KeyboardActionsConfig _buildConfig(BuildContext context) {
      return KeyboardActionsConfig(
          keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
          keyboardBarColor: AppColors.keyboardToolbar,
          nextFocus: true,
          actions: [
            KeyboardActionsItem(
              focusNode: controller.accountNickNameNode,
            ),
            KeyboardActionsItem(
              focusNode: controller.routingNumberNode,
            ),
            KeyboardActionsItem(
              focusNode: controller.accountNumberNode,
            ),
            KeyboardActionsItem(
              focusNode: controller.confirmAccountNumberNode,
            ),
          ]);
    }

    return Form(
      key: controller.addBankAccountKey,
      child: Expanded(
        child: Theme(
          data: keyboardToolbarTheme(context),
          child: KeyboardActions(
            tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
            config: _buildConfig(context),
            child: Column(
              children: [
                CustomTextFormField(
                  controller: controller.routingNumberController.value,
                  labelText: 'routingNumber'.tr,
                  labelStyle: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 15.sp,
                  ),
                  contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                  keyboardType: TextInputType.number,
                  focusNode: controller.routingNumberNode,
                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                  errorBorder: errorBorder,
                  focusedErrorBorder: focusedErrorBorder,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'pleaseEnterRoutingNumber'.tr;
                    }
                    else if (value.length < 9) {
                      return 'pleaseEnterValidRoutingNumber'.tr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15.0.h),
                CustomTextFormField(
                  controller: controller.accountNumberController.value,
                  labelText: 'accountNumber'.tr,
                  labelStyle: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 15.sp,
                  ),
                  contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                  keyboardType: TextInputType.number,
                  focusNode: controller.accountNumberNode,
                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                  errorBorder: errorBorder,
                  focusedErrorBorder: focusedErrorBorder,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'pleaseEnterAccountNumber'.tr;
                    }
                    else if (value.length < 9) {
                      return 'pleaseEnterValidAccountNumber'.tr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15.0.h),
                CustomTextFormField(
                  controller: controller.confirmAccountNumberController.value,
                  labelText: 'confirmAccountNumber'.tr,
                  labelStyle: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 15.sp,
                  ),
                  contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                  keyboardType: TextInputType.number,
                  focusNode: controller.confirmAccountNumberNode,
                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                  errorBorder: errorBorder,
                  errorMaxLines: 2,
                  focusedErrorBorder: focusedErrorBorder,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'pleaseEnterConfirmAccountNumber'.tr;
                    } else if (value !=
                        controller.accountNumberController.value.text) {
                      return 'accountNumberAndConfirmationAccountNumberDoNotMatch'
                          .tr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15.0.h),
                CustomTextFormField(
                  controller: controller.accountNickNameController.value,
                  labelText: 'accountNickNameOptional'.tr,
                  onFieldSubmitted: (value) {
                    if (controller.selectedMethod.value == 'Bank') {
                      if (controller.addBankAccountKey.currentState!
                          .validate()) {
                        controller.generateBankStripeToken();
                      }
                    } else {
                      if (controller.addCardKey.currentState!.validate()) {
                        controller.generateCardStripeToken();
                      }
                    }
                  },
                  maxLines: 1,
                  labelStyle: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 15.sp,
                  ),
                  textInputAction: TextInputAction.done,
                  focusNode: controller.accountNickNameNode,
                  contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                  errorBorder: errorBorder,
                  focusedErrorBorder: focusedErrorBorder,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  _addCard() {
    KeyboardActionsConfig _buildConfig(BuildContext context) {
      return KeyboardActionsConfig(
          keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
          keyboardBarColor: AppColors.keyboardToolbar,
          nextFocus: true,
          actions: [
            KeyboardActionsItem(
              focusNode: controller.cardNumberNode,
            ),
            KeyboardActionsItem(
              focusNode: controller.expNode,
            ),
            KeyboardActionsItem(
              focusNode: controller.cvvNode,
            ),
          ]);
    }

    return Form(
      key: controller.addCardKey,
      child: Expanded(
        child: Theme(
          data: keyboardToolbarTheme(context),
          child: KeyboardActions(
            tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
            config: _buildConfig(context),
            child: Column(
              children: [
                CustomTextFormField(
                  controller: controller.cardNumberController.value,
                  prefixIcon: Container(
                    width: 50.0,
                    margin: EdgeInsets.only(right: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(width: 2.0),
                        Image.asset(
                          AppImages.debitCardPng,
                          height: 20.0.h,
                          color: Color(0xFF606A74),
                        ),
                        Container(
                          height: 20.0,
                          width: 1.5,
                          color: Color(0xFF364670),
                        ),
                      ],
                    ),
                  ),
                  labelText: 'cardNumber'.tr,
                  focusNode: controller.cardNumberNode,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                    CardNumberInputFormatter(),
                  ],
                  labelStyle: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 15.sp,
                  ),
                  contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                  keyboardType: TextInputType.number,
                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                  errorBorder: errorBorder,
                  focusedErrorBorder: focusedErrorBorder,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'pleaseEnterCardNumber'.tr;
                    }
                    else if (value.length < 19) {
                      return 'pleaseEnterValidCardNumber'.tr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15.0.h),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        controller: controller.expController.value,
                        labelText: 'expDate'.tr,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(5),
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^[0-9/]*$')),
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            String text = newValue.text;
                            if (newValue.text.length == 2 &&
                                oldValue.text.length != 3) {
                              text += '/';
                            }
                            return TextEditingValue(
                              text: text,
                              selection:
                                  TextSelection.collapsed(offset: text.length),
                            );
                          })
                        ],
                        labelStyle: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 15.sp,
                        ),
                        contentPadding:
                            EdgeInsets.only(left: 20.0, right: 10.0),
                        keyboardType: TextInputType.number,
                        errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                        errorBorder: errorBorder,
                        focusedErrorBorder: focusedErrorBorder,
                        focusNode: controller.expNode,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'pleaseEnterEXP'.tr;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 12.0.w),
                    Expanded(
                      child: CustomTextFormField(
                        controller: controller.cvvController.value,
                        labelText: 'cvv'.tr,
                        onFieldSubmitted: (value) {
                          if (controller.selectedMethod.value == 'Bank') {
                            if (controller.addBankAccountKey.currentState!
                                .validate()) {
                              controller.generateBankStripeToken();
                            }
                          } else {
                            if (controller.addCardKey.currentState!
                                .validate()) {
                              controller.generateCardStripeToken();
                            }
                          }
                        },
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        focusNode: controller.cvvNode,
                        labelStyle: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 15.sp,
                        ),
                        contentPadding:
                            EdgeInsets.only(left: 20.0, right: 10.0),
                        keyboardType: TextInputType.number,
                        errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                        errorBorder: errorBorder,
                        focusedErrorBorder: focusedErrorBorder,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'pleaseEnterCVV'.tr;
                          } else if (value.length < 3) {
                            return 'pleaseEnterValidCVV'.tr;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
