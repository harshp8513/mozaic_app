import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/modules/account/controllers/debitcard_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../../widgets/custom_cardnumberinputformatter.dart';
import '../../../widgets/custom_text_form_field.dart';

class DebitCardView extends StatefulWidget {
  const DebitCardView({super.key});

  @override
  State<DebitCardView> createState() => _DebitCardViewState();
}

class _DebitCardViewState extends State<DebitCardView> {

  @override
  void initState() {
    // TODO: implement initState
    FireBaseAnalytics.logEvent(page: 'DebitCardView');
    super.initState();
  }

  final c = Get.put(DebitCardController());

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    List<KeyboardActionsItem> companyFields =
        c.isCompany.isTrue ? [KeyboardActionsItem(focusNode: c.companyNameNode), KeyboardActionsItem(focusNode: c.companyEinNode)] : [];
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          ...companyFields,
          KeyboardActionsItem(
            focusNode: c.firstNameNode,
          ),
          KeyboardActionsItem(
            focusNode: c.lastNameNode,
          ),
          KeyboardActionsItem(
            focusNode: c.cardNumberNode,
          ),
          KeyboardActionsItem(
            focusNode: c.expNode,
          ),
          KeyboardActionsItem(
            focusNode: c.cvvNode,
          ),
          KeyboardActionsItem(
            focusNode: c.postalCodeNode,
          ),
        ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          SafeArea(
            child: Obx(
              () => Column(
                children: [
                  CustomAppBar(
                      isLeadingWidget: true,
                      isMiddleWidget: true,
                      isTrailingWidget: true,
                      padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h, top: 10.h),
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
                        'addingACard'.tr,
                        style: interTextStyle.copyWith(color: AppColors.textWhiteColor, fontSize: 20.sp, fontWeight: FontWeight.w600),
                      ),
                      trailingWidget: SizedBox(height: 30.w, width: 30.w)),
                  Form(
                    key: c.formKey.value,
                    child: Expanded(
                      child: Theme(
                        data: keyboardToolbarTheme(context),
                        child: KeyboardActions(
                          tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                          config: _buildConfig(context),
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 22.h, left: 22.w),
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: Text(
                                    'country'.tr,
                                    style: interTextStyle.copyWith(
                                      fontSize: 16.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  openCountryPicker(context, (country) {
                                    c.onCountrySelected(country);
                                  });
                                },
                                child: Obx(
                                  () => Container(
                                    height: 52.h,
                                    margin: EdgeInsets.only(top: 20.h),
                                    width: kWidth * 0.9,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey,
                                        width: 1.0.w,
                                      ),
                                      borderRadius: BorderRadius.circular(10.w),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 16.0.w),
                                            child: Text(
                                              c.selectedCountry.value,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                              maxLines: 1,
                                              style: interTextStyle.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w400),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(right: 16.0.w),
                                          child: Icon(Icons.keyboard_arrow_down_outlined, size: 30.sp, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              c.selectedCountry.value != 'selectCountry'.tr
                                  ? Column(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(top: 32.h),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  c.isCompany.value = false;
                                                  c.companyName.value.clear();
                                                  c.companyEin.value.clear();
                                                  c.firstName.value.clear();
                                                  c.lastName.value.clear();
                                                  c.cardNumber.value.clear();
                                                  c.exp.value.clear();
                                                  c.cvv.value.clear();
                                                  c.postalCode.value.clear();
                                                },
                                                child: Container(
                                                  height: 48.h,
                                                  width: kWidth * 0.45,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: c.isCompany.value == false
                                                          ? [
                                                              Color(0xFF2ACEFA),
                                                              Color(0xFF7437F6), /*Color(0xFFFFFFFF)*/
                                                            ]
                                                          : [
                                                              Colors.transparent,
                                                              Colors.transparent,
                                                            ],
                                                    ),
                                                    borderRadius: const BorderRadius.all(Radius.circular(50)),
                                                    border: Border.all(
                                                      width: 1.w,
                                                      color: c.isCompany.value == false ? Colors.transparent : Color(0xFF7437F6),
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      'personal'.tr,
                                                      style: interTextStyle.copyWith(
                                                          fontSize: 16.sp,
                                                          color: c.isCompany.value == false ? Colors.white : const Color(0xFF7437F6)),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  if (!c.isCompany.value) {
                                                    c.isCompany.value = true;
                                                  }
                                                  c.companyName.value.clear();
                                                  c.companyEin.value.clear();
                                                  c.firstName.value.clear();
                                                  c.lastName.value.clear();
                                                  c.cardNumber.value.clear();
                                                  c.exp.value.clear();
                                                  c.cvv.value.clear();
                                                  c.postalCode.value.clear();
                                                },
                                                child: Container(
                                                  height: 48.h,
                                                  width: kWidth * 0.45,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: c.isCompany.value == true
                                                          ? [
                                                              Color(0xFF2ACEFA),
                                                              Color(0xFF7437F6),
                                                            ]
                                                          : [
                                                              Colors.transparent,
                                                              Colors.transparent,
                                                            ],
                                                    ),
                                                    borderRadius: const BorderRadius.all(Radius.circular(50)),
                                                    border: Border.all(
                                                      width: 1.w,
                                                      color: c.isCompany.value == true ? Colors.transparent : Color(0xFF7437F6),
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      'company'.tr,
                                                      style: interTextStyle.copyWith(
                                                        fontSize: 16.sp,
                                                        color: c.isCompany.value == true ? Colors.white : const Color(0xFF8B37F8),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          margin: EdgeInsets.only(top: 42.h, left: 24.w, right: 24.w),
                                          child: Wrap(
                                            children: [
                                              c.isCompany.value
                                                  ? Text(
                                                      'companyName'.tr,
                                                      style:
                                                          interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                    )
                                                  : const SizedBox.shrink(),
                                              c.isCompany.value
                                                  ? Padding(
                                                      padding: EdgeInsets.only(bottom: 25.h, top: 10.h),
                                                      child: CustomTextFormField(
                                                        controller: c.companyName.value,
                                                        hintText: 'companyName'.tr,
                                                        hintStyle: interTextStyle.copyWith(
                                                          color: const Color(0xFF64748F),
                                                          fontSize: 15.sp,
                                                        ),
                                                        focusNode: c.companyNameNode,
                                                        errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                        errorBorder: errorBorder,
                                                        focusedErrorBorder: focusedErrorBorder,
                                                        border: border,
                                                        textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                        validator: (value) {
                                                          if (value == null || value.isEmpty) {
                                                            return 'pleaseEnterCompanyName'.tr;
                                                          }
                                                          return null;
                                                        },
                                                      ),
                                                    )
                                                  : const SizedBox.shrink(),
                                              c.isCompany.value
                                                  ? Text(
                                                      'companyEIN'.tr,
                                                      style:
                                                          interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                    )
                                                  : const SizedBox.shrink(),
                                              c.isCompany.value
                                                  ? Padding(
                                                      padding: EdgeInsets.only(bottom: 26.h, top: 10.h),
                                                      child: CustomTextFormField(
                                                        controller: c.companyEin.value,
                                                        hintText: 'companyEIN'.tr,
                                                        keyboardType: TextInputType.number,
                                                        hintStyle: interTextStyle.copyWith(
                                                          color: const Color(0xFF64748F),
                                                          fontSize: 15.sp,
                                                        ),
                                                        focusNode: c.companyEinNode,
                                                        errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                        errorBorder: errorBorder,
                                                        focusedErrorBorder: focusedErrorBorder,
                                                        border: border,
                                                        textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                        validator: (value) {
                                                          if (value == null || value.isEmpty) {
                                                            return 'pleaseEnterCompanyEIN'.tr;
                                                          }
                                                          return null;
                                                        },
                                                        inputFormatters: [
                                                          LengthLimitingTextInputFormatter(10),
                                                          FilteringTextInputFormatter.allow(RegExp(r'^[0-9\-]*')),
                                                          TextInputFormatter.withFunction((oldValue, newValue) {
                                                            String text = newValue.text;
                                                            if (newValue.text.length == 2 && oldValue.text.length != 3) {
                                                              text += '-';
                                                            }
                                                            return TextEditingValue(
                                                              text: text,
                                                              selection: TextSelection.collapsed(offset: text.length),
                                                            );
                                                          })
                                                        ],
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              c.isCompany.value
                                                  ? Divider(
                                                      color: const Color(0xFFEFEFEF),
                                                      thickness: 1.w,
                                                    )
                                                  : const SizedBox.shrink(),
                                              Padding(
                                                padding: EdgeInsets.only(top: c.isCompany.value ? 34.h : 0),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'firstName'.tr,
                                                          style: interTextStyle.copyWith(
                                                              color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 10.h),
                                                          child: SizedBox(
                                                            width: kWidth * 0.4,
                                                            child: CustomTextFormField(
                                                              controller: c.firstName.value,
                                                              hintText: 'firstName'.tr,
                                                              hintStyle: interTextStyle.copyWith(
                                                                color: const Color(0xFF64748F),
                                                                fontSize: 15.sp,
                                                              ),
                                                              focusNode: c.firstNameNode,
                                                              errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                              errorBorder: errorBorder,
                                                              focusedErrorBorder: focusedErrorBorder,
                                                              border: border,
                                                              textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                              validator: (value) {
                                                                if (value == null || value.isEmpty) {
                                                                  return 'pleaseEnterFirstName'.tr;
                                                                }
                                                                return null;
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'lastName'.tr,
                                                          style: interTextStyle.copyWith(
                                                              color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 10.h),
                                                          child: SizedBox(
                                                            width: kWidth * 0.4,
                                                            child: CustomTextFormField(
                                                              controller: c.lastName.value,
                                                              hintText: 'lastName'.tr,
                                                              hintStyle: interTextStyle.copyWith(
                                                                color: const Color(0xFF64748F),
                                                                fontSize: 15.sp,
                                                              ),
                                                              focusNode: c.lastNameNode,
                                                              errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                              errorBorder: errorBorder,
                                                              focusedErrorBorder: focusedErrorBorder,
                                                              border: border,
                                                              textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                              validator: (value) {
                                                                if (value == null || value.isEmpty) {
                                                                  return 'pleaseEnterLastName'.tr;
                                                                }
                                                                return null;
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top: 12.h,
                                                ),
                                                child: Text(
                                                  'cardNumber'.tr,
                                                  style: interTextStyle.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: 10.h, bottom: 14.h),
                                                child: CustomTextFormField(
                                                  keyboardType: TextInputType.number,
                                                  controller: c.cardNumber.value,
                                                  hintText: 'cardNumber'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.cardNumberNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter.digitsOnly,
                                                    LengthLimitingTextInputFormatter(16),
                                                    CardNumberInputFormatter(),
                                                  ],
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterCardNumber'.tr;
                                                    }
                                                    if (value.length < 20) {
                                                      return 'cardNumberMustBe16Digits'.tr;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ),
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      Text(
                                                        'exp'.tr,
                                                        style: interTextStyle.copyWith(
                                                            color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(
                                                          top: 10.h,
                                                          right: 10.w,
                                                          bottom: 14.h,
                                                        ),
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            keyboardType: TextInputType.number,
                                                            controller: c.exp.value,
                                                            hintText: 'mm/yy'.tr,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            focusNode: c.expNode,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            inputFormatters: [
                                                              LengthLimitingTextInputFormatter(5),
                                                              FilteringTextInputFormatter.allow(RegExp(r'^[0-9/]*$')),
                                                              TextInputFormatter.withFunction((oldValue, newValue) {
                                                                String text = newValue.text;
                                                                if (newValue.text.length == 2 && oldValue.text.length != 3) {
                                                                  text += '/';
                                                                }
                                                                return TextEditingValue(
                                                                  text: text,
                                                                  selection: TextSelection.collapsed(offset: text.length),
                                                                );
                                                              })
                                                            ],
                                                            textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                            validator: (value) {
                                                              if (value == null || value.isEmpty) {
                                                                return 'pleaseEnterEXP'.tr;
                                                              }
                                                              return null;
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Padding(
                                                        padding: EdgeInsets.only(left: 10.w),
                                                        child: Text(
                                                          'cvv'.tr,
                                                          style: interTextStyle.copyWith(
                                                              color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(top: 10.h, bottom: 14.h),
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            keyboardType: TextInputType.number,
                                                            controller: c.cvv.value,
                                                            hintText: 'cvv'.tr,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            focusNode: c.cvvNode,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter.digitsOnly,
                                                              LengthLimitingTextInputFormatter(3),
                                                            ],
                                                            validator: (value) {
                                                              if (value == null || value.isEmpty) {
                                                                return 'pleaseEnterCVV'.tr;
                                                              }
                                                              if (value.length != 3) {
                                                                return 'cvvMustBe3Digits'.tr;
                                                              }
                                                              return null;
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top: 10.h,
                                                ),
                                                child: Text(
                                                  'postalCode'.tr,
                                                  style: interTextStyle.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 16.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: 10.h, bottom: 21.h),
                                                child: CustomTextFormField(
                                                  keyboardType: TextInputType.number,
                                                  controller: c.postalCode.value,
                                                  hintText: 'postalCode'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.postalCodeNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterPostalCode'.tr;
                                                    } else if (isOnly0s(value.trim())) {
                                                      return 'pleaseEnterValidPostalcode'.tr;
                                                    }
                                                    return null;
                                                  },
                                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 68.h),
                                                child: Row(
                                                  children: [
                                                    Checkbox(
                                                      value: c.isTermsAccepted.value,
                                                      onChanged: (value) {
                                                        c.isTermsAccepted.value = !c.isTermsAccepted.value;
                                                      },
                                                    ),
                                                    Expanded(
                                                      child: RichText(
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: 'iAgreeToThe'.tr,
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 16.sp,
                                                                color: Colors.white,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text: 'jammberPolicy'.tr,
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 16.sp,
                                                                color: const Color(0xFF8B37F8),
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text: 'weWill'.tr,
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 16.sp,
                                                                color: Colors.white,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              recognizer: TapGestureRecognizer()..onTap = () {},
                                                              text: '', // Added newline character
                                                              style: interTextStyle.copyWith(
                                                                decoration: TextDecoration.underline,
                                                                fontSize: 16.sp,
                                                                fontWeight: FontWeight.bold,
                                                                color: Colors.white,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text: 'neverShareOrUseYourInformation'.tr,
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 16.sp,
                                                                color: Colors.white,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        textScaler: const TextScaler.linear(1.1),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      c.generateDebitCardToken(context);
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                          top: 12.h,
                          left: 24.w,
                          right: 24.w,
                          bottom: !FocusScope.of(context).hasPrimaryFocus || !FocusScope.of(context).hasFocus
                              ? MediaQuery.of(context).viewInsets.bottom + 55
                              : 14.0),
                      height: 48.h,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: c.selectedCountry.value != 'selectCountry'.tr
                              ? [
                                  Color(0xFF42E9FF),
                                  Color(0xFF9025FC),
                                ]
                              : [Colors.grey.shade600, Colors.grey.shade600],
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(14.w)),
                      ),
                      child: Center(
                        child: c.isLoading.value == true
                            ? const CircularProgressIndicator()
                            : Text(
                                'saveCard'.tr,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
