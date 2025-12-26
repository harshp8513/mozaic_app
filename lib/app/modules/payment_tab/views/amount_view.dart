import 'dart:ui';

import 'package:country_flags/country_flags.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/json/country_json.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/country_model.dart';
import 'package:mozaic/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/transfer_funds/widgets/common_widgets.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_payment_method.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:mozaic/app/widgets/shimmer/single_payment_method_shimmer.dart';
import 'package:super_tooltip/super_tooltip.dart';

class AmountView extends StatefulWidget {
  const AmountView({super.key});

  @override
  State<AmountView> createState() => _AmountViewState();
}

class _AmountViewState extends State<AmountView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AmountView');
  }

  final sendMoneyController = Get.put(SendMoneyController());
  final authService = Get.find<AuthenticationService>();
  final dashboardController = Get.put(DashboardController());
  final _controller = SuperTooltipController();

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            focusNode: sendMoneyController.amountNode,
          )
        ]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Theme(
          data: keyboardToolbarTheme(context),
          child: KeyboardActions(
            tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
            config: _buildConfig(context),
            child: RefreshIndicator(
              onRefresh: () {
                return sendMoneyController.getWalletPaymentMethods();
              },
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sendMoneyFlowHeadings(text: 'enterPaymentAmount'.tr),
                    SizedBox(height: 20.0.h),
                    Obx(
                      () => Form(
                          key: sendMoneyController.amountFormKey,
                          child: Focus(
                            onFocusChange: (value) {
                              if (!value) {
                                if (sendMoneyController.sendMoneyController.value.text.isNotEmpty) {
                                  sendMoneyController.calculateFees(
                                    name: sendMoneyController.selectedContactDisplayName.value,
                                    email: sendMoneyController.selectedContactEmail.value,
                                    amount: double.parse(sendMoneyController.sendMoneyController.value.text.replaceAll(',', '')),
                                    currency: 'USD',
                                  );
                                }
                              }
                            },
                            child: amountField(
                                label: 'youWillSend'.tr,
                                countryCode: sendMoneyController.sendMoneyCountryCode.value,
                                countryCurrency: sendMoneyController.sendMoneyCountryCurrency.value,
                                controller: sendMoneyController.sendMoneyController.value,
                                onTap: () {
                                  openCurrencyPicker().then((value) {
                                    sendMoneyController.sendMoneyCountryCode.value = sendMoneyController.selectedCountryCode.value;
                                    sendMoneyController.sendMoneyCountryCurrency.value = sendMoneyController.selectedCurrency.value;
                                  });
                                },
                                canChangeCurrency: false,
                                onChanged: (value) {
                                  sendMoneyController.recipientAmount.value = double.parse(value.replaceAll(',', '')).toStringAsFixed(2);
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'pleaseEnterAmount'.tr;
                                  }
                                  return null;
                                },
                                node: sendMoneyController.amountNode),
                          )),
                    ),
                    SizedBox(height: 20.0.h),
                    Obx(
                      () => sendMoneyController.includedFeeAmount.value != '0.0'
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 20.0),
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'totalProjectedFees'.tr,
                                      style: interTextStyle.copyWith(fontSize: 15.sp, color: AppColors.textWhiteColor, fontWeight: FontWeight.w500),
                                    ),
                                    TextSpan(
                                      text: sendMoneyController.includedFeeDisplayAmount.value,
                                      style: interTextStyle.copyWith(fontSize: 15.sp, color: Color(0xFF31EEF9), fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                textScaler: const TextScaler.linear(1.1),
                              ),
                            )
                          : const SizedBox(),
                    ),
                    Obx(
                      () => recipientAmountBox(
                        amount: sendMoneyController.selectedFee.value == 'payer'
                            ? sendMoneyController.recipientAmount.value.isEmpty
                                ? '0'
                                : formatTotal(double.parse(sendMoneyController.recipientAmount.value) -
                                    double.parse(sendMoneyController.includedFeeAmount.value))
                            : sendMoneyController.recipientAmount.value.isNotEmpty
                                ? formatTotal(double.parse(sendMoneyController.recipientAmount.value) -
                                    double.parse(sendMoneyController.includedFeeAmount.value))
                                : '0',
                        countryCode: sendMoneyController.sendMoneyCountryCode.value,
                        countryCurrency: sendMoneyController.sendMoneyCountryCurrency.value,
                      ),
                    ),
                    SizedBox(height: 20.0.h),
