import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/formatters/currency_input_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:super_tooltip/super_tooltip.dart';

Widget totalBalance({
  required double availableBalance,
  required double pendingBalance,
  required double processingBalance,
  required SuperTooltipController superTooltipController,
  String title = 'availableBalance',
}) {
  String pendingBalanceValue =
      (pendingBalance + processingBalance).toStringAsFixed(2);
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(15.0),
        topLeft: Radius.circular(15.0),
        bottomLeft: Radius.circular(12.0),
        bottomRight: Radius.circular(12.0),
      ),
      gradient: LinearGradient(
        colors: [
          Color(0xFF373e50).withOpacity(0.9),
          Color(0xFF282f44).withOpacity(0.7),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    ),
    child: Column(
      children: [
        Stack(
          children: [
            Image.asset(
              AppImages.balanceBg,
              width: kWidth,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 16.h,
                  ),
                  Text(
                    title,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${availableBalance.toStringAsFixed(2)} USD',
                    style: interTextStyle.copyWith(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        pendingBalanceValue != '0.00'
            ? Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 14.0, horizontal: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'pendingBalance'.tr,
                          style: TextStyle(
                            color: AppColors.whiteColor.withOpacity(0.7),
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 6.w),
                          child: SuperTooltip(
                            hideTooltipOnBarrierTap: true,
                            toggleOnTap: true,
                            hideTooltipOnTap: true,
                            right: 107.w,
                            left: 30.w,
                            top: 6.h,
                            arrowLength: 8.h,
                            arrowTipDistance: 17,
                            showOnTap: true,
                            elevation: 0.0,
                            borderColor: AppColors.whiteColor,
                            borderRadius: 8,
                            showBarrier: true,
                            barrierColor: Colors.transparent,
                            controller: superTooltipController,
                            backgroundColor: AppColors.whiteColor,
                            content: Text(
                              'transferFundsAfterCompleteVerification'.tr,
                              softWrap: true,
                              style: interTextStyle.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF14171F),
                              ),
                            ),
                            child: SvgPicture.asset(
                              AppImages.infoCircleIcon,
                              width: 23,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$pendingBalanceValue USD',
                      style: TextStyle(
                        color: AppColors.whiteColor,
                        fontSize: 18.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox(),
      ],
    ),
  );
  // return Container(
  //   decoration: BoxDecoration(
  //     color: Color(0xFF6154FD).withOpacity(0.2),
  //     border: Border.all(
  //       color: Color(0xFF364670),
  //     ),
  //     borderRadius: BorderRadius.circular(12.0),
  //   ),
  //   padding: EdgeInsets.all(16.0),
  //   child: Center(
  //     child: Column(
  //       children: [
  //         Text(
  //           'availableBalance'.tr,
  //           style: interTextStyle.copyWith(
  //             fontWeight: FontWeight.w500,
  //             fontSize: 14.0.sp,
  //             color: Colors.white,
  //           ),
  //         ),
  //         Text(
  //           amount,
  //           style: interTextStyle.copyWith(
  //             fontSize: 24.0.sp,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.white,
  //           ),
  //         ),
  //       ],
  //     ),
  //   ),
  // );
}

Widget transactionBox(
    {required String image,
    required String userName,
    required String transactionType,
    required String quantity,
    required String transactionDate,
    required String status,
    required String memo,
    required bool isTransferred,
    required void Function() onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(16.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 42.h,
                width: 42.h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Color(0xFF6154FD).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: isTransferred
                    ? Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Image.asset(AppImages.arrowTransfer),
                      )
                    : networkImage(imageUrl: image),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            capitalizeUsername(userName),
                            maxLines: 1,
                            style: interTextStyle.copyWith(
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.0.w),
                        Text(
                          '$transactionType$quantity',
                          style: interTextStyle.copyWith(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.0.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          transactionDate,
                          style: interTextStyle.copyWith(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50.0),
                            color: paymentStatusColor(status: status),
                          ),
                          child: Text(
                            status,
                            style: interTextStyle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (memo.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12.0),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Color(0x206154FD),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize
                        .min, // or MainAxisSize.max if you want full width
                    crossAxisAlignment: memo.length > 75
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: memo.length > 75 ? 6 : 0),
                        child: ImageIcon(
                          AssetImage(AppImages.icMemo),
                          size: 16.0,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          memo,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

Widget splitTransactionBox(
    {required String image,
    required String userName,
    required String email,
    required String splitPart,
    final bool hidePart = false,
    required void Function() onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(16.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 42.h,
                width: 42.h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Color(0xFF6154FD).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: networkImage(imageUrl: image),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            capitalizeUsername(userName),
                            maxLines: 1,
                            style: interTextStyle.copyWith(
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.0.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          email,
                          style: interTextStyle.copyWith(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!hidePart)
                Text(
                  splitPart,
                  maxLines: 1,
                  style: interTextStyle.copyWith(
                    fontSize: 14.0.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget sendMoneyFlowHeadings({
  required String text,
}) {
  return Text(
    text,
    style: interTextStyle.copyWith(
      fontSize: 24.0.sp,
      fontWeight: FontWeight.w600,
    ),
  );
}

Widget amountField({
  required String label,
  required String countryCode,
  required String countryCurrency,
  required TextEditingController controller,
  required void Function() onTap,
  required dynamic Function(String) onChanged,
  required bool canChangeCurrency,
  String? Function(String?)? validator,
  FocusNode? node,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: interTextStyle.copyWith(
          fontSize: 14.0.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
      SizedBox(height: 4.0.h),
      CustomTextFormField(
        controller: controller,
        onChanged: (value) {
          if (value == '0.00') {
            controller.text = '';
            controller.selection =
                TextSelection.collapsed(offset: controller.text.length);
          } else {
            onChanged(value);
          }
        },
        hintText: '0',
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        validator: validator,
        inputFormatters: [
          MaxCurrencyValueInputFormatter(
            maxValue: GlobalConstant.paymentLimit,
            mantissaLength: 2,
          ),],
        focusNode: node,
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
        suffixIcon: GestureDetector(
          onTap: canChangeCurrency ? onTap : () {},
          child: Container(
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
                Container(
                  padding: EdgeInsets.all(1.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: CountryFlag.fromCountryCode(
                    countryCode,
                    height: 20.0,
                    width: 20.0,
                    shape: Circle(),
                  ),
                ),
                SizedBox(width: 8.0.w),
                Text(
                  countryCurrency,
                  style: interTextStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 16.0.sp,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8.0.w),
                canChangeCurrency
                    ? Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 24.0.sp,
                        color: Colors.white,
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}


class MaxCurrencyValueInputFormatter extends TextInputFormatter {
  final double maxValue;
  final CurrencyInputFormatter _currencyFormatter;

  MaxCurrencyValueInputFormatter({
    this.maxValue = 999999.99,
    int mantissaLength = 2,
    String? leadingSymbol,
  }) : _currencyFormatter = CurrencyInputFormatter(
    mantissaLength: mantissaLength,
    leadingSymbol: leadingSymbol ?? '',
  );

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = _currencyFormatter.formatEditUpdate(oldValue, newValue);
    final numericString = formatted.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final value = double.tryParse(numericString) ?? 0;

    if (value > maxValue) {
      return oldValue;
    }

    return formatted;
  }
}

Widget recipientAmountBox({
  required String amount,
  required String countryCode,
  required String countryCurrency,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'recipientWillGet'.tr,
        style: interTextStyle.copyWith(
          fontSize: 14.0.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
      SizedBox(height: 4.0.h),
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
            Expanded(
              child: Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(1.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: CountryFlag.fromCountryCode(
                    countryCode,
                    height: 20.0,
                    width: 20.0,
                    shape: Circle(),
                  ),
                ),
                SizedBox(width: 8.0.w),
                Text(
                  countryCurrency,
                  style: interTextStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 16.0.sp,
                    color: AppColors.secondaryTextColor,
                  ),
                ),
                SizedBox(width: 8.w),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
