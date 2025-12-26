import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_multi_formatter/formatters/phone_input_formatter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/controllers/account_controller.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/edit_profile_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:mozaic/app/widgets/delegate_class.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../flavors/build_config.dart';
import '../../../../data/global_constant.dart';
import '../../../../services/authentication_service/authentication_service.dart';
import '../../../../widgets/custom_network_image_widget.dart';
import '../../../account/widgets/common_widgets.dart';

class BusinessAccountInformationView extends StatefulWidget {
  const BusinessAccountInformationView({super.key});

  @override
  State<BusinessAccountInformationView> createState() =>
      _BusinessAccountInformationViewState();
}

class _BusinessAccountInformationViewState
    extends State<BusinessAccountInformationView>
    with SingleTickerProviderStateMixin {
  EditProfileController editProfileController =
      Get.put(EditProfileController());
  late TabController _tabController;
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'BusinessAccountInformationView');
    _tabController = TabController(length: 3, vsync: this);
  }

  void _handleBack() {
    final accountController = Get.find<AccountController>();
    accountController.refreshProfile();
    Get.back();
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
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      editProfileController.isVerifiedUser.value
                          ? Container(
                              margin: EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(
                                    color: Color(0xFF82F4FB), width: 1),
                              ),
                              child: Row(children: [
                                // Icon
                                CircleAvatar(
                                    backgroundColor:
                                        Color(0xFF82F4FB).withOpacity(0.1),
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
                                          style: interTextStyle.copyWith(
                                            color: AppColors.textWhiteColor,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          )),
                                      const SizedBox(height: 4.0),
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'accountChangesInfo'.tr,
                                              style: interTextStyle.copyWith(
                                                color: AppColors.textWhiteColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'mozaicWebApp'.tr,
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () {
                                                  openLink(
                                                      GlobalConstant
                                                          .mozaicWebDomain,
                                                      '/',isExternal: true);

                                                  editProfileController
                                                      .isWebViewOpened
                                                      .value = true;
                                                },
                                              style: interTextStyle.copyWith(
                                                decoration:
                                                    TextDecoration.underline,
                                                color: Color(0xFF82F4FB),
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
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
                      authService.user.value.capabilities.paymentsEnabled! &&
                              authService
                                  .user.value.capabilities.payoutsEnabled!
                          ? Column(
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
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
                                margin:
                                    const EdgeInsets.only(top: 12, bottom: 16),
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
                                                FileImage(controller.img!),
                                          )
                                        : Container(
                                            height: 45.0.h,
                                            width: 45.0.w,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: networkImage(
                                              imageUrl:
                                                  '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${authService.user.value.accountId}?avatar-type=profile#',
                                              boxFit: BoxFit.cover,
                                            ),
                                          ),
                              ),
                              editProfileController.isVerifiedUser.value
                                  ? SizedBox()
                                  : Positioned(
                                      bottom: 9,
                                      right: 2,
                                      child: GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return SimpleDialog(
                                                children: [
                                                  Center(
                                                    child: Text(
                                                      'whereToChoose'.tr,
                                                      style: interTextStyle
                                                          .copyWith(
                                                        fontSize: 16.0,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height: 15.0.h),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      imgSelectionOption(
                                                        optionIcon: Icons
                                                            .camera_alt_rounded,
                                                        optionText: 'camera'.tr,
                                                        onTap: () async {
                                                          var status =
                                                              await Permission
                                                                  .camera
                                                                  .status;
                                                          if (status.isDenied) {
                                                            Get.back();
                                                            await Permission
                                                                .camera
                                                                .request();
                                                            var status =
                                                                await Permission
                                                                    .camera
                                                                    .status;
                                                            if (status
                                                                .isGranted) {
                                                              editProfileController
                                                                  .putImage(
                                                                      ImageSource
                                                                          .camera);
                                                            }
                                                          } else if (status
                                                              .isPermanentlyDenied) {
                                                            Get.back();
                                                          } else {
                                                            Get.back();
                                                            editProfileController
                                                                .putImage(
                                                                    ImageSource
                                                                        .camera);
                                                          }
                                                        },
                                                      ),
                                                      imgSelectionOption(
                                                        optionIcon:
                                                            Icons.image_rounded,
                                                        optionText: 'photos'.tr,
                                                        onTap: () async {
                                                          Map<Permission,
                                                                  PermissionStatus>
                                                              status = await [
                                                            Permission.photos,
                                                            Permission.storage
                                                          ].request();

                                                          if (status[Permission
                                                                      .photos]
                                                                  ?.isDenied ??
                                                              false ||
                                                                  status[Permission
                                                                          .storage]!
                                                                      .isDenied) {
                                                            Get.back();

                                                            if (status[Permission
                                                                        .photos]!
                                                                    .isGranted ||
                                                                status[Permission
                                                                        .storage]!
                                                                    .isGranted) {
                                                              editProfileController
                                                                  .putImage(
                                                                      ImageSource
                                                                          .gallery);
                                                            }
                                                          } else if (status[
                                                                      Permission
                                                                          .photos]
                                                                  ?.isPermanentlyDenied ??
                                                              false ||
                                                                  status[Permission
                                                                          .storage]!
                                                                      .isPermanentlyDenied) {
                                                            Get.back();
                                                          } else {
                                                            Get.back();
                                                            editProfileController
                                                                .putImage(
                                                                    ImageSource
                                                                        .gallery);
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
                                              color: Color(0xFF364670),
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
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                floating: true,
                delegate: Delegate(
                    TabBar(
                      controller: _tabController,
                      padding: EdgeInsets.zero,
                      tabAlignment: TabAlignment.start,
                      labelPadding: const EdgeInsets.all(10),
                      indicatorColor: AppColors.buttonColor,
                      dividerColor: Color(0xFF364670),
                      labelColor: Colors.white,
                      unselectedLabelColor: Color(0xFF747C91),
                      indicatorSize: TabBarIndicatorSize.tab,
                      onTap: (value) {},
                      isScrollable: true,
                      indicatorWeight: 2.5,
                      labelStyle: interTextStyle.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: [
                        Tab(text: 'Business details'),
                        Tab(text: 'Representative details'),
                        Tab(text: 'Business owners'),
                      ],
                    ),
                    EdgeInsets.symmetric(horizontal: 20.0)),
              ),
            ];
          },
          body: Obx(
            () => TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                editProfileController.isTenantLoading.value
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(child: CircularProgressIndicator()),
                        ],
                      )
                    : _businessDetails(),
                editProfileController.isTenantLoading.value
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(child: CircularProgressIndicator()),
                        ],
                      )
                    : _representativeDetails(),
                editProfileController.isTenantLoading.value
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(child: CircularProgressIndicator()),
                        ],
                      )
                    : _businessOwners(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  KeyboardActionsConfig businessBuildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
              focusNode: editProfileController.legalBusinessNameNode),
          KeyboardActionsItem(
              focusNode: editProfileController.employerIdentificationNode),
          KeyboardActionsItem(
              focusNode: editProfileController.businessNameNode),
          KeyboardActionsItem(
              focusNode: editProfileController.businessPhoneNumberNode),
          KeyboardActionsItem(
              focusNode: editProfileController.businessWebsiteNode),
          KeyboardActionsItem(
              focusNode: editProfileController.businessAddress1Node),
          KeyboardActionsItem(
              focusNode: editProfileController.businessAddress2Node),
          KeyboardActionsItem(
              focusNode: editProfileController.businessCityNode),
          KeyboardActionsItem(
              focusNode: editProfileController.businessPostalCodeNode),
        ]);
  }

  Widget _businessDetails() {
    return Theme(
        data: keyboardToolbarTheme(context),
        child: KeyboardActions(
            tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
            config: businessBuildConfig(context),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Text(
                          'legalBusinessName'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.textWhiteColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 15.h, bottom: 8.h),
                          child: CustomTextFormField(
                            filled: editProfileController.isVerifiedUser.value,
                            fillColor: AppColors.dividerColor.withOpacity(0.45),
                            readOnly:
                                editProfileController.isVerifiedUser.value,
                            controller: editProfileController
                                .legalBusinessNameController.value,
                            // labelText: 'legalBusinessName'.tr + '*',
                            labelStyle: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            hintStyle: interTextStyle.copyWith(
                              color: AppColors.placeholderColor,
                              fontSize: 15.sp,
                            ),
                            maxLines: 1,
                            contentPadding: EdgeInsets.fromLTRB(12, 12, 12, 12),
                            focusNode:
                                editProfileController.legalBusinessNameNode,
                            errorStyle:
                                errorTextStyle.copyWith(fontSize: 14.sp),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            border: border,
                            enabledBorder: border,
                            focusedBorder: border,
                            textStyle: interTextStyle.copyWith(
                                color:
                                    editProfileController.isVerifiedUser.value
                                        ? Color(0xFF747C91)
                                        : Colors.white,
                                fontSize: 16.sp),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'pleaseEnterLegalBusinessName'.tr;
                              }
                              return null;
                            },
                          )),
                      SizedBox(height: 5.0.h),

                      Text(
                        'legalBusinessNote'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(height: 15.0.h),
                      Padding(
                        padding: EdgeInsets.only(top: 5.h),
                        child: Text(
                          'employerIdentificationNumber'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.textWhiteColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 15.h, bottom: 8.h),
                          child: CustomTextFormField(
                            filled: editProfileController.isVerifiedUser.value,
                            fillColor: AppColors.dividerColor.withOpacity(0.45),
                            readOnly:
                                editProfileController.isVerifiedUser.value,
                            controller: editProfileController
                                .legalBusinessIdentityController.value,
                            // labelText: 'employerIdentificationNumber'.tr + ' *',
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
                            focusNode: editProfileController
                                .employerIdentificationNode,
                            errorStyle:
                                errorTextStyle.copyWith(fontSize: 14.sp),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            border: border,
                            enabledBorder: border,
                            focusedBorder: border,
                            keyboardType: TextInputType.number,
                            textStyle: interTextStyle.copyWith(
                                color:
                                    editProfileController.isVerifiedUser.value
                                        ? Color(0xFF747C91)
                                        : Colors.white,
                                fontSize: 16.sp),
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
                          )),
                      SizedBox(height: 3.0.h),
                      Text(
                        'employerIdentificationNote'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 12.sp,
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.only(top: 15.h),
                        child: Text(
                          'businessName'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.textWhiteColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Padding(
                          padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
                          child: CustomTextFormField(
                            controller: editProfileController
                                .businessNameController.value,
                            filled: editProfileController.isVerifiedUser.value,
                            fillColor: AppColors.dividerColor.withOpacity(0.45),
                            readOnly:
                                editProfileController.isVerifiedUser.value,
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
                            focusNode: editProfileController.businessNameNode,
                            errorStyle:
                                errorTextStyle.copyWith(fontSize: 14.sp),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            border: border,
                            enabledBorder: border,
                            focusedBorder: border,
                            textStyle: interTextStyle.copyWith(
                                color:
                                    editProfileController.isVerifiedUser.value
                                        ? Color(0xFF747C91)
                                        : Colors.white,
                                fontSize: 16.sp),
                          )),

                      SizedBox(height: 9.0.h),
                      Text(
                        'businessNameNote'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.secondaryTextColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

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
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                        bottom: 2.h, left: 3.w, right: 3.w),
                                    child: Text(
                                        '+${editProfileController.country.value.phoneCode}',
                                        style: interTextStyle.copyWith(
                                            color: Color(0xFF747C91),
                                            fontSize: 16.sp))),
                              ],
                            ),
                          ),
                          controller:
                              editProfileController.phoneNumberController.value,
                          focusNode:
                              editProfileController.businessPhoneNumberNode,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          readOnly: true,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          filled: true,
                          errorBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10.h)),
                              borderSide: BorderSide(
                                width: 1.w,
                                color: Color(0xFF747C91),
                              )),
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          textStyle: interTextStyle.copyWith(
                              color: Color(0xFF747C91), fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            PhoneInputFormatter(
                              allowEndlessPhone: false,
                              defaultCountryCode: editProfileController
                                  .country.value.countryCode,
                            )
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterPhoneNumber'.tr;
                            }
                            if (isPhoneValid(value,
                                    defaultCountryCode: editProfileController
                                        .country.value.countryCode,
                                    allowEndlessPhone: false) ==
                                false) {
                              return 'pleaseEnterValidPhoneNumber'.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: Text(
                          'businessWebsite'.tr,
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
                          controller:
                              editProfileController.websiteController.value,
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: editProfileController.isVerifiedUser.value,
                          hintText: 'businessWebsite'.tr,
                          keyboardType: TextInputType.text,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          focusNode: editProfileController.businessWebsiteNode,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterBusinessWebsite'.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Divider(
                        height: 1,
                        color: AppColors.dividerColor,
                      ),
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
                              padding: const EdgeInsets.only(top: 8, left: 15),
                              child: Text(
                                  editProfileController.country.value.flagEmoji,
                                  style:
                                      interTextStyle.copyWith(fontSize: 28.sp)),
                            ),
                          ),
                          readOnly: true,
                          filled: true,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          controller:
                              editProfileController.countryController.value,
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
                          focusNode: editProfileController.addressNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10.h)),
                              borderSide: BorderSide(
                                width: 1.w,
                                color: AppColors.greyColor,
                              )),
                          focusedErrorBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10.h)),
                              borderSide: BorderSide(
                                width: 1.w,
                                color: AppColors.greyColor,
                              )),
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          textStyle: interTextStyle.copyWith(
                              color: AppColors.placeholderColor,
                              fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterCountry'.tr;
                            }
                            return null;
                          },
                        ),
                      ),

                      ///Address
                      Padding(
                        padding: EdgeInsets.only(top: 24.h),
                        child: Text(
                          'addressLine'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.textWhiteColor,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: CustomTextFormField(
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: editProfileController.isVerifiedUser.value,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          controller:
                              editProfileController.streetController.value,
                          hintText: 'addressLine'.tr,
                          keyboardType: TextInputType.multiline,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          focusNode: editProfileController.businessAddress1Node,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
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
                        padding: EdgeInsets.only(top: 12.h),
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
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: editProfileController.isVerifiedUser.value,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          controller:
                              editProfileController.streetControlle2.value,
                          hintText: 'addressLine2'.tr,
                          keyboardType: TextInputType.multiline,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          focusNode: editProfileController.businessAddress2Node,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                        ),
                      ),

                      /// Country

                      /// State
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
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: true,
                          onTap: () {
                            editProfileController.isVerifiedUser.value
                                ? {}
                                : stateBottomSheet();
                          },
                          controller:
                              editProfileController.stateController.value,
                          hintText: 'state'.tr,
                          keyboardType: TextInputType.text,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          suffix: SvgPicture.asset(
                            AppImages.dropdown,
                            color: editProfileController.isVerifiedUser.value
                                ? AppColors.greyColor
                                : Colors.white,
                            width: 20,
                          ),
                          focusNode: editProfileController.stateNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterState'.tr;
                            }
                            return null;
                          },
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
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: editProfileController.isVerifiedUser.value,
                          controller:
                              editProfileController.cityController.value,
                          hintText: 'city'.tr,
                          keyboardType: TextInputType.text,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          focusNode: editProfileController.businessCityNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'pleaseEnterCity'.tr;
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
                          filled: editProfileController.isVerifiedUser.value,
                          fillColor: AppColors.dividerColor.withOpacity(0.45),
                          readOnly: editProfileController.isVerifiedUser.value,
                          controller:
                              editProfileController.postalCodeController.value,
                          hintText: 'postalCode'.tr,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          hintStyle: interTextStyle.copyWith(
                            color: const Color(0xFF64748F),
                            fontSize: 15.sp,
                          ),
                          focusNode:
                              editProfileController.businessPostalCodeNode,
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          errorBorder: errorBorder,
                          focusedErrorBorder: focusedErrorBorder,
                          border: border,
                          enabledBorder: border,
                          focusedBorder: border,
                          // maxLength: 6,
                          textStyle: interTextStyle.copyWith(
                              color: editProfileController.isVerifiedUser.value
                                  ? Color(0xFF747C91)
                                  : Colors.white,
                              fontSize: 16.sp),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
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
                                top: 20.h, bottom: 16.h, left: 20, right: 20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      _handleBack();
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 12.0),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(50.0),
                                        border: Border.all(
                                            color: AppColors.whiteColor),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'cancel'.tr,
                                          style: interTextStyle.copyWith(
                                            color: AppColors.secondaryTextColor,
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
                                    onTap: () async {
                                      disposeKeyboard();
                                      editProfileController
                                          .putTenantForBusiness();
                                      authService.setShouldRefreshProfile(true);
                                      _handleBack();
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
                                          style: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 16.0.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      )
              ],
            )));
  }

  Widget _representativeDetails() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    'legalFirstName'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
                  child: CustomTextFormField(
                    controller:
                        editProfileController.legalFirstNameController.value,
                    hintText: 'legalFirstName'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterLegalFirstName'.tr;
                      }
                      return null;
                    },
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    'legalLastName'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
                  child: CustomTextFormField(
                    controller:
                        editProfileController.legalLastNameController.value,
                    hintText: 'legalLastName'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterLegalLastName'.tr;
                      }
                      return null;
                    },
                  ),
                ),
                Text(
                  'enterYourNameExactlyAsItIs'.tr,
                  style: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                /// Email Address
                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    'emailAddress'.tr,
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
                    maxLines: 1,
                    readOnly: true,
                    controller: editProfileController
                        .representativeEmailAddressController.value,
                    hintText: 'stevanowilliam@gmail.com',
                    keyboardType: TextInputType.emailAddress,
                    hintStyle: interTextStyle.copyWith(
                      color: Color(0xFF747C91),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: Color(0xFF747C91),
                        )),
                    focusNode: editProfileController.emailAddressNode,
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    'jobTitle'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
                  child: CustomTextFormField(
                    controller: editProfileController
                        .representativeJobTitleController.value,
                    labelText: 'jobTitle'.tr + '*',
                    // hintText: 'jobTitle'.tr + 'optional'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return ''.tr;
                      }
                      return null;
                    },
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    'dob'.tr,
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
                    controller: editProfileController.dobController.value,
                    hintText: 'dob'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    readOnly: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select your date of birth';
                      }
                      return null;
                    },
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                  ),
                ),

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
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(editProfileController.country.value.flagEmoji,
                              style: interTextStyle.copyWith(fontSize: 28.sp)),
                          Container(
                              height: 24, width: 1.w, color: Color(0xFF364670)),
                          Padding(
                            padding: EdgeInsets.only(
                                bottom: 2.h, left: 3.w, right: 3.w),
                            child: Text(
                                '+${editProfileController.country.value.phoneCode}',
                                style:
                                    interTextStyle.copyWith(fontSize: 16.sp)),
                          )
                        ],
                      ),
                    ),
                    controller: editProfileController
                        .representativePhoneNumberController.value,
                    focusNode: editProfileController.phoneNumberNode,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      PhoneInputFormatter(
                        allowEndlessPhone: false,
                        defaultCountryCode:
                            editProfileController.country.value.countryCode,
                      )
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterPhoneNumber'.tr;
                      }
                      if (isPhoneValid(value,
                              defaultCountryCode: editProfileController
                                  .country.value.countryCode,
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
                        padding: const EdgeInsets.only(top: 8, left: 15),
                        child: Text(
                            editProfileController.country.value.flagEmoji,
                            style: interTextStyle.copyWith(fontSize: 28.sp)),
                      ),
                    ),
                    readOnly: true,
                    filled: true,
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    controller: editProfileController.countryController.value,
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
                    focusNode: editProfileController.addressNode,
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: AppColors.greyColor,
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: AppColors.greyColor,
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 1.w,
                          color: AppColors.greyColor,
                        )),
                    textStyle: interTextStyle.copyWith(
                        color: AppColors.placeholderColor, fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterCountry'.tr;
                      }
                      return null;
                    },
                  ),
                ),

                ///Address
                Padding(
                  padding: EdgeInsets.only(top: 24.h),
                  child: Text(
                    'addressLine'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: CustomTextFormField(
                    maxLines: 5,
                    controller: editProfileController
                        .representativeStreetController.value,
                    hintText: 'addressLine'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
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
                  padding: EdgeInsets.only(top: 12.h),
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
                    maxLines: 5,
                    controller: editProfileController
                        .representativeStreetControlle2.value,
                    hintText: 'addressLine2'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                  ),
                ),

                /// Country

                /// State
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
                    controller: editProfileController
                        .representativeStateController.value,
                    hintText: 'state'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    suffix: SvgPicture.asset(
                      AppImages.dropdown,
                      color: AppColors.greyColor,
                      width: 20,
                    ),
                    focusNode: editProfileController.stateNode,
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterState'.tr;
                      }
                      return null;
                    },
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
                    controller: editProfileController
                        .representativeCityController.value,
                    hintText: 'city'.tr,
                    keyboardType: TextInputType.text,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    focusNode: editProfileController.cityNode,
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'pleaseEnterCity'.tr;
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
                    controller: editProfileController
                        .representativePostalCodeController.value,
                    hintText: 'postalCode'.tr,
                    keyboardType: TextInputType.number,
                    hintStyle: interTextStyle.copyWith(
                      color: const Color(0xFF64748F),
                      fontSize: 15.sp,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    focusNode: editProfileController.postalNode,
                    fillColor: AppColors.dividerColor.withOpacity(0.45),
                    filled: true,
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10.h)),
                        borderSide: BorderSide(
                          width: 4.w,
                          color: Color(0xFF747C91),
                        )),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    readOnly: true,
                    textStyle: interTextStyle.copyWith(
                        color: Color(0xFF747C91), fontSize: 16.sp),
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

                /// Buttons
              ],
            ),
          ),
          SizedBox(
            height: 25,
          ),
        ],
      ),
    );
  }

  Widget _businessOwners() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 32.0.h),
                        Text('dueToRegulatory'.tr,
                            style: interTextStyle.copyWith(
                                color: AppColors.secondaryTextColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                height: 1.4)),
                        SizedBox(height: 16.0.h),
                        Text(
                          'pleaseAddAnyIndividual'.tr,
                          style: interTextStyle.copyWith(
                              color: AppColors.secondaryTextColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.4),
                        ),
                        SizedBox(height: 16.0.h),
                        RichText(
                          text: TextSpan(
                            text: 'please'.tr + ' ',
                            style: interTextStyle.copyWith(
                                color: AppColors.secondaryTextColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                height: 1.4),
                            children: <TextSpan>[
                              TextSpan(
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    openMailComposer(
                                        GlobalConstant.contactUsEmailId);
                                  },
                                text: 'contactSupport'.tr + ' ',
                                style: interTextStyle.copyWith(
                                    color: AppColors.lightPurpleColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4),
                              ),
                              TextSpan(
                                text: 'makeChangesToRepresentative'.tr,
                                style: interTextStyle.copyWith(
                                    color: AppColors.secondaryTextColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 0.0.h),
                        Obx(() => ListView.separated(
                              itemCount: editProfileController
                                  .selectedOwnersList.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(top: 16.h),
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (context, index) => Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.h),
                                      color: const Color(0xFF6154FD)
                                          .withOpacity(0.2)),
                                  padding: EdgeInsets.all(12.w),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: editProfileController
                                                                .selectedOwnersList[
                                                            index]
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
                                                  '${editProfileController.selectedOwnersList[index]['first_name'].toString().toUpperCase()} ${editProfileController.selectedOwnersList[index]['last_name'].toString().toUpperCase()}'
                                                      .trim()),
                                              style: interTextStyle.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 16.0.sp,
                                                  color: AppColors
                                                      .lightPurpleColor,
                                                  height: 1.5),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12.0.w),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            editProfileController.selectedOwnersList[
                                                                index][
                                                            'relationship_options']
                                                        ['is_representative'] ==
                                                    true
                                                ? Padding(
                                                    padding:
                                                        const EdgeInsets.only(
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
                                                              BorderRadius
                                                                  .circular(
                                                                      25)),
                                                      child: Text(
                                                        'representative'.tr,
                                                        style: interTextStyle
                                                            .copyWith(
                                                                color: AppColors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize:
                                                                    12.sp),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox.shrink(),
                                            RichText(
                                              text: TextSpan(children: [
                                                TextSpan(
                                                  text:
                                                      '${editProfileController.selectedOwnersList[index]['first_name']} ${editProfileController.selectedOwnersList[index]['last_name']}'
                                                          .trim(),
                                                  style:
                                                      interTextStyle.copyWith(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 14.0.sp,
                                                          color: Colors.white,
                                                          height: 1.4),
                                                ),
                                                TextSpan(
                                                    text: editProfileController
                                                                .selectedOwnersList[
                                                                    index]
                                                                    ['relationship_options']
                                                                    [
                                                                    'percent_ownership']
                                                                .toString() ==
                                                            'null'
                                                        ? ''
                                                        : ' (Owns ${double.parse(editProfileController.selectedOwnersList[index]['relationship_options']['percent_ownership'].toString())}%)',
                                                    style: interTextStyle.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 14.0.sp,
                                                        color: AppColors
                                                            .secondaryTextColor,
                                                        height: 1.4)),
                                              ]),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 5.0),
                                              child: Text(
                                                editProfileController
                                                    .selectedOwnersList[index]
                                                        ['email']
                                                    .toString(),
                                                style: interTextStyle.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12.0.sp,
                                                    color: AppColors
                                                        .secondaryTextColor,
                                                    height: 1.3),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 12.0.w),
                                    ],
                                  )),
                            )),
                        SizedBox(height: 20.0.h),
                        editProfileController.isVerifiedUser.value
                            ? SizedBox.shrink()
                            : Obx(() => InkWell(
                                  splashColor: Colors.transparent,
                                  onTap: () {
                                    editProfileController
                                        .ownerFirstNameController
                                        .value
                                        .text = '';
                                    editProfileController
                                        .ownerLastNameController
                                        .value
                                        .text = '';
                                    editProfileController
                                        .ownerEmailController.value.text = '';
                                    editProfileController
                                        .ownerShareController.value.text = '';

                                    if (editProfileController
                                                .selectedOwnersList.length >
                                            0 &&
                                        editProfileController
                                            .isRepresentativeAdded()) {
                                      addBusinessOwnerBottomSheet();
                                    } else {
                                      selectBusinessOwnerBottomSheet();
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
                                          padding:
                                              const EdgeInsets.only(left: 10),
                                          child: Text(
                                            editProfileController
                                                        .selectedOwnersList
                                                        .length >
                                                    0
                                                ? 'addAnotherOwner'.tr
                                                : 'addBusinessOwner'.tr,
                                            style: interTextStyle.copyWith(
                                                color:
                                                    AppColors.lightPurpleColor,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.bold,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor:
                                                    AppColors.lightPurpleColor),
                                          )),
                                    ],
                                  ),
                                )),
                        // SizedBox(height: 100.0.h),
                      ],
                    ),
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
            : Column(children: [
                Divider(
                  height: 1,
                  color: AppColors.dividerColor,
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: 20.h, bottom: 16.h, left: 20, right: 20),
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
                              borderRadius: BorderRadius.circular(50.0),
                              border: Border.all(color: AppColors.whiteColor),
                            ),
                            child: Center(
                              child: Text(
                                'cancel'.tr,
                                style: interTextStyle.copyWith(
                                  color: AppColors.secondaryTextColor,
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
                          onTap: () async {
                            if (editProfileController.checkOwnersList.length !=
                                editProfileController
                                    .selectedOwnersList.length) {
                              disposeKeyboard();
                              editProfileController.putTenantForBusiness();
                              authService.setShouldRefreshProfile(true);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.only(top: 12.0, bottom: 12.0),
                            decoration: BoxDecoration(
                              color: editProfileController
                                          .checkOwnersList.length ==
                                      editProfileController
                                          .selectedOwnersList.length
                                  ? AppColors.disableButtonColor
                                  : AppColors.buttonColor,
                              borderRadius: BorderRadius.circular(50.0),
                            ),
                            child: Center(
                              child: Text(
                                'save'.tr,
                                style: interTextStyle.copyWith(
                                  color: editProfileController
                                              .checkOwnersList.length ==
                                          editProfileController
                                              .selectedOwnersList.length
                                      ? AppColors.fontDisable
                                      : Colors.white,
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
              ])
      ],
    );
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

  addBusinessOwnerBottomSheet() {
    editProfileController.isOwnerDataValid.value = true;
    return Get.bottomSheet(
      isScrollControlled: true,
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
        child: Obx(() => GestureDetector(
              onTap: () => disposeKeyboard(),
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFF1D2335),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0),
                  ),
                ),
                child: SingleChildScrollView(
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
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              editProfileController.ownerFirstNameController
                                      .value.text.isEmpty
                                  ? 'addAnOwner'.tr
                                  : 'Edit an owner',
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
                                  key: editProfileController.addOwnerKey,
                                  child: Column(
                                    children: [
                                      CustomTextFormField(
                                        controller: editProfileController
                                            .ownerFirstNameController.value,
                                        labelText: 'legalFirstName'.tr + '*',
                                        labelStyle: interTextStyle.copyWith(
                                          color: AppColors.secondaryTextColor,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        focusNode: editProfileController
                                            .ownerFirstNameNode,
                                        errorStyle: errorTextStyle.copyWith(
                                            fontSize: 16.sp),
                                        errorBorder: errorBorder,
                                        focusedErrorBorder: focusedErrorBorder,
                                        border: border,
                                        enabledBorder: border,
                                        focusedBorder: border,
                                        keyboardType: TextInputType.text,
                                        textStyle: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 16.sp),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'pleaseEnterLegalFirstName'
                                                .tr;
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: 20.0.h),
                                      CustomTextFormField(
                                        controller: editProfileController
                                            .ownerLastNameController.value,
                                        focusNode: editProfileController
                                            .ownerLastNameNode,
                                        labelText: 'legalLastName'.tr + '*',
                                        labelStyle: interTextStyle.copyWith(
                                          color: AppColors.secondaryTextColor,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        errorStyle: errorTextStyle.copyWith(
                                            fontSize: 16.sp),
                                        errorBorder: errorBorder,
                                        focusedErrorBorder: focusedErrorBorder,
                                        border: border,
                                        enabledBorder: border,
                                        focusedBorder: border,
                                        keyboardType: TextInputType.text,
                                        textStyle: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 16.sp),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'pleaseEnterLegalLastName'
                                                .tr;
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
                                        controller: editProfileController
                                            .ownerEmailController.value,
                                        focusNode: editProfileController
                                            .ownerEmailNode,
                                        labelText: 'email'.tr + '*',
                                        labelStyle: interTextStyle.copyWith(
                                          color: AppColors.secondaryTextColor,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        errorStyle: errorTextStyle.copyWith(
                                            fontSize: 16.sp),
                                        errorBorder: errorBorder,
                                        focusedErrorBorder: focusedErrorBorder,
                                        border: border,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textCapitalization:
                                            TextCapitalization.none,
                                        textStyle: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 16.sp),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'pleaseEnterEmail'.tr;
                                          } else if (value.isValidEmail() ==
                                              false) {
                                            return 'pleaseEnterValidEmail'.tr;
                                          } else if (editProfileController
                                              .isRepresentativeExists(
                                                  email: value.trim())) {
                                            return 'anOwnerAlreadyExists'.tr;
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: 20.0.h),
                                      CustomTextFormField(
                                        controller: editProfileController
                                            .ownerShareController.value,
                                        focusNode: editProfileController
                                            .ownerShareNode,
                                        textInputAction: TextInputAction.done,
                                        labelText:
                                            'ownerSharePercentage'.tr + '*',
                                        labelStyle: interTextStyle.copyWith(
                                          color: AppColors.secondaryTextColor,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        errorStyle: errorTextStyle.copyWith(
                                            fontSize: 16.sp),
                                        errorBorder: errorBorder,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(RegExp(
                                              r'[0-9.]')), // Allow digits and a decimal point
                                        ],
                                        focusedErrorBorder: focusedErrorBorder,
                                        border: border,
                                        keyboardType: TextInputType.number,
                                        textCapitalization:
                                            TextCapitalization.none,
                                        textStyle: interTextStyle.copyWith(
                                            color: Colors.white,
                                            fontSize: 16.sp),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'pleaseEnterSharePercentage'
                                                .tr;
                                          } else if (double.parse(
                                                  editProfileController
                                                      .isPercentageValue(
                                                          percentage:
                                                              value.trim())
                                                      .toString()) >=
                                              100.00) {
                                            return 'pleaseValidSharePercentage'
                                                .tr;
                                          } else {
                                            return null;
                                          }
                                        },
                                      ),
                                      SizedBox(height: 15.0.h),
                                    ],
                                  )),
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
                                  editProfileController.clearAddOwnerFields();
                                  editProfileController.isTermsAccepted.value =
                                      false;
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
                                  editProfileController.isOwnerDataValid.value =
                                      editProfileController
                                          .addOwnerKey.currentState!
                                          .validate();
                                  if (editProfileController
                                      .isOwnerDataValid.isTrue) {
                                    Get.back();
                                    if (editProfileController
                                        .isTermsAccepted.isTrue) {
                                      editProfileController
                                          .updateOwnerAsRepresentative();
                                    }
                                    editProfileController.addOwner();
                                    editProfileController.clearAddOwnerFields();
                                    editProfileController
                                        .isTermsAccepted.value = false;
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
                                      'add'.tr,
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
                  ),
                ),
              ),
            )),
      ),
    );
  }

  selectBusinessOwnerBottomSheet() {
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
                itemCount: editProfileController.businessOwnersList.length,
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
                    editProfileController.addOwner(
                        isForRepresentative: true, index: index);
                  },
                  child: Row(
                    children: [
                      Text(
                        '${editProfileController.businessOwnersList[index]['first_name']} ${editProfileController.businessOwnersList[index]['last_name']}',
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
                    addBusinessOwnerBottomSheet();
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
                          'addSomeoneNew'.tr,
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
                                    Get.back();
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
}
