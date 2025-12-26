import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/modules/identification_flow/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class AdditionalVerificationView extends StatefulWidget {
  const AdditionalVerificationView({super.key});

  @override
  State<AdditionalVerificationView> createState() => _AdditionalVerificationViewState();
}

class _AdditionalVerificationViewState extends State<AdditionalVerificationView> {
  final c = Get.put(IdentificationController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AdditionalVerificationView');
  }

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            focusNode: c.fullSSNNode,
          )
        ]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          selectedTypeToggle(
            icon: c.selectedIcon.value,
            type: c.selectedType.value.tr,
          ),
          SizedBox(height: 4.0.h),
          identificationFlowHeadings(text: 'additionalVerification'.tr),
          SizedBox(height: 32.0.h),
          Form(
            key: c.additionalVerificationKey,
            child:  Expanded(
              child: Theme(
                data: keyboardToolbarTheme(context),
                child: KeyboardActions(
                  tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                  config: _buildConfig(context),
                  child: CustomTextFormField(
                    contentPadding: EdgeInsets.only(left: 10),
                    controller: c.fullSSNController.value,
                    labelText: 'fullSSN'.tr,
                    labelStyle: interTextStyle.copyWith(
                      color: AppColors.secondaryTextColor,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    keyboardType: TextInputType.number,
                    maxLines: 1,
                    obscureText: true,
                    focusNode: c.fullSSNNode,
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    errorBorder: errorBorder,
                    focusedErrorBorder: focusedErrorBorder,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    border: border,
                    textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'pleaseEnterFullSSN'.tr;
                      } else if (value.length != 9) {
                        return 'pleaseEnterValidFullSSN'.tr;
                      }
                      return null;
                    },
                  ),
                ),
              )
            ),
          ),
          SizedBox(height: 32.0.h),
          Text(
            'ssnInfo'.tr,
            textAlign: TextAlign.center,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
              fontSize: 14.0.sp,
            ),
          ),
        ],
      ),
    );
  }
}