// -------------------- MEMO SECTION START --------------------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left side: "Memo (optional)" + "i" icon (tooltip)
                        Row(
                          children: [
                            Text(
                              'memo'.tr,
                              style: interTextStyle.copyWith(
                                color: Colors.white,
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 0.w),
                              child: SuperTooltip(
                                popupDirection: TooltipDirection.up,
                                hideTooltipOnBarrierTap: true,
                                toggleOnTap: true,
                                hideTooltipOnTap: true,
                                right: 107.w,
                                left: 30.w,
                                arrowLength: 8.h,
                                arrowTipDistance: 17,
                                showOnTap: true,
                                elevation: 0.0,
                                borderColor: AppColors.whiteColor,
                                borderRadius: 8,
                                showBarrier: true,
                                barrierColor: Colors.transparent,
                                controller: _controller,
                                backgroundColor: AppColors.whiteColor,
                                content: Text(
                                  'memoTooltip'.tr,
                                  softWrap: true,
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF14171F),
                                  ),
                                ),
                                child: SvgPicture.asset(
                                  AppImages.infoCircleIcon,
                                  width: 20,
                                  height: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Right side: character count (e.g. "0/140")
                        Obx(
                          () => Text(
                            '${sendMoneyController.memoLength.value}/140',
                            style: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.0.h),
                    // The actual Memo TextField
                    TextFormField(
                      controller: sendMoneyController.memoController,
                      maxLines: 4,
                      maxLength: 140, // to hard-limit input
                      style: interTextStyle.copyWith(
                        color: Colors.white,
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'memoPlaceHolder'.tr,
                        hintStyle: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                        // Hide the default Flutter counter text, since we show ours in the Obx row
                        counterText: '',
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(
                            color: Color(0xFF364670),
                            width: 2.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(
                            color: AppColors.buttonColor,
                            width: 2.0,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        // Optional double-check to ensure we never exceed 140:
                        if (value.length > 140) {
                          final truncated = value.substring(0, 140);
                          sendMoneyController.memoController.text = truncated;
                          sendMoneyController.memoController.selection = TextSelection.collapsed(offset: truncated.length);
                        }
                      },
                    ),
                    SizedBox(height: 20.0.h),
// -------------------- MEMO SECTION END --------------------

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
                              sendMoneyController.isLoading.value
                                  ? const SizedBox(height: 48.0)
                                  : addAccountTextButton(
                                      onPressed: () {
                                        disposeKeyboard();
                                        if (sendMoneyController.paymentList.isNotEmpty) {
                                          _replacePaymentMethod();
                                        } else {
                                          Get.toNamed('/add-payment-method-view')!.then((value) {
                                            sendMoneyController.getWalletPaymentMethods();
                                          });
                                        }
                                      },
                                    ),
                            ],
                          ),
                          sendMoneyController.isLoading.value
                              ? SinglePaymentMethodViewShimmer()
                              : sendMoneyController.paymentList.isEmpty
                                  ? Text(
                                      'noPaymentMethodAdded'.tr,
                                      style: interTextStyle.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16.0.sp,
                                        color: Colors.white,
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: sendMoneyController.paymentList.length,
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        final paymentMethod = sendMoneyController.paymentList[index];
                                        return Padding(
                                          padding: EdgeInsets.only(bottom: 8.0),
                                          child: paymentMethod.paymentMethodType == 'Card'
                                              ? paymentPayoutMethodUI(
                                                  title: paymentMethod.brand ?? '',
                                                  brand: paymentMethod.brand ?? '',
                                                  lastFour: paymentMethod.lastFour ?? '',
                                                  paymentMethodType: paymentMethod.paymentMethodType ?? '',
                                                  expDate: '${paymentMethod.exp!.month}/${paymentMethod.exp!.year}',
                                                  shouldCallWallet: true,
                                                )
                                              : paymentPayoutMethodUI(
                                                  title: paymentMethod.accountBankName ?? '',
                                                  brand: paymentMethod.brand ?? '',
                                                  lastFour: paymentMethod.lastFour ?? '',
                                                  paymentMethodType: paymentMethod.paymentMethodType ?? '',
                                                  expDate: '',
                                                  isVerified: paymentMethod.verificationStatus ?? '',
                                                  shouldCallWallet: true,
                                                  id: paymentMethod.id!,
                                                  isFrom: 'pay',
                                                ),
                                        );
                                      },
                                    ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )),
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
                        sendMoneyController.getWalletPaymentMethods();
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

  Future<void> openCurrencyPicker() {
    return Get.bottomSheet(
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      isScrollControlled: true,
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          height: kHeight * 0.95,
          decoration: BoxDecoration(
            color: AppColors.surfaceBackground,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'selectCountry'.tr,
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
                    SizedBox(height: 16.0.h),
                    CustomTextFormField(
                      controller: sendMoneyController.countrySearchController.value,
                      prefixIcon: Icon(
                        CupertinoIcons.search,
                        color: Color(0xFF606A74),
                        size: 28.0.h,
                      ),
                      maxLines: 1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: const BorderSide(
                          color: Color(0xFF364670),
                          width: 2.0,
                        ),
                      ),
                      onChanged: (value) {
                        sendMoneyController.searchCountryData.clear();
                        if (value.isNotEmpty) {
                          sendMoneyController.isCountrySearchEnable.value = true;
                        } else {
                          sendMoneyController.isCountrySearchEnable.value = false;
                        }
                        countryCodes.forEach((element) {
                          if (element['name'].toString().toLowerCase().contains(value.toLowerCase()) ||
                              element['currency']['code'].toString().toLowerCase().contains(value.toLowerCase())) {
                            sendMoneyController.searchCountryData.add(
                              CountryModel(
                                flag: element['flag_emoji'],
                                name: element['name'],
                                countryCode: element['iso2_cc'],
                                countryCurrency: element['currency']['code'],
                              ),
                            );
                          }
                        });
                      },
                      hintText: 'searchCountryOrCurrency'.tr,
                      hintStyle: interTextStyle.copyWith(
                        color: Color(0xFF606A74),
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 16.0.h),
                    Expanded(
                      child: Obx(
                        () => sendMoneyController.isCountrySearchEnable.value
                            ? ListView.builder(
                                itemCount: sendMoneyController.searchCountryData.length,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) => Obx(
                                  () => GestureDetector(
                                    onTap: () {
                                      disposeKeyboard();
                                      sendMoneyController.tempSelectedCurrency.value = sendMoneyController.searchCountryData[index].countryCurrency;
                                      sendMoneyController.tempSelectedCountryCode.value = sendMoneyController.searchCountryData[index].countryCode;
                                    },
                                    child: countryBox(
                                      countryCode: sendMoneyController.searchCountryData[index].countryCode,
                                      countryName: sendMoneyController.searchCountryData[index].name,
                                      countryCurrencyCode: sendMoneyController.searchCountryData[index].countryCurrency,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: countryCodes.length,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) => Obx(
                                  () => GestureDetector(
                                    onTap: () {
                                      disposeKeyboard();
                                      sendMoneyController.tempSelectedCurrency.value = countryCodes[index]['currency']['code'];
                                      sendMoneyController.tempSelectedCountryCode.value = countryCodes[index]['iso2_cc'];
                                    },
                                    child: countryBox(
                                      countryCode: countryCodes[index]['iso2_cc'],
                                      countryName: countryCodes[index]['name'],
                                      countryCurrencyCode: countryCodes[index]['currency']['code'],
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  color: AppColors.surfaceBackground,
                  padding: const EdgeInsets.all(20.0),
                  child: Obx(
                    () => CustomButton(
                      buttonLabel: '',
                      borderSide: BorderSide.none,
                      backgroundColor: sendMoneyController.tempSelectedCurrency.value.isEmpty ? AppColors.disableButtonColor : AppColors.buttonColor,
                      child: Center(
                        child: Text(
                          'select'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w700,
                            color: sendMoneyController.tempSelectedCurrency.value.isEmpty ? AppColors.disableFontColor : AppColors.textWhiteColor,
                          ),
                        ),
                      ),
                      onPressed: () {
                        if (sendMoneyController.tempSelectedCountryCode.value.isNotEmpty) {
                          sendMoneyController.selectedCurrency.value = sendMoneyController.tempSelectedCurrency.value;
                          sendMoneyController.selectedCountryCode.value = sendMoneyController.tempSelectedCountryCode.value;
                          Get.back();
                          sendMoneyController.searchCountryData.clear();
                          sendMoneyController.isCountrySearchEnable.value = false;
                          sendMoneyController.countrySearchController.value.clear();
                          sendMoneyController.tempSelectedCurrency.value = '';
                          sendMoneyController.tempSelectedCountryCode.value = '';
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget countryBox({
    required String countryCode,
    required String countryName,
    required String countryCurrencyCode,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 18.0,
      ),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        color: AppColors.disableButtonColor,
        border: sendMoneyController.tempSelectedCountryCode.value == countryCode
            ? const GradientBoxBorder(
                width: 2.0,
                gradient: LinearGradient(
                  stops: [0, 1],
                  begin: Alignment(0.22, -0.7),
                  end: Alignment(0.25, 0.7),
                  colors: [
                    Color(0xFF9821FF),
                    Color(0xFF54BFFF),
                  ],
                ),
              )
            : Border.all(
                color: Colors.transparent,
                width: 2.0,
              ),
      ),
      child: listTile(
        leading: Container(
          padding: EdgeInsets.all(1.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: CountryFlag.fromCountryCode(
            countryCode,
            height: 26.0,
            width: 26.0,
            shape: Circle(),
          ),
        ),
        title: Text(
          countryName,
          style: interTextStyle.copyWith(
            fontSize: 16.0.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Text(
          countryCurrencyCode,
          style: interTextStyle.copyWith(
            fontSize: 16.0.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        spaceLeadingTitle: 12.0,
        spaceTitleSubTitle: 0,
        spaceSubTitleThreeLine: 0,
      ),
    );
  }
}
