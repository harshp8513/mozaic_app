import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/formatters/phone_input_formatter.dart';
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

class IdentificationAddressView extends StatefulWidget {
  const IdentificationAddressView({super.key});

  @override
  State<IdentificationAddressView> createState() =>
      IdentificationAddressViewState();
}

class IdentificationAddressViewState extends State<IdentificationAddressView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'IdentificationAddressView');
  }

  final c = Get.put(IdentificationController());

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: c.selectedType.value != 'individual'
            ? [
                KeyboardActionsItem(
                  focusNode: c.legalBusinessNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.employerIdentificationNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessNameNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessStreetAddressNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessSecondAddressNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessCityNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessZipCodeNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessPhoneNoNode,
                ),
                KeyboardActionsItem(
                  focusNode: c.businessWebsiteNode,
                ),
              ]
            : [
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
              ]);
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
        identificationFlowHeadings(text: 'address'.tr),
        SizedBox(height: 27.0.h),
        Form(
          key: c.identificationAddressKey,
          child: Expanded(
            child: Theme(
              data: keyboardToolbarTheme(context),
              child: KeyboardActions(
                tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                config: _buildConfig(context),
                child: Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: Column(
                      children: [
                        CustomTextFormField(
                          controller: c.streetAddressController.value,
                          labelText: 'streetAddress'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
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
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.secondAddressController.value,
                          labelText: 'addressLine2Optional'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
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
                          labelText: 'city'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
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
                                labelText: 'state'.tr,
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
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
                                labelText: 'zipCode'.tr,
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                hintStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                textInputAction: TextInputAction.done,
                                keyboardType: TextInputType.number,
                                focusNode: c.zipCodeNode,
                                errorStyle:
                                    errorTextStyle.copyWith(fontSize: 14.sp),
                                errorBorder: errorBorder,
                                focusedErrorBorder: focusedErrorBorder,
                                border: border,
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
        identificationFlowHeadings(text: 'enterBusinessDetails'.tr),
        SizedBox(height: 27.0.h),
        Form(
          key: c.identificationAddressKey,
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
                        //legalBusinessNameController
                        CustomTextFormField(
                          controller: c.legalBusinessNameController.value,
                          labelText: 'legalBusinessName'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: AppColors.placeholderColor,
                            fontSize: 15.sp,
                          ),
                          maxLines: 1,
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          focusNode: c.legalBusinessNameNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterLegalBusinessName'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 9.0.h),
                        Text(
                          'legalBusinessNote'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.employerIdentificationController.value,
                          labelText: 'employerIdentificationNumber'.tr + ' *',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.employerIdentificationNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          keyboardType: TextInputType.number,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterEIN'.tr;
                            } else if (value.length != 9) {
                              return 'pleaseEnterValidEIN'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 9.0.h),
                        Text(
                          'employerIdentificationNote'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.businessNameController.value,
                          labelText: 'opratingBusinessName'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.businessNameNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                        ),
                        SizedBox(height: 9.0.h),
                        Text(
                          'businessNameNote'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.businessStreetAddressController.value,
                          labelText: 'streetAddress'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.businessStreetAddressNode,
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
                          controller: c.businessSecondAddressController.value,
                          labelText: 'addressLine2Optional'.tr,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                          maxLines: 1,
                          focusNode: c.businessSecondAddressNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                        ),
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.businessCityController.value,
                          labelText: 'city'.tr + '*',
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusNode: c.businessCityNode,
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
                                controller: c.businessStateController.value,
                                labelText: 'state'.tr + '*',
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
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
                                focusNode: c.businessStateNode,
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
                                controller: c.businessZipCodeController.value,
                                labelText: 'zipCode'.tr + '*',
                                labelStyle: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                hintStyle: interTextStyle.copyWith(
                                  color: const Color(0xFF64748F),
                                  fontSize: 15.sp,
                                ),
                                keyboardType: TextInputType.number,
                                focusNode: c.businessZipCodeNode,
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
                        CustomTextFormField(
                          prefixIcon: Container(
                            width: 100.w,
                            color: Colors.transparent,
                            padding: EdgeInsets.only(left: 10.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                          controller: c.businessPhoneNoController.value,
                          focusNode: c.businessPhoneNoNode,
                          labelStyle: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          labelText: 'phoneNumber'.tr + '*',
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
                        SizedBox(height: 15.0.h),
                        CustomTextFormField(
                          controller: c.businessWebsiteController.value,
                          labelText: 'businessWebsite'.tr + '*',
                          textInputAction: TextInputAction.done,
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
                          focusNode: c.businessWebsiteNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 14.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          textCapitalization: TextCapitalization.none,
                          textStyle: interTextStyle.copyWith(
                              color: Colors.white, fontSize: 16.sp),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'pleaseEnterBusinessWebsite'.tr;
                            } else if (isValidWebUrl(value.trim()) == false) {
                              return 'pleaseEnterValidWebsite'.tr;
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.0.h),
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
    return Obx(() => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: c.selectedType.value == 'individual'
              ? personalView()
              : businessView(),
        ));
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
                                    if (c.selectedType.value == 'individual') {
                                      c.stateController.value.text =
                                          c.searchStateData[index].name;
                                    } else {
                                      c.businessStateController.value.text =
                                          c.searchStateData[index].name;
                                    }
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
                                  if (c.selectedType.value == 'individual') {
                                    c.stateController.value.text =
                                        c.stateAsCityData[index].name;
                                  } else {
                                    c.businessStateController.value.text =
                                        c.stateAsCityData[index].name;
                                  }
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
