import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/add_payment_method/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class AddBankAccountView extends StatefulWidget {
  const AddBankAccountView({super.key});
  @override
  State<AddBankAccountView> createState() => _AddBankAccountViewState();
}

class _AddBankAccountViewState extends State<AddBankAccountView> {
  final c = Get.put(IdentificationController());
  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            focusNode: c.accountNickNameNode,
          ),
          KeyboardActionsItem(
            focusNode: c.routingNumberNode,
          ),
          KeyboardActionsItem(
            focusNode: c.accountNumberNode,
          ),
          KeyboardActionsItem(
            focusNode: c.confirmAccountNumberNode,
          ),
        ]);
  }

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddBankAccountView');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            c.isCardOrAccountNotAdded.value
                ? errorMessage(errorMessage: c.stripeError.value)
                : SizedBox(),
            SizedBox(height: 16.0.h),
            paymentMethodFlowHeadings(
              text: 'addingBankAccount'.tr,
            ),
            SizedBox(height: 32.0.h),
            Form(
              key: c.addBankAccountKey,
              child: Expanded(
                child: Theme(
                  data: keyboardToolbarTheme(context),
                  child: KeyboardActions(
                    tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                    config: _buildConfig(context),
                    child: Column(
                      children: [
                        CustomTextFormField(
                          controller: c.accountNickNameController.value,
                          labelText: 'accountNickNameOptional'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          focusNode: c.accountNickNameNode,
                          contentPadding:
                              EdgeInsets.only(left: 20.0, right: 10.0),
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.routingNumberController.value,
                          labelText: 'routingNumber'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding:
                              EdgeInsets.only(left: 20.0, right: 10.0),
                          keyboardType: TextInputType.number,
                          focusNode: c.routingNumberNode,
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
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.accountNumberController.value,
                          labelText: 'accountNumber'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding:
                              EdgeInsets.only(left: 20.0, right: 10.0),
                          keyboardType: TextInputType.number,
                          focusNode: c.accountNumberNode,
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
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.confirmAccountNumberController.value,
                          labelText: 'confirmAccountNumber'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding:
                              EdgeInsets.only(left: 20.0, right: 10.0),
                          keyboardType: TextInputType.number,
                          focusNode: c.confirmAccountNumberNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(16),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterConfirmAccountNumber'.tr;
                            } else if (value !=
                                c.accountNumberController.value.text) {
                              return 'confirmAccountNumberNotMatched'.tr;
                            }
                            return null;
                          },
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
