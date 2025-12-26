import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/modules/account/controllers/add_bank_account_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../../widgets/custom_text_form_field.dart';

class BankAccountView extends StatefulWidget {
  const BankAccountView({super.key});

  @override
  State<BankAccountView> createState() => _BankAccountViewState();
}

class _BankAccountViewState extends State<BankAccountView> {
  final c = Get.put(AddBankAccountController());

  @override
  void initState() {
    // TODO: implement initState
    FireBaseAnalytics.logEvent(page: 'BankAccountView');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      'addingABankAccount'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.textWhiteColor,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailingWidget: SizedBox(height: 30.w, width: 30.w),
                  ),
                  Form(
                    key: c.formKey.value,
                    child: Expanded(
                      child: Theme(
                        data: keyboardToolbarTheme(context),
                        child: KeyboardActions(
                          tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                          config: c.buildConfig(context),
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
                                      borderRadius: BorderRadius.circular(10.w), // Add border radius if desired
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
                                          child: Icon(
                                            Icons.keyboard_arrow_down_outlined,
                                            size: 30.sp,
                                            color: Colors.white,
                                          ),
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
                                                  c.streetAddress.value.clear();
                                                  c.secondAddressLine.value.clear();
                                                  c.city.value.clear();
                                                  c.state.value.clear();
                                                  c.postalCode.value.clear();
                                                  c.dob.value.clear();
                                                  c.last4Ssn.value.clear();
                                                  c.routingNumber.value.clear();
                                                  c.accountNumber.value.clear();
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
                                                      color: c.isCompany.value == false ? Colors.transparent : const Color(0xFF7437F6),
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      'personal'.tr,
                                                      style: interTextStyle.copyWith(
                                                        fontSize: 16.sp,
                                                        color: c.isCompany.value == false ? Colors.white : const Color(0xFF7437F6),
                                                      ),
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
                                                  c.streetAddress.value.clear();
                                                  c.secondAddressLine.value.clear();
                                                  c.city.value.clear();
                                                  c.state.value.clear();
                                                  c.postalCode.value.clear();
                                                  c.dob.value.clear();
                                                  c.last4Ssn.value.clear();
                                                  c.routingNumber.value.clear();
                                                  c.accountNumber.value.clear();
                                                },
                                                child: Container(
                                                  height: 48.h,
                                                  width: kWidth * 0.45,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: c.isCompany.value == true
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
                                                    // color: Colors.transparent,
                                                    border: Border.all(
                                                      width: 1.w,
                                                      color: c.isCompany.value == true ? Colors.transparent : const Color(0xFF7437F6),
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
                                                      style: interTextStyle.copyWith(
                                                        color: Colors.white,
                                                        fontSize: 16.sp,
                                                        fontWeight: FontWeight.w500,
                                                      ),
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
                                                      style: interTextStyle.copyWith(
                                                        color: Colors.white,
                                                        fontSize: 16.sp,
                                                        fontWeight: FontWeight.w500,
                                                      ),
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
                                                          TextInputFormatter.withFunction(
                                                            (oldValue, newValue) {
                                                              String text = newValue.text;
                                                              if (newValue.text.length == 2 && oldValue.text.length != 3) {
                                                                text += '-';
                                                              }
                                                              return TextEditingValue(
                                                                text: text,
                                                                selection: TextSelection.collapsed(offset: text.length),
                                                              );
                                                            },
                                                          ),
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
                                                            color: Colors.white,
                                                            fontSize: 16.sp,
                                                            fontWeight: FontWeight.w500,
                                                          ),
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
                                                              textStyle: interTextStyle.copyWith(
                                                                color: Colors.white,
                                                                fontSize: 16.sp,
                                                              ),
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
                                                            color: Colors.white,
                                                            fontSize: 16.sp,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(top: 10.h),
                                                          child: SizedBox(
                                                            // height: 46,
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
                                                padding: EdgeInsets.only(top: 21.h, left: 2.w),
                                                child: Text(
                                                  'address'.tr,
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
                                                  controller: c.streetAddress.value,
                                                  hintText: 'streetName'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.streetNameNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterStreetAddress'.tr;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 21.h),
                                                child: CustomTextFormField(
                                                  controller: c.secondAddressLine.value,
                                                  hintText: 'secondAddressLine'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.secondAddressNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  // validator: (value) {
                                                  //   if (value == null || value.isEmpty) {
                                                  //     return 'Please enter Second Address Line';
                                                  //   }
                                                  //   return null;
                                                  // },
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 21.h),
                                                child: CustomTextFormField(
                                                  controller: c.city.value,
                                                  hintText: 'city'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.cityNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterCity'.tr;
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
                                                        'state'.tr,
                                                        style: interTextStyle.copyWith(
                                                          color: Colors.white,
                                                          fontSize: 16.sp,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(top: 10.h, right: 10.w, bottom: 21.h),
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            controller: c.state.value,
                                                            hintText: 'state'.tr,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            focusNode: c.stateNode,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                            validator: (value) {
                                                              if (value == null || value.isEmpty) {
                                                                return 'pleaseEnterState'.tr;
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
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            controller: c.postalCode.value,
                                                            hintText: 'postalCode'.tr,
                                                            keyboardType: TextInputType.number,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            focusNode: c.postalCodeNode,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            textStyle: interTextStyle.copyWith(
                                                              color: Colors.white,
                                                              fontSize: 16.sp,
                                                            ),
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
                                                      ),
                                                    ],
                                                  ),
                                                ],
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
                                                        'dob'.tr,
                                                        style: interTextStyle.copyWith(
                                                          color: Colors.white,
                                                          fontSize: 16.sp,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(
                                                          top: 10.h,
                                                          right: 10.w,
                                                        ),
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            keyboardType: TextInputType.number,
                                                            controller: c.dob.value,
                                                            hintText: 'mm/d/yyyy'.tr,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            focusNode: c.dobNode,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            inputFormatters: [
                                                              LengthLimitingTextInputFormatter(10),
                                                              FilteringTextInputFormatter.allow(RegExp(r'^[0-9/]*$')),
                                                              TextInputFormatter.withFunction((oldValue, newValue) {
                                                                String text = newValue.text;
                                                                if (newValue.text.length == 2 && oldValue.text.length != 3) {
                                                                  text += '/';
                                                                }
                                                                if (newValue.text.length == 5 && oldValue.text.length != 6) {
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
                                                                return 'pleaseEnterDOB'.tr;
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
                                                          'last4SSN'.tr,
                                                          style: interTextStyle.copyWith(
                                                              color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.only(top: 10.h, bottom: 10.h),
                                                        child: SizedBox(
                                                          width: kWidth * 0.4,
                                                          child: CustomTextFormField(
                                                            controller: c.last4Ssn.value,
                                                            hintText: 'last4SSN'.tr,
                                                            keyboardType: TextInputType.number,
                                                            hintStyle: interTextStyle.copyWith(
                                                              color: const Color(0xFF64748F),
                                                              fontSize: 15.sp,
                                                            ),
                                                            maxLines: 1,
                                                            focusNode: c.ssnNode,
                                                            obscureText: true,
                                                            errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                            errorBorder: errorBorder,
                                                            focusedErrorBorder: focusedErrorBorder,
                                                            border: border,
                                                            textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter.digitsOnly,
                                                              LengthLimitingTextInputFormatter(4),
                                                            ],
                                                            validator: (value) {
                                                              if (value == null || value.isEmpty) {
                                                                return 'pleaseEnterLast4SSN'.tr;
                                                              }
                                                              if (value.length != 4) {
                                                                return 'last4SSNMustBe4Digits'.tr;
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
                                                padding: EdgeInsets.only(top: 10.h, left: 2.w),
                                                child: Text(
                                                  'routingNumber'.tr,
                                                  style: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top: 10.h,
                                                ),
                                                child: CustomTextFormField(
                                                  controller: c.routingNumber.value,
                                                  hintText: 'routingNumber'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  keyboardType: TextInputType.number,
                                                  focusNode: c.routingNumberNode,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterRoutingNumber'.tr;
                                                    }
                                                    return null;
                                                  },
                                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: 10.h, left: 2.w),
                                                child: Text(
                                                  'accountNumber'.tr,
                                                  style: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: 10.h, bottom: 21.h),
                                                child: CustomTextFormField(
                                                  controller: c.accountNumber.value,
                                                  hintText: 'accountNumber'.tr,
                                                  hintStyle: interTextStyle.copyWith(
                                                    color: const Color(0xFF64748F),
                                                    fontSize: 15.sp,
                                                  ),
                                                  focusNode: c.accountNumberNode,
                                                  keyboardType: TextInputType.number,
                                                  errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                                                  errorBorder: errorBorder,
                                                  focusedErrorBorder: focusedErrorBorder,
                                                  border: border,
                                                  textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                                                  validator: (value) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'pleaseEnterAccountNumber'.tr;
                                                    }
                                                    return null;
                                                  },
                                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 30.h),
                                                child: Row(
                                                  children: [
                                                    Checkbox(
                                                      value: /*check*/ c.isTermsAccepted.value,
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
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      c.generateBankAccountToken(context);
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
                              : [
                                  Colors.grey.shade600,
                                  Colors.grey.shade600,
                                ],
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(14.w)),
                      ),
                      child: Center(
                        child: c.isLoading.value == true
                            ? const CircularProgressIndicator()
                            : Text(
                                'saveBankAccount'.tr,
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
