import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/formatters/currency_input_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_verification_controller.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class PaymentVerificationView extends StatefulWidget {
  const PaymentVerificationView({super.key});

  @override
  State<PaymentVerificationView> createState() => _PaymentVerificationViewState();
}

class _PaymentVerificationViewState extends State<PaymentVerificationView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentVerificationView');
  }

  PaymentVerificationController controller = Get.put(PaymentVerificationController());
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: GestureDetector(
        onTap: () => disposeKeyboard(),
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            leading: SizedBox(),
            title: Text(
              'verification'.tr,
              style: interTextStyle.copyWith(
                color: AppColors.appWhiteColor,
                fontWeight: FontWeight.w600,
                fontSize: 22.0.sp,
              ),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'verificationInfoFirst'.tr +
                      ' ' +
                      controller.accountNumber.value +
                      ' ' +
                      'verificationInfoSecond'.tr + ' ' +
                      DateFormat('MMMM d, yyyy').format(DateTime.now()) +
                      '.',
                  textAlign: TextAlign.center,
                  style: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 16.0.sp,
                  ),
                ),
                SizedBox(height: 24.0.h),
                Form(
                  key: controller.formField,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _creditAmountField(
                        controller: controller.firstCreditAmountController.value,
                        labelText: 'firstCreditAmount'.tr,
                        onChanged: (value) {
                          controller.firstCreditAmount.value = double.parse(value.replaceAll(',', ''));
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'enterFirstCreditAmount'.tr;
                          }
                          return null;
                        },
                      ),
                      _exText(),
                      SizedBox(height: 20.0.h),
                      _creditAmountField(
                        controller: controller.secondCreditAmountController.value,
                        labelText: 'secondCreditAmount'.tr,
                        onChanged: (value) {
                          controller.secondCreditAmount.value = double.parse(value.replaceAll(',', ''));
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'enterSecondCreditAmount'.tr;
                          }
                          return null;
                        },
                      ),
                      _exText(),
                    ],
                  ),
                ),
                SizedBox(height: 25.0.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF2A334C),
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                      color: Color(0xFF364670),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'totalAmount'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 40.0.w),
                      Obx(
                        () => Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${formatTotal(controller.firstCreditAmount.value + controller.secondCreditAmount.value)} USD',
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 16.0.sp,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Spacer(),
                Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (controller.formField.currentState!.validate()) {
                          LoadingOverlay.of().show();
                          final id = setPaymentMethodsController.paymentMethodList.firstWhere((item) => item.defaultForCurrency!).id;
                          controller.verifyMicroPayment(id: id!);
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.only(top: 12.0, bottom: 12.0),
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Center(
                          child: Text(
                            'confirmAmounts'.tr,
                            style: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.0.w),
                    GestureDetector(
                      onTap: () {
                        Get.offNamedUntil('/payment-method-view', (route) => route.settings.name == Routes.BOTTOM_NAV_BAR);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50.0),
                          border: Border.all(color: AppColors.whiteColor),
                        ),
                        child: Center(
                          child: Text(
                            'skipForNow'.tr,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  _creditAmountField({
    required TextEditingController controller,
    required String labelText,
    String? Function(String?)? validator,
    dynamic Function(String)? onChanged,
  }) {
    return CustomTextFormField(
      controller: controller,
      onChanged: onChanged,
      hintText: '0.00',
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      validator: validator,
      inputFormatters: [CurrencyInputFormatter(mantissaLength: 2)],
      labelText: labelText,
      contentPadding: EdgeInsets.only(
        left: 16.0,
        top: 12.0,
        bottom: 12.0,
      ),
      hintStyle: interTextStyle.copyWith(
        color: Color(0xFF747C91),
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
      ),
      textStyle: interTextStyle.copyWith(
        color: Colors.white,
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFF6154FD),
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      suffixIcon: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8.0),
            bottomRight: Radius.circular(8.0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'USD',
              style: interTextStyle.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 16.0.sp,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _exText() {
    return Text(
      'ex'.tr +' : 0.06 USD',
      style: interTextStyle.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 14.0.sp,
        color: Color(0xFF747C91),
      ),
    );
  }
}
