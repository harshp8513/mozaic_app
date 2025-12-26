import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/modules/identification_flow/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class IdentificationNameView extends StatefulWidget {
  const IdentificationNameView({super.key});

  @override
  State<IdentificationNameView> createState() => IdentificationNameViewState();
}

class IdentificationNameViewState extends State<IdentificationNameView> {
  final c = Get.put(IdentificationController());

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: c.selectedType.value == 'business'
            ? [
                KeyboardActionsItem(
                  focusNode: c.firstNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.lastNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.emailNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.jobTitleNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.dobNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.streetAddressNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.secondAddressNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.cityNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.zipCodeNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.phoneNumberNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.ssnNumberNode,
                ),
              ]
            : [
                KeyboardActionsItem(
                  focusNode: c.firstNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.lastNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.dobNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.phoneNumberNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.ssnNumberNode,
                ),
              ]);
  }

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'IdentificationInformationView');
  }

  Widget personalView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        selectedTypeToggle(
          icon: c.selectedIcon.value,
          type: c.selectedType.value.tr,
        ),
        SizedBox(height: 4.0.h),
        identificationFlowHeadings(text: 'personalDetails'.tr),
        SizedBox(height: 27.0.h),
        Form(
          key: c.identificationNameKey,
          child: Expanded(
            child: Theme(
              data: keyboardToolbarTheme(context),
              child: KeyboardActions(
                tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                config: _buildConfig(context),
                child: Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: 
                    Column(
                      children: [
                        CustomTextFormField(
                          controller: c.firstNameController.value,
                          labelText: 'firstName'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          focusNode: c.firstNameNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterFirstName'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.lastNameController.value,
                          focusNode: c.lastNameNode,
                          labelText: 'lastName'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterLastName'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.dobController.value,
                          labelText: 'DOB'.tr, // + ' (' + 'mm/d/yyyy'.tr + ')',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          prefixIcon: InkWell(
                              onTap: () async {
                                c.pickedDate = await showDatePicker(
                                        context: context,
                                        initialDate: c.pickedDate,
                                        firstDate: DateTime.now().subtract(
                                            Duration(
                                                days:
                                                    GlobalConstant.daysInYear *
                                                        GlobalConstant
                                                            .maxAgeAllowed)),
                                        lastDate: DateTime.now()) ??
                                    DateTime.now();
                                c.dobController.value.text =
                                    c.pickedDate.format('MM/dd/yyyy');
                              },
                              child: Container(
                                width: 50.0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      AppImages.calendar,
                                      height: 24.w,
                                      width: 24.w,
                                      color: AppColors.secondaryTextColor,
                                    ),
                                  ],
                                ),
                              )),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^[0-9\/]*$')),
                            TextInputFormatter.withFunction(
                                (oldValue, newValue) {
                              String text = newValue.text;
                              if (newValue.text.length == 2 &&
                                  oldValue.text.length != 3) {
                                text += '/';
                              }
                              if (newValue.text.length == 5 &&
                                  oldValue.text.length != 6) {
                                text += '/';
                              }
                              return TextEditingValue(
                                text: text,
                                selection: TextSelection.collapsed(
                                    offset: text.length),
                              );
                            })
                          ],
                          focusNode: c.dobNode,
                          keyboardType: TextInputType.number,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            return isDobValid(value);
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        Obx(
                          () => CustomTextFormField(
                            prefixIcon: Container(
                              width: 100.w,
                              color: Colors.transparent,
                              padding: EdgeInsets.only(left: 10.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(c.country.value.flagEmoji,
                                      style: interTextStyle.copyWith(
                                          fontSize: 28.sp)),
                                  Container(
                                      height: 24,
                                      width: 1.w,
                                      color: Color(0xFF364670)),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        bottom: 2.h, left: 3.w, right: 3.w),
                                    child: Text('+${c.country.value.phoneCode}',
                                        style: interTextStyle.copyWith(
                                            fontSize: 16.sp)),
                                  )
                                ],
                              ),
                            ),
                            controller: c.phoneNumberController.value,
                            focusNode: c.phoneNumberNode,
                            labelStyle: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            errorStyle:
                                errorTextStyle.copyWith(fontSize: 14.sp),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            border: border,
                            textStyle: interTextStyle.copyWith(
                                color: Colors.white, fontSize: 16.sp),
                            textCapitalization: TextCapitalization.none,
                            labelText: 'phoneNumber'.tr,
                            keyboardType: TextInputType.number,
                            maxLines: 1,
                            inputFormatters: [
                              PhoneInputFormatter(
                                allowEndlessPhone: false,
                                defaultCountryCode: c.country.value.countryCode,
                              )
                            ],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'pleaseEnterPhoneNumber'.tr;
                              }
                              if (isPhoneValid(value,
                                      defaultCountryCode:
                                          c.country.value.countryCode,
                                      allowEndlessPhone: false) ==
                                  false) {
                                return 'pleaseEnterValidPhoneNumber'.tr;
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        c.selectedType.value == 'individual'
                            ? CustomTextFormField(
                                contentPadding: EdgeInsets.only(left: 10),
                                controller: c.ssnNumberController.value,
                                textInputAction: TextInputAction.done,
                                labelText: 'fullSSN'.tr,
                                // labelText: 'last4SSN'.tr,
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                keyboardType: TextInputType.number,
                                maxLines: 1,
                                focusNode: c.ssnNumberNode,
                                obscureText: true,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 14.sp),
                                errorBorder: errorBorder,
                                focusedErrorBorder: focusedErrorBorder,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(9),
                                  // LengthLimitingTextInputFormatter(4),
                                ],
                                border: border,
                                textStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    // return 'pleaseEnterLast4SSN'.tr;
                                    return 'pleaseEnterFullSSN'.tr;
                                  } else if (value.length <= 8 ||
                                      value.length > 9) {
                                    return 'pleaseEnterValidFullSSN'.tr;
                                  }
                                  // else if (value.length <= 3) {
                                  //   return 'last4SSNMustBe4Digits'.tr;
                                  // }
                                  return null;
                                },
                              )
                            : SizedBox(),
                      ],
                    )),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget businessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        selectedTypeToggle(
          icon: c.selectedIcon.value,
          type: c.selectedType.value.tr,
        ),
        SizedBox(height: 4.0.h),
        identificationFlowHeadings(text: 'representativeDetails'.tr),
        SizedBox(height: 27.0.h),
        Form(
          key: c.identificationNameKey,
          child: Expanded(
            child: Theme(
              data: keyboardToolbarTheme(context),
              child: KeyboardActions(
                tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                bottomAvoiderScrollPhysics: BouncingScrollPhysics(),
                config: _buildConfig(context),
                child: Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextFormField(
                          controller: c.firstNameController.value,
                          labelText: 'legalFirstName'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          focusNode: c.firstNameNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterLegalFirstName'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.lastNameController.value,
                          focusNode: c.lastNameNode,
                          labelText: 'legalLastName'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterLegalLastName'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 9.0.h),
                        Text(
                          'enterYourNameExactlyAsItIs'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.emailController.value,
                          focusNode: c.emailNode,
                          labelText: 'email'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          keyboardType: TextInputType.emailAddress,
                          textCapitalization: TextCapitalization.none,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterEmail'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.jobTitleController.value,
                          focusNode: c.jobTitleNode,
                          labelText: 'jobTitle'.tr + '*',
                          // labelText: 'jobTitle'.tr + ' ' + 'optional'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterJobTitle'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.dobController.value,
                          labelText: 'DOB'.tr + '*', // + 'mm/d/yyyy'.tr + ')',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          prefixIcon: InkWell(
                              onTap: () async {
                                c.pickedDate = await showDatePicker(
                                        context: context,
                                        initialDate: c.pickedDate,
                                        firstDate: DateTime.now().subtract(
                                            Duration(
                                                days:
                                                    GlobalConstant.daysInYear *
                                                        GlobalConstant
                                                            .maxAgeAllowed)),
                                        lastDate: DateTime.now()) ??
                                    DateTime.now();
                                c.dobController.value.text =
                                    c.pickedDate.format('MM/dd/yyyy');
                              },
                              child: Container(
                                width: 50.0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      AppImages.calendar,
                                      height: 24.w,
                                      width: 24.w,
                                      color: AppColors.secondaryTextColor,
                                    ),
                                  ],
                                ),
                              )),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^[0-9\/]*$')),
                            TextInputFormatter.withFunction(
                                (oldValue, newValue) {
                              String text = newValue.text;
                              if (newValue.text.length == 2 &&
                                  oldValue.text.length != 3) {
                                text += '/';
                              }
                              if (newValue.text.length == 5 &&
                                  oldValue.text.length != 6) {
                                text += '/';
                              }
                              return TextEditingValue(
                                text: text,
                                selection: TextSelection.collapsed(
                                    offset: text.length),
                              );
                            })
                          ],
                          focusNode: c.dobNode,
                          keyboardType: TextInputType.number,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            return isDobValid(value);
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.streetAddressController.value,
                          labelText: 'streetAddress'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.streetAddressNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterStreetAddress'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 9.0.h),
                        Text('mustBeUSAddress'.tr,
                            textAlign: TextAlign.left,
                            style: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 12.sp,
                            )),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.secondAddressController.value,
                          labelText: 'addressLine2Optional'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.secondAddressNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.cityController.value,
                          labelText: 'city'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusNode: c.cityNode,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          maxLines: 1,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterCity'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15.0.h),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextFormField(
                                controller: c.stateController.value,
                                labelText: 'state'.tr + '*',
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                hintStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                onTap: () {
                                  stateBottomSheet();
                                },
                                readOnly: true,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 14.sp),
                                errorBorder: errorBorder,
                                focusNode: c.stateNode,
                                focusedErrorBorder: focusedErrorBorder,
                                border: border,
                                maxLines: 1,
                                textStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'pleaseEnterState'.tr;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 12.0.w),
                            Expanded(
                              child: CustomTextFormField(
                                controller: c.zipCodeController.value,
                                labelText: 'zipCode'.tr + '*',
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                hintStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                keyboardType: TextInputType.number,
                                focusNode: c.zipCodeNode,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 14.sp),
                                errorBorder: errorBorder,
                                focusedErrorBorder: focusedErrorBorder,
                                border: border,
                                maxLines: 1,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                textStyle: interTextStyle.copyWith(
                                    color: Colors.white, fontSize: 16.sp),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'pleaseEnterZipCode'.tr;
                                  } else if (isOnly0s(value.trim())) {
                                    return 'pleaseEnterValidZipcode'.tr;
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15.0.h),
                        Obx(
                          () => CustomTextFormField(
                            prefixIcon: Container(
                              width: 100.w,
                              color: Colors.transparent,
                              padding: EdgeInsets.only(left: 10.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(c.country.value.flagEmoji,
                                      style: interTextStyle.copyWith(
                                          fontSize: 28.sp)),
                                  Container(
                                      height: 24,
                                      width: 1.w,
                                      color: Color(0xFF364670)),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        bottom: 2.h, left: 3.w, right: 3.w),
                                    child: Text('+${c.country.value.phoneCode}',
                                        style: interTextStyle.copyWith(
                                            fontSize: 16.sp)),
                                  )
                                ],
                              ),
                            ),
                            controller: c.phoneNumberController.value,
                            focusNode: c.phoneNumberNode,
                            labelStyle: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            errorStyle:
                                errorTextStyle.copyWith(fontSize: 14.sp),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            border: border,
                            maxLines: 1,
                            textStyle: interTextStyle.copyWith(
                                color: Colors.white, fontSize: 16.sp),
                            textCapitalization: TextCapitalization.none,
                            labelText: 'phoneNumber'.tr + '*',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              PhoneInputFormatter(
                                allowEndlessPhone: false,
                                defaultCountryCode: c.country.value.countryCode,
                              )
                            ],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'pleaseEnterPhoneNumber'.tr;
                              }
                              if (isPhoneValid(value.trim(),
                                      defaultCountryCode:
                                          c.country.value.countryCode,
                                      allowEndlessPhone: false) ==
                                  false) {
                                return 'pleaseEnterValidPhoneNumber'.tr;
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          contentPadding: EdgeInsets.only(left: 10),
                          controller: c.ssnNumberController.value,
                          labelText: 'fullSSN'.tr + '*',
                          // labelText: 'last4SSN'.tr + '*',
                          textInputAction: TextInputAction.done,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          keyboardType: TextInputType.number,
                          maxLines: 1,
                          focusNode: c.ssnNumberNode,
                          obscureText: true,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                            // LengthLimitingTextInputFormatter(4),
                          ],
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              // return 'pleaseEnterLast4SSN'.tr;
                              return 'pleaseEnterFullSSN'.tr;
                            } else if (value.length <= 8 || value.length > 9) {
                              return 'pleaseEnterValidFullSSN'.tr;
                            }
                            // else if (value.length <= 3) {
                            //   return 'last4SSNMustBe4Digits'.tr;
                            // }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.0.h)
                      ],
                    )),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: c.selectedType.value == 'individual'
          ? personalView()
          : businessView(),
    );
  }

  Future<void> stateBottomSheet() {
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
          height: kHeight * 0.9,
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.0),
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
                    'selectState'.tr,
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
              SizedBox(height: 28.0.h),
              CustomTextFormField(
                autocorrect: false,
                controller: c.stateSearchController.value,
                prefixIcon: Icon(
                  CupertinoIcons.search,
                  color: Color(0xFF747C91),
                  size: 28.0.h,
                ),
                maxLines: 1,
                onChanged: (value) {
                  c.searchStateData.clear();
                  if (value.isNotEmpty) {
                    c.isStateSearch.value = true;
                  } else {
                    c.isStateSearch.value = false;
                  }
                  c.stateAsCityData.forEach((element) {
                    if (element.name
                        .toString()
                        .toLowerCase()
                        .contains(value.toLowerCase())) {
                      c.searchStateData.add(element);
                    }
                  });
                },
                hintText: 'search'.tr,
                hintStyle: interTextStyle.copyWith(
                  color: Color(0xFF747C91),
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 16.0.h),
              Expanded(
                child: Obx(
                  () => c.isStateSearch.value
                      ? c.searchStateData.isNotEmpty
                          ? ListView.separated(
                              itemCount: c.searchStateData.length,
                              separatorBuilder: (context, index) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6.0),
                                child: Divider(
                                  thickness: 1.0,
                                  color: Color(0xFF364670),
                                ),
                              ),
                              itemBuilder: (context, index) => Obx(
                                () => InkWell(
                                  onTap: () {
                                    c.stateController.value.text =
                                        c.searchStateData[index].name;
                                    Get.back();
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        c.searchStateData[index].name,
                                        style: interTextStyle.copyWith(
                                          color: AppColors.appWhiteColor,
                                          fontSize: 16.0.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                'stateNotFound'.tr,
                                style: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20.0.sp,
                                ),
                              ),
                            )
                      : c.stateAsCityData.isNotEmpty
                          ? ListView.separated(
                              itemCount: c.stateAsCityData.length,
                              separatorBuilder: (context, index) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6.0),
                                child: Divider(
                                  thickness: 1.0,
                                  color: Color(0xFF364670),
                                ),
                              ),
                              itemBuilder: (context, index) => InkWell(
                                onTap: () {
                                  c.stateController.value.text =
                                      c.stateAsCityData[index].name;
                                  Get.back();
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      c.stateAsCityData[index].name,
                                      style: interTextStyle.copyWith(
                                        color: AppColors.appWhiteColor,
                                        fontSize: 16.0.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                'stateNotFound'.tr,
                                style: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20.0.sp,
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((value) {
      if (c.isStateSearch.value) {
        c.stateSearchController.value.clear();
        c.isStateSearch.value = false;
      }
      c.searchStateData.clear();
    });
  }
}
