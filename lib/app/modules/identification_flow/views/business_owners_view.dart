import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';

import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/modules/identification_flow/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:mozaic/app/data/string_extendtions.dart';

class BusinessOwnersView extends StatefulWidget {
  const BusinessOwnersView({super.key});

  @override
  State<BusinessOwnersView> createState() => BusinessOwnersViewState();
}

class BusinessOwnersViewState extends State<BusinessOwnersView> {
  final c = Get.put(IdentificationController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'BusinessOwnersView');
  }

  String getNameInitials(String name) {
    if (name.contains(' ')) {
      List<String> separate = name.split(' ');
      if (separate.length == 1) {
        return separate[0].substring(0, 1);
      } else if (separate.length >= 2) {
        return separate[0].substring(0, 1) + separate[1].substring(0, 1);
      }
    }
    return name.substring(0, 1);
  }

  selectactionBottomSheet(selectedOwnersList, index) {
    return Get.bottomSheet(
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'selectAction'.tr,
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
              ),
              SizedBox(height: 28.0.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: () {
                    Get.back();
                    c.ownerFirstNameController.value.text =
                        selectedOwnersList['first_name'];
                    c.ownerLastNameController.value.text =
                        selectedOwnersList['last_name'];
                    c.ownerEmailController.value.text =
                        selectedOwnersList['email'];
                    c.ownerShareController.value.text =
                        selectedOwnersList['relationship_options']
                                    ['percent_ownership'] ==
                                null
                            ? ''
                            : selectedOwnersList['relationship_options']
                                    ['percent_ownership']
                                .toString();
                    addBusinessOwnnerBottomSheet(
                        true,
                        index,
                        selectedOwnersList['relationship_options']
                            ['is_representative']);
                  },
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.editSvg,
                        height: 18,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text('edit'.tr,
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            )),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40.0.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: () {
                    Get.back();
                    c.removeOwner(
                        index,
                        selectedOwnersList['relationship_options']
                            ['is_representative']);
                  },
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.deleteBusinessOwnersSvg,
                        height: 18,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text('Delete'.tr,
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            )),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40.0.h),
            ],
          ),
        ),
      ),
    );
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
          identificationFlowHeadings(text: 'businessOwners'.tr),
          SizedBox(height: 32.0.h),
          RichText(
            text: TextSpan(children: [
              TextSpan(
                text: 'informationAboutBusiness'.tr,
                style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 14.sp,
                  height: 1.4,
                ),
              ),
              TextSpan(
                text: ' ' + 'mozaikDoesNotStoreOrSellThis'.tr,
                style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 14.sp,
                  height: 1.4,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ]),
          ),
          SizedBox(height: 16.0.h),
          Text('pleaseAddAnyIndividual'.tr,
              style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 14.sp,
                  height: 1.4)),
          SizedBox(height: 16.0.h),
          Expanded(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                children: [
                  Obx(() => ListView.separated(
                        itemCount: c.selectedOwnersList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.only(top: 16.h),
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 12.h),
                        itemBuilder: (context, index) => Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.h),
                                color:
                                    const Color(0xFF6154FD).withOpacity(0.2)),
                            padding: EdgeInsets.all(12.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Padding(
                                  padding: c.selectedOwnersList[index]
                                                  ['relationship_options']
                                              ['is_representative'] ==
                                          true
                                      ? EdgeInsets.only(top: 15)
                                      : EdgeInsets.only(),
                                  child: Container(
                                    height: 40.w,
                                    width: 40.w,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(40.w),
                                        color: const Color(0xFF6154FD)
                                            .withOpacity(0.2)),
                                    child: Center(
                                      child: Text(
                                        getNameInitials(
                                            '${c.selectedOwnersList[index]['first_name'].toString().toUpperCase()} ${c.selectedOwnersList[index]['last_name'].toString().toUpperCase()}'
                                                .trim()),
                                        style: interTextStyle.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.0.sp,
                                            color: AppColors.lightPurpleColor,
                                            height: 1.5),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.0.w),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      c.selectedOwnersList[index]
                                                      ['relationship_options']
                                                  ['is_representative'] ==
                                              true
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 5.0),
                                              child: Container(
                                                padding: EdgeInsets.only(
                                                    top: 3,
                                                    bottom: 3,
                                                    left: 15,
                                                    right: 15),
                                                decoration: BoxDecoration(
                                                    color: AppColors
                                                        .successGreenColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            25)),
                                                child: Text(
                                                  'representative'.tr,
                                                  style:
                                                      interTextStyle.copyWith(
                                                          color:
                                                              AppColors.black,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 12.sp),
                                                ),
                                              ),
                                            )
                                          : SizedBox.shrink(),
                                      RichText(
                                        text: TextSpan(children: [
                                          TextSpan(
                                            text:
                                                '${c.selectedOwnersList[index]['first_name']} ${c.selectedOwnersList[index]['last_name']}'
                                                    .trim(),
                                            style: interTextStyle.copyWith(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14.0.sp,
                                                color: Colors.white,
                                                height: 1.4),
                                          ),
                                          TextSpan(
                                              text: c.selectedOwnersList[index][
                                                              'relationship_options']
                                                          [
                                                          'percent_ownership'] !=
                                                      ''
                                                  ? ' (Owns ${double.parse(c.selectedOwnersList[index]['relationship_options']['percent_ownership'].toString())} %)'
                                                  : '',
                                              style: interTextStyle.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.0.sp,
                                                  color: AppColors
                                                      .secondaryTextColor,
                                                  height: 1.4)),
                                        ]),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 5.0),
                                        child: Text(
                                          c.selectedOwnersList[index]['email']
                                              .toString(),
                                          style: interTextStyle.copyWith(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12.0.sp,
                                              color:
                                                  AppColors.secondaryTextColor,
                                              height: 1.3),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 12.0.w),
                                IconButton(
                                  onPressed: () {
                                    selectactionBottomSheet(
                                        c.selectedOwnersList[index], index);
                                  },
                                  icon: Image(
                                    image: AssetImage(
                                      AppImages.dotMenu,
                                    ),
                                  ),
                                ),
                              ],
                            )),
                      )),
                  SizedBox(height: 20.0.h),
                  Obx(() => InkWell(
                        splashColor: Colors.transparent,
                        onTap: () {
                          if (c.selectedOwnersList.length > 0 &&
                              c.isRepresentativeAdded()) {
                            addBusinessOwnnerBottomSheet(false, 0, false);
                          } else {
                            selectBusinessOwnnerBottomSheet();
                          }
                        },
                        child: Row(
                          children: [
                            Text(
                              '+',
                              style: interTextStyle.copyWith(
                                color: AppColors.lightPurpleColor,
                                fontSize: 25.sp,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                (c.selectedOwnersList.length > 0 &&
                                        c.isRepresentativeAdded())
                                    ? 'addAnotherOwner'.tr
                                    : 'addBusinessOwner'.tr,
                                style: interTextStyle.copyWith(
                                    color: AppColors.lightPurpleColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    decorationColor:
                                        AppColors.lightPurpleColor),
                              ),
                            )
                          ],
                        ),
                      )),
                  SizedBox(height: 100.0.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  selectBusinessOwnnerBottomSheet() {
    return Get.bottomSheet(
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'selectBusinessOwners'.tr,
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
              ),
              SizedBox(height: 28.0.h),
              ListView.separated(
                itemCount: c.businessOwnersList.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                separatorBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Divider(
                    thickness: 1.0,
                    color: Color(0xFF364670),
                  ),
                ),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    Get.back();
                    c.ownerFirstNameController.value.text =
                        c.businessOwnersList[index]['first_name'];
                    c.ownerLastNameController.value.text =
                        c.businessOwnersList[index]['last_name'];
                    c.ownerEmailController.value.text =
                        c.businessOwnersList[index]['email'];
                    c.ownerShareController.value.text = c
                                    .businessOwnersList[index]
                                ['relationship_options']['percent_ownership'] ==
                            null
                        ? ''
                        : c.businessOwnersList[index]['relationship_options']
                                ['percent_ownership']
                            .toString();
                    addBusinessOwnnerBottomSheet(false, index, true);
                  },
                  child: Row(
                    children: [
                      Text(
                        '${c.businessOwnersList[index]['first_name']} ${c.businessOwnersList[index]['last_name']}',
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 16.0.sp,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.0.h),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1.0,
                  color: Color(0xFF364670),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: () {
                    Get.back();
                    addBusinessOwnnerBottomSheet(false, 0, false);
                  },
                  child: Row(
                    children: [
                      Text(
                        '+',
                        style: interTextStyle.copyWith(
                          color: AppColors.lightPurpleColor,
                          fontSize: 25.sp,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          'addAnotherOwner'.tr,
                          style: interTextStyle.copyWith(
                              color: AppColors.lightPurpleColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.lightPurpleColor),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40.0.h),
            ],
          ),
        ),
      ),
    );
  }

  addBusinessOwnnerBottomSheet(bool isEdit, int index, bool isRepresentative) {
    c.isOwnerDataValid.value = true;
    return Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Obx(() => Container(
              height:
                  c.isOwnerDataValid.isTrue ? kHeight * 0.72 : kHeight * 0.83,
              decoration: BoxDecoration(
                color: Color(0xFF1D2335),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
              ),
              child: SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.0.h),
                  Center(
                    child: Container(
                      height: 5.0.h,
                      width: 40.0.w,
                      decoration: BoxDecoration(
                        color: Color(0xFFD0D5DD).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEdit ? 'editAnOwner'.tr : 'addAnOwner'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.0.sp,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.back();
                            c.clearAddOwnerFields();
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 24.0,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 28.0.h),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          Text('pleaseAddAnyIndividualWhoOwns'.tr,
                              style: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 14.sp,
                                  height: 1.4)),
                          SizedBox(height: 24.h),
                          Form(
                            key: c.addOwnerKey,
                            child: Column(
                              children: [
                                CustomTextFormField(
                                  controller: c.ownerFirstNameController.value,
                                  labelText: 'legalFirstName'.tr + '*',
                                  labelStyle: interTextStyle.copyWith(
                                    color: AppColors.secondaryTextColor,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  focusNode: c.ownerFirstNameNode,
                                  errorStyle:
                                      errorTextStyle.copyWith(fontSize: 16.sp),
                                  errorBorder: errorBorder,
                                  focusedErrorBorder: focusedErrorBorder,
                                  border: border,
                                  keyboardType: TextInputType.text,
                                  textStyle: interTextStyle.copyWith(
                                      color: Colors.white, fontSize: 16.sp),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'pleaseEnterLegalFirstName'.tr;
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 20.0.h),
                                CustomTextFormField(
                                  controller: c.ownerLastNameController.value,
                                  focusNode: c.ownerLastNameNode,
                                  labelText: 'legalLastName'.tr + '*',
                                  labelStyle: interTextStyle.copyWith(
                                    color: AppColors.secondaryTextColor,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  errorStyle:
                                      errorTextStyle.copyWith(fontSize: 16.sp),
                                  errorBorder: errorBorder,
                                  focusedErrorBorder: focusedErrorBorder,
                                  border: border,
                                  keyboardType: TextInputType.text,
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
                                SizedBox(height: 20.0.h),
                                CustomTextFormField(
                                  controller: c.ownerEmailController.value,
                                  focusNode: c.ownerEmailNode,
                                  labelText: 'email'.tr + '*',
                                  labelStyle: interTextStyle.copyWith(
                                    color: AppColors.secondaryTextColor,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  errorStyle:
                                      errorTextStyle.copyWith(fontSize: 16.sp),
                                  errorBorder: errorBorder,
                                  focusedErrorBorder: focusedErrorBorder,
                                  border: border,
                                  keyboardType: TextInputType.emailAddress,
                                  textCapitalization: TextCapitalization.none,
                                  textStyle: interTextStyle.copyWith(
                                      color: Colors.white, fontSize: 16.sp),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'pleaseEnterEmail'.tr;
                                    } else if (value.isValidEmail() == false) {
                                      return 'pleaseEnterValidEmail'.tr;
                                    } else if (c.isRepresentativeExists(
                                            email: value.trim()) &&
                                        isRepresentative == false &&
                                        isEdit == false) {
                                      return 'anOwnerAlreadyExists'.tr;
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 20.0.h),
                                CustomTextFormField(
                                  controller: c.ownerShareController.value,
                                  focusNode: c.ownerShareNode,
                                  labelText: 'ownersSharePercentage'.tr + '*',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9.]')),
                                  ],
                                  keyboardType: TextInputType.number,
                                  labelStyle: interTextStyle.copyWith(
                                    color: AppColors.secondaryTextColor,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  errorStyle:
                                      errorTextStyle.copyWith(fontSize: 16.sp),
                                  errorBorder: errorBorder,
                                  focusedErrorBorder: focusedErrorBorder,
                                  border: border,
                                  textStyle: interTextStyle.copyWith(
                                      color: Colors.white, fontSize: 16.sp),
                                  validator: (value) {
                                    Log.d('percentage :: ${value}');

                                    if (value == null || value.trim().isEmpty) {
                                      return 'pleaseAddOwnersSharePercentage'
                                          .tr;
                                    } else if (double.parse(c
                                            .isPercentageValue(
                                                percentage: value.trim(),
                                                isRepresentative:
                                                    isRepresentative,
                                                index: index)
                                            .toString()) >
                                        100.00) {
                                      return 'pleaseValidSharePercentage'.tr;
                                    } else {
                                      return null;
                                    }
                                  },
                                ),
                                SizedBox(height: 20.0.h)
                              ],
                            ),
                          ),
                        ],
                      )),
                  Divider(
                    thickness: 1.0,
                    color: Color(0xFF364670),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16.0.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Get.back();
                              c.clearAddOwnerFields();
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50.0),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.0),
                              child: Center(
                                child: Text(
                                  'cancel'.tr,
                                  style: interTextStyle.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.0.sp,
                                      height: 1.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.0.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              c.isOwnerDataValid.value =
                                  c.addOwnerKey.currentState!.validate();

                              if (c.isOwnerDataValid.isTrue) {
                                if (isRepresentative == true) {
                                  c.businessOwnersList[index]['first_name'] =
                                      c.ownerFirstNameController.value.text;
                                  c.businessOwnersList[index]['last_name'] =
                                      c.ownerLastNameController.value.text;
                                  c.businessOwnersList[index]['email'] =
                                      c.ownerEmailController.value.text;
                                  c.businessOwnersList[index]
                                              ['relationship_options']
                                          ['percent_ownership'] =
                                      c.ownerShareController.value.text;

                                  Get.back();

                                  if (isEdit == false) {
                                    c.addOwner(
                                        isForRepresentative: true,
                                        index: index);
                                  } else {
                                    c.editOwner(
                                        isForRepresentative: true,
                                        index: index);
                                  }
                                } else if (isEdit) {
                                  Get.back();
                                  c.editOwner(index: index);
                                } else {
                                  c.isOwnerDataValid.value =
                                      c.addOwnerKey.currentState!.validate();

                                  if (c.isOwnerDataValid.isTrue) {
                                    Get.back();
                                    c.addOwner();
                                  }
                                }
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50.0),
                                color: AppColors.buttonColor,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.0),
                              child: Center(
                                child: Text(
                                  isEdit ? 'update'.tr : 'add'.tr,
                                  style: interTextStyle.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.0.sp,
                                      height: 1.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )),
            )),
      ),
    );
  }
}
