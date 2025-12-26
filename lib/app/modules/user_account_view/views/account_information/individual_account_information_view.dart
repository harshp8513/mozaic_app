import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/account_controller.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/edit_profile_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../flavors/build_config.dart';
import '../../../../data/global_constant.dart';
import '../../../../services/authentication_service/authentication_service.dart';
import '../../../../widgets/custom_network_image_widget.dart';
import '../../../account/widgets/common_widgets.dart';

class IndividualAccountInformationView extends StatefulWidget {
  const IndividualAccountInformationView({super.key});

  @override
  State<IndividualAccountInformationView> createState() =>
      _IndividualAccountInformationViewState();
}

class _IndividualAccountInformationViewState
    extends State<IndividualAccountInformationView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'IndividualAccountInformationView');
  }

  EditProfileController editProfileController =
      Get.put(EditProfileController());
  final authService = Get.find<AuthenticationService>();

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          // KeyboardActionsItem(focusNode: editProfileController.firstNameNode),
          // KeyboardActionsItem(focusNode: editProfileController.lastNameNode),
          // KeyboardActionsItem(focusNode: editProfileController.phoneNumberNode),
          // KeyboardActionsItem(focusNode: editProfileController.addressLine1),
          // KeyboardActionsItem(focusNode: editProfileController.addressLine2),
          // KeyboardActionsItem(focusNode: editProfileController.cityNode),
          // KeyboardActionsItem(focusNode: editProfileController.postalNode),
        ]);
  }

  void _handleBack() {
    final accountController = Get.find<AccountController>();
    accountController.refreshProfile();
    Get.back();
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
                controller: editProfileController.stateSearchController.value,
                prefixIcon: Icon(
                  CupertinoIcons.search,
                  color: Color(0xFF747C91),
                  size: 28.0.h,
                ),
                maxLines: 1,
                onChanged: (value) {
                  editProfileController.searchStateData.clear();
                  if (value.isNotEmpty) {
                    editProfileController.isStateSearch.value = true;
                  } else {
                    editProfileController.isStateSearch.value = false;
                  }
                  editProfileController.stateAsCityData.forEach((element) {
                    if (element.name
                        .toString()
                        .toLowerCase()
                        .contains(value.toLowerCase())) {
                      editProfileController.searchStateData.add(element);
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
                  () => editProfileController.isStateSearch.value
                      ? editProfileController.searchStateData.isNotEmpty
                          ? ListView.separated(
                              itemCount:
                                  editProfileController.searchStateData.length,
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
                                    editProfileController
                                            .stateController.value.text =
                                        editProfileController
                                            .searchStateData[index].name;
                                    _handleBack();
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        editProfileController
                                            .searchStateData[index].name,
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
                      : editProfileController.stateAsCityData.isNotEmpty
                          ? ListView.separated(
                              itemCount:
                                  editProfileController.stateAsCityData.length,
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
                                  editProfileController
                                          .stateController.value.text =
                                      editProfileController
                                          .stateAsCityData[index].name;
                                  Get.back();
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      editProfileController
                                          .stateAsCityData[index].name,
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
      if (editProfileController.isStateSearch.value) {
        editProfileController.stateSearchController.value.clear();
        editProfileController.isStateSearch.value = false;
      }
      editProfileController.searchStateData.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FGBGNotifier(
      onEvent: (event) {
        if (event.name == 'foreground' &&
            editProfileController.isWebViewOpened.value) {
          editProfileController.getBusinessTenant();
          editProfileController.isWebViewOpened.value = false;
        }
      },
      child: Expanded(
        child: Obx(
          () => editProfileController.isTenantLoading.value
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(child: CircularProgressIndicator()),
                  ],
                )
              : Theme(
                  data: keyboardToolbarTheme(context),
                  child: KeyboardActions(
                    tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                    config: _buildConfig(context),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Form(
                            key: editProfileController.formKey.value,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                editProfileController.isVerifiedUser.value
                                    ? Container(
                                        margin: EdgeInsets.only(bottom: 20),
                                        padding: const EdgeInsets.all(16.0),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          border: Border.all(
                                              color: Color(0xFF82F4FB),
                                              width: 1),
                                        ),
                                        child: Row(children: [
                                          // Icon
                                          CircleAvatar(
                                              backgroundColor: Color(0xFF82F4FB)
                                                  .withOpacity(0.1),
                                              child: SvgPicture.asset(
                                                AppImages.infoIcon,
                                                height: 20.0.h,
                                                width: 20.0.w,
                                              )),
                                          const SizedBox(width: 12.0),
                                          // Text content
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text('makeChanges'.tr,
                                                    style:
                                                        interTextStyle.copyWith(
                                                      color: AppColors
                                                          .textWhiteColor,
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    )),
                                                const SizedBox(height: 4.0),
                                                RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            'accountChangesInfo'
                                                                .tr,
                                                        style: interTextStyle
                                                            .copyWith(
                                                          color: AppColors
                                                              .textWhiteColor,
                                                          fontSize: 12.sp,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        recognizer:
                                                            TapGestureRecognizer()
                                                              ..onTap = () {
                                                                openLink(
                                                                    GlobalConstant
                                                                        .mozaicWebDomain,
                                                                    '/',isExternal: true);

                                                                editProfileController
                                                                    .isWebViewOpened
                                                                    .value = true;
                                                              },
                                                        text: 'mozaicWebApp'.tr,
                                                        style: interTextStyle
                                                            .copyWith(
                                                          decoration:
                                                              TextDecoration
                                                                  .underline,
                                                          color:
                                                              Color(0xFF82F4FB),
                                                          fontSize: 12.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        ]))
                                    : SizedBox.shrink(),
                                authService.user.value.capabilities
                                            .paymentsEnabled! &&
                                        authService.user.value.capabilities
                                            .payoutsEnabled!
                                    ? Column(
                                        children: [
                                          Row(
                                            children: [
                                              paymentUserInfo(
                                                name: 'payoutEnabled'.tr,
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              paymentUserInfo(
                                                name: 'paymentEnabled'.tr,
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 12)
                                        ],
                                      )
                                    : SizedBox.shrink(),

                                Text(
                                  'yourPhoto'.tr,
                                  style: interTextStyle.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'profileDescription'.tr,
                                  style: interTextStyle.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GetBuilder(
                                  init: editProfileController,
                                  builder: (controller) {
                                    return Stack(
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(
                                              top: 12, bottom: 16),
                                          height: 100.h,
                                          width: 100.w,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                          ),
                                          child: editProfileController
                                                      .authService.user.value
                                                      .getPicture() ==
                                                  ''
                                              ? Image.asset(
                                                  AppImages.profile,
                                                  fit: BoxFit.cover,
                                                )
                                              : controller.img != null
                                                  ? CircleAvatar(
                                                      radius: 50.w,
                                                      backgroundImage:
                                                          FileImage(
                                                              controller.img!),
                                                    )
                                                  : Container(
                                                      height: 45.0.h,
                                                      width: 45.0.w,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                      ),
                                                      clipBehavior:
                                                          Clip.antiAlias,
                                                      child: networkImage(
                                                        imageUrl:
                                                            '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${authService.user.value.accountId}?avatar-type=profile#',
                                                        boxFit: BoxFit.cover,
                                                      ),
                                                    ),
                                        ),
                                        editProfileController
                                                .isVerifiedUser.value
                                            ? SizedBox()
                                            : Positioned(
                                                bottom: 9,
                                                right: 2,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (BuildContext
                                                          context) {
                                                        return SimpleDialog(
                                                          children: [
                                                            Center(
                                                              child: Text(
                                                                'whereToChoose'
                                                                    .tr,
                                                                style:
                                                                    interTextStyle
                                                                        .copyWith(
                                                                  fontSize:
                                                                      16.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                height: 15.0.h),
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceEvenly,
                                                              children: [
                                                                imgSelectionOption(
                                                                  optionIcon: Icons
                                                                      .camera_alt_rounded,
                                                                  optionText:
                                                                      'camera'
                                                                          .tr,
                                                                  onTap:
                                                                      () async {
                                                                    var status =
                                                                        await Permission
                                                                            .camera
                                                                            .status;
                                                                    if (status
                                                                        .isDenied) {
                                                                      Get.back();
                                                                      await Permission
                                                                          .camera
                                                                          .request();
                                                                      var status = await Permission
                                                                          .camera
                                                                          .status;
                                                                      if (status
                                                                          .isGranted) {
                                                                        editProfileController
                                                                            .putImage(ImageSource.camera);
                                                                      }
                                                                    } else if (status
                                                                        .isPermanentlyDenied) {
                                                                      Get.back();
                                                                    } else {
                                                                      Get.back();
                                                                      editProfileController
                                                                          .putImage(
                                                                              ImageSource.camera);
                                                                    }
                                                                  },
                                                                ),
                                                                imgSelectionOption(
                                                                  optionIcon: Icons
                                                                      .image_rounded,
                                                                  optionText:
                                                                      'photos'
                                                                          .tr,
                                                                  onTap:
                                                                      () async {
                                                                    Map<Permission,
                                                                            PermissionStatus>
                                                                        status =
                                                                        await [
                                                                      Permission
                                                                          .photos,
                                                                      Permission
                                                                          .storage
                                                                    ].request();

                                                                    if (status[Permission.photos]
                                                                            ?.isDenied ??
                                                                        false ||
                                                                            status[Permission.storage]!
                                                                                .isDenied) {
                                                                      Get.back();

                                                                      if (status[Permission.photos]!
                                                                              .isGranted ||
                                                                          status[Permission.storage]!
                                                                              .isGranted) {
                                                                        editProfileController
                                                                            .putImage(ImageSource.gallery);
                                                                      }
                                                                    } else if (status[Permission.photos]
                                                                            ?.isPermanentlyDenied ??
                                                                        false ||
                                                                            status[Permission.storage]!.isPermanentlyDenied) {
                                                                      Get.back();
                                                                    } else {
                                                                      Get.back();
                                                                      editProfileController
                                                                          .putImage(
                                                                              ImageSource.gallery);
                                                                    }
                                                                  },
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  },
                                                  child: Container(
                                                    padding: EdgeInsets.all(6),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFF1D2335),
                                                      border: Border.all(
                                                        color:
                                                            Color(0xFF364670),
                                                        width: 2,
                                                      ),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.camera_alt_outlined,
                                                      size: 26,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ],
                                    );
                                  },
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(top: 20.h),
                                            child: Text(
                                              'firstName'.tr,
                                              style: interTextStyle.copyWith(
                                                color: AppColors.textWhiteColor,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(top: 8.h),
                                            child: CustomTextFormField(
                                              readOnly: editProfileController
                                                  .isVerifiedUser.value,
                                              filled: editProfileController
                                                  .isVerifiedUser.value,
                                              fillColor: AppColors.dividerColor
                                                  .withOpacity(0.45),
                                              controller: editProfileController
                                                  .firstNameController.value,
                                              hintText: 'firstName'.tr,
                                              hintStyle:
                                                  interTextStyle.copyWith(
                                                color: const Color(0xFF64748F),
                                                fontSize: 15.sp,
                                              ),
                                              focusNode: editProfileController
                                                  .firstNameNode,
                                              errorStyle: errorTextStyle
                                                  .copyWith(fontSize: 16.sp),
                                              errorBorder: errorBorder,
                                              focusedErrorBorder:
                                                  focusedErrorBorder,
                                              border: border,
                                              enabledBorder: border,
                                              focusedBorder: border,
                                              textStyle:
                                                  interTextStyle.copyWith(
                                                color: editProfileController
                                                        .isVerifiedUser.value
                                                    ? Color(0xFF747C91)
                                                    : Colors.white,
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'pleaseEnterFirstName'
                                                      .tr;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(top: 20.h),
                                            child: Text(
                                              'lastName'.tr,
                                              style: interTextStyle.copyWith(
                                                color: AppColors.textWhiteColor,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(top: 8.h),
                                            child: CustomTextFormField(
                                              readOnly: editProfileController
                                                  .isVerifiedUser.value,
                                              filled: editProfileController
                                                  .isVerifiedUser.value,
                                              fillColor: AppColors.dividerColor
                                                  .withOpacity(0.45),
                                              controller: editProfileController
                                                  .lastNameController.value,
                                              hintText: 'lastName'.tr,
                                              hintStyle:
                                                  interTextStyle.copyWith(
                                                color: const Color(0xFF64748F),
                                                fontSize: 15.sp,
                                              ),
                                              focusNode: editProfileController
                                                  .lastNameNode,
                                              errorStyle: errorTextStyle
                                                  .copyWith(fontSize: 16.sp),
                                              errorBorder: errorBorder,
                                              focusedErrorBorder:
                                                  focusedErrorBorder,
                                              border: border,
                                              enabledBorder: border,
                                              focusedBorder: border,
                                              textStyle:
                                                  interTextStyle.copyWith(
                                                color: editProfileController
                                                        .isVerifiedUser.value
                                                    ? Color(0xFF747C91)
                                                    : Colors.white,
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'pleaseEnterLastName'
                                                      .tr;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'emailAddress'.tr,
                                        style: interTextStyle.copyWith(
                                          color: AppColors.textWhiteColor,
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    maxLines: 1,
                                    readOnly: true,
                                    controller: editProfileController
                                        .emailAddressController.value,
                                    hintText: 'stevanowilliam@gmail.com',
                                    keyboardType: TextInputType.emailAddress,
                                    hintStyle: interTextStyle.copyWith(
                                      color: Color(0xFF747C91),
                                      fontSize: 15.sp,
                                    ),
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    filled: true,
                                    errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: Color(0xFF747C91),
                                        )),
                                    focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: Color(0xFF747C91),
                                        )),
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    focusNode:
                                        editProfileController.emailAddressNode,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    textStyle: interTextStyle.copyWith(
                                      color: Color(0xFF747C91),
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                  ),
                                ),

                                /// Phone Number
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'phoneNumber'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 8.h,
                                ),
                                Obx(
                                  () => CustomTextFormField(
                                    prefixIcon: Container(
                                      width: 100.w,
                                      color: Colors.transparent,
                                      padding: EdgeInsets.only(left: 10.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                              editProfileController
                                                  .country.value.flagEmoji,
                                              style: interTextStyle.copyWith(
                                                  fontSize: 28.sp)),
                                          Container(
                                              height: 24,
                                              width: 1.w,
                                              color: Color(0xFF364670)),
                                          Padding(
                                            padding: EdgeInsets.only(
                                                bottom: 2.h,
                                                left: 3.w,
                                                right: 3.w),
                                            child: Text(
                                                '+${editProfileController.country.value.phoneCode}',
                                                style: interTextStyle.copyWith(
                                                    color: Color(0xFF747C91),
                                                    fontSize: 16.sp)),
                                          )
                                        ],
                                      ),
                                    ),
                                    controller: editProfileController
                                        .phoneNumberController.value,
                                    focusNode:
                                        editProfileController.phoneNumberNode,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF747C91),
                                      fontSize: 15.sp,
                                    ),
                                    readOnly: true,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    filled: true,
                                    errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: Color(0xFF747C91),
                                        )),
                                    focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: Color(0xFF747C91),
                                        )),
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    textStyle: interTextStyle.copyWith(
                                      color: Color(0xFF747C91),
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      PhoneInputFormatter(
                                        allowEndlessPhone: false,
                                        defaultCountryCode:
                                            editProfileController
                                                .country.value.countryCode,
                                      )
                                    ],
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnterPhoneNumber'.tr;
                                      }
                                      if (isPhoneValid(value,
                                              defaultCountryCode:
                                                  editProfileController.country
                                                      .value.countryCode,
                                              allowEndlessPhone: false) ==
                                          false) {
                                        return 'pleaseEnterValidPhoneNumber'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                SizedBox(
                                  height: 24.h,
                                ),
                                Divider(
                                  height: 1,
                                  color: AppColors.dividerColor,
                                ),

                                ///Address
                                Padding(
                                  padding: EdgeInsets.only(top: 24.h),
                                  child: Text(
                                    'address'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'country'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    prefixIcon: Container(
                                      width: 70.w,
                                      color: Colors.transparent,
                                      padding: EdgeInsets.only(right: 10.w),
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          left: 15,
                                          top: 8,
                                        ),
                                        child: Text(
                                            editProfileController
                                                .country.value.flagEmoji,
                                            style: interTextStyle.copyWith(
                                                fontSize: 28.sp)),
                                      ),
                                    ),
                                    readOnly: true,
                                    filled: true,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    controller: editProfileController
                                        .countryController.value,
                                    hintText: 'country'.tr,
                                    keyboardType: TextInputType.text,
                                    hintStyle: interTextStyle.copyWith(
                                      color: AppColors.whiteColor,
                                      fontSize: 10.sp,
                                    ),
                                    suffix: SvgPicture.asset(
                                      AppImages.dropdown,
                                      width: 20,
                                      color: AppColors.greyColor,
                                    ),
                                    focusNode:
                                        editProfileController.addressNode,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: AppColors.greyColor,
                                        )),
                                    focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10.h)),
                                        borderSide: BorderSide(
                                          width: 1.w,
                                          color: AppColors.greyColor,
                                        )),
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: AppColors.placeholderColor,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnterCountry'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'addressLine'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    readOnly: editProfileController
                                        .isVerifiedUser.value,
                                    filled: editProfileController
                                        .isVerifiedUser.value,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    maxLines: 5,
                                    controller: editProfileController
                                        .streetController.value,
                                    hintText: 'addressLine'.tr,
                                    keyboardType: TextInputType.multiline,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF64748F),
                                      fontSize: 15.sp,
                                    ),
                                    textInputAction: TextInputAction.newline,
                                    focusNode:
                                        editProfileController.addressLine1,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: editProfileController
                                              .isVerifiedUser.value
                                          ? Color(0xFF747C91)
                                          : Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnteraddressLine1'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'addressLine2'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    readOnly: editProfileController
                                        .isVerifiedUser.value,
                                    filled: editProfileController
                                        .isVerifiedUser.value,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    maxLines: 5,
                                    controller: editProfileController
                                        .streetControlle2.value,
                                    hintText: 'addressLine2'.tr,
                                    textInputAction: TextInputAction.newline,
                                    keyboardType: TextInputType.multiline,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF64748F),
                                      fontSize: 15.sp,
                                    ),
                                    focusNode:
                                        editProfileController.addressLine2,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: editProfileController
                                              .isVerifiedUser.value
                                          ? Color(0xFF747C91)
                                          : Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                  ),
                                ),

                                /// City
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'city'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    readOnly: editProfileController
                                        .isVerifiedUser.value,
                                    controller: editProfileController
                                        .cityController.value,
                                    hintText: 'city'.tr,
                                    keyboardType: TextInputType.text,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF64748F),
                                      fontSize: 15.sp,
                                    ),
                                    focusNode: editProfileController.cityNode,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    border: border,
                                    filled: editProfileController
                                        .isVerifiedUser.value,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: editProfileController
                                              .isVerifiedUser.value
                                          ? Color(0xFF747C91)
                                          : Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnterCity'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'state'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    readOnly: true,
                                    onTap: () {
                                      editProfileController.isVerifiedUser.value
                                          ? {}
                                          : stateBottomSheet();
                                    },
                                    controller: editProfileController
                                        .stateController.value,
                                    filled: editProfileController
                                        .isVerifiedUser.value,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    hintText: 'state'.tr,
                                    suffix: SvgPicture.asset(
                                      AppImages.dropdown,
                                      color: AppColors.greyColor,
                                      width: 20,
                                    ),
                                    keyboardType: TextInputType.text,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF64748F),
                                      fontSize: 15.sp,
                                    ),
                                    focusNode: editProfileController.stateNode,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: editProfileController
                                              .isVerifiedUser.value
                                          ? Color(0xFF747C91)
                                          : Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'pleaseEnterState'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ),

                                /// Postal Code
                                Padding(
                                  padding: EdgeInsets.only(top: 20.h),
                                  child: Text(
                                    'postalCode'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.textWhiteColor,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: CustomTextFormField(
                                    filled: editProfileController
                                        .isVerifiedUser.value,
                                    fillColor: AppColors.dividerColor
                                        .withOpacity(0.45),
                                    readOnly: editProfileController
                                        .isVerifiedUser.value,
                                    controller: editProfileController
                                        .postalCodeController.value,
                                    hintText: 'postalCode'.tr,
                                    textInputAction: TextInputAction.done,
                                    keyboardType: TextInputType.number,
                                    hintStyle: interTextStyle.copyWith(
                                      color: const Color(0xFF64748F),
                                      fontSize: 15.sp,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    focusNode: editProfileController.postalNode,
                                    errorStyle: errorTextStyle.copyWith(
                                        fontSize: 16.sp),
                                    errorBorder: errorBorder,
                                    focusedErrorBorder: focusedErrorBorder,
                                    border: border,
                                    enabledBorder: border,
                                    focusedBorder: border,
                                    textStyle: interTextStyle.copyWith(
                                      color: editProfileController
                                              .isVerifiedUser.value
                                          ? Color(0xFF747C91)
                                          : Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textCapitalization: TextCapitalization.none,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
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
                          ),
                        ),
                        SizedBox(
                          height: 25,
                        ),
                        editProfileController.isVerifiedUser.value
                            ? SizedBox.shrink()
                            : Column(
                                children: [
                                  Divider(
                                    height: 1,
                                    color: AppColors.dividerColor,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: 20.h,
                                        bottom: 16.h,
                                        left: 20,
                                        right: 20),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              _handleBack();
                                            },
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 12.0),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(50.0),
                                                border: Border.all(
                                                    color:
                                                        AppColors.whiteColor),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  'cancel'.tr,
                                                  style:
                                                      interTextStyle.copyWith(
                                                    color: AppColors
                                                        .secondaryTextColor,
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
                                              if (editProfileController
                                                  .formKey.value.currentState!
                                                  .validate()) {
                                                editProfileController
                                                    .putTenantForIndividual();
                                              }
                                              authService
                                                  .setShouldRefreshProfile(
                                                      true);
                                              Log.d(
                                                  'individual_account_information_view :: ');
                                            },
                                            child: Container(
                                              padding: EdgeInsets.only(
                                                  top: 12.0, bottom: 12.0),
                                              decoration: BoxDecoration(
                                                color: AppColors.buttonColor,
                                                borderRadius:
                                                    BorderRadius.circular(50.0),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  'save'.tr,
                                                  style:
                                                      interTextStyle.copyWith(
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
                              )
                      ],
                    ),
                  )),
        ),
      ),
    );
  }
}
