import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/add_payment_method/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_cardnumberinputformatter.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class AddCardView extends StatefulWidget {
  const AddCardView({super.key});

  @override
  State<AddCardView> createState() => _AddCardViewState();
}

class _AddCardViewState extends State<AddCardView> {
  final c = Get.put(IdentificationController());

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            focusNode: c.cardNumberNode,
          ),
          KeyboardActionsItem(
            focusNode: c.expNode,
          ),
          KeyboardActionsItem(
            focusNode: c.cvvNode,
          ),
        ]);
  }

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddCardView');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            c.isCardOrAccountNotAdded.value == true
                ? errorMessage(
                    errorMessage:
                        c.stripeError.isNotEmpty ? c.stripeError.value : '',
                  )
                : SizedBox(),
            SizedBox(height: 16.0.h),
            paymentMethodFlowHeadings(
              text: 'addingACard'.tr,
            ),
            SizedBox(height: 32.0.h),
            Form(
              key: c.addCardKey,
              child: Expanded(
                child: Theme(
                  data: keyboardToolbarTheme(context),
                  child: KeyboardActions(
                    tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                    config: _buildConfig(context),
                    child: Column(
                      children: [
                        CustomTextFormField(
                          controller: c.cardNumberController.value,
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
                          labelText: ''
                              'cardNumber'.tr,
                          focusNode: c.cardNumberNode,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(16),
                            CardNumberInputFormatter(),
                          ],
                          labelStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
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
                              return 'pleaseEnterCardNumber'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextFormField(
                                controller: c.expController.value,
                                labelText: 'expirationDate'.tr,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(5),
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^[0-9/]*$')),
                                  TextInputFormatter.withFunction(
                                      (oldValue, newValue) {
                                    String text = newValue.text;
                                    if (newValue.text.length == 2 &&
                                        oldValue.text.length != 3) {
                                      text += '/';
                                    }
                                    return TextEditingValue(
                                      text: text,
                                      selection: TextSelection.collapsed(
                                          offset: text.length),
                                    );
                                  })
                                ],
                                labelStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                contentPadding:
                                    EdgeInsets.only(left: 20.0, right: 10.0),
                                keyboardType: TextInputType.number,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 16.sp),
                                errorBorder: errorBorder,
                                focusedErrorBorder: focusedErrorBorder,
                                focusNode: c.expNode,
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
                                controller: c.cvvController.value,
                                labelText: 'cvv'.tr,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                focusNode: c.cvvNode,
                                labelStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                contentPadding:
                                    EdgeInsets.only(left: 20.0, right: 10.0),
                                keyboardType: TextInputType.number,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 16.sp),
                                errorBorder: errorBorder,
                                focusedErrorBorder: focusedErrorBorder,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'pleaseEnterCVV'.tr;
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
            ),
          ],
        ),
      ),
    );
  }
}
