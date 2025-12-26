import 'dart:collection';

import 'package:country_flags/country_flags.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/home/widget/common_widgets.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/modules/waitlist/apply_waitlist_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:mozaic/app/data/storage_key.dart';

import '../../services/authentication_service/authentication_service.dart';

typedef MenuEntry = DropdownMenuEntry<String>;
typedef ContryEntry = DropdownMenuEntry<String>;

class ApplyWaitlistView extends StatefulWidget {
  const ApplyWaitlistView({Key? key}) : super(key: key);

  @override
  State<ApplyWaitlistView> createState() => _ApplyWaitlistViewState();
}

class _ApplyWaitlistViewState extends State<ApplyWaitlistView>
    with SingleTickerProviderStateMixin {
  final authService = Get.find<AuthenticationService>();
  ApplyWaitlistController c = Get.put(ApplyWaitlistController());

  late final List<String> socialList;
  late final List<MenuEntry> socialEntries;
  late final List<String> companyType;
  late final List<ContryEntry> companyEntries;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ApplyWaitlistView');
    _loadEmail();
    socialList = <String>[
      'Digital Creator',
      'Gamer',
      'Influencer',
      'Musician',
      'Podcaster',
      'Streamer',
      'YouTuber',
    ];
    socialEntries = UnmodifiableListView<MenuEntry>(
      socialList.map((String name) => MenuEntry(value: name, label: name)),
    );
    c.creatorTypeSelection = socialList.first;

    companyType = <String>[
      // 'Label',
      'Distributor',
      'Agency',
      'Creator Platform',
      'Production',
      'Management',
      'Licensing'
    ];
    companyEntries = UnmodifiableListView<ContryEntry>(
      companyType.map((String name) => ContryEntry(value: name, label: name)),
    );
    c.companyTypeSelection = companyType.first;
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);
  }

  void _loadEmail() async {
    String? email =
        await authService.storage.readString(StorageKey.waitListEmail);
    if (email != null && email.isNotEmpty) {
      c.emailController.value.text = email;
      Log.d('email :: $email');
    }
  }

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: AppColors.keyboardToolbar,
      nextFocus: true,
      actions: [
        KeyboardActionsItem(focusNode: c.emailNode),
        KeyboardActionsItem(focusNode: c.channelNode),
      ],
    );
  }

  KeyboardActionsConfig _buildConfig2(BuildContext context) {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: AppColors.keyboardToolbar,
      nextFocus: true,
      actions: [
        KeyboardActionsItem(focusNode: c.emailNode),
        KeyboardActionsItem(focusNode: c.companyNameNode),
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _important() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'waitlistPrivacyPolicy'.tr,
        style: interTextStyle.copyWith(
          fontSize: 12.sp,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryTextColor,
        ),
        children: <TextSpan>[
          TextSpan(
            text: 'termsofService'.tr + ' ',
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                openLink(GlobalConstant.webUrl, GlobalConstant.termsOfService);
              },
          ),
          TextSpan(
            text: 'and'.tr + ' ',
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: 'privacyPolicy'.tr + ' ',
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                openLink(GlobalConstant.webUrl, GlobalConstant.privacyPolicy);
              },
          ),
        ],
      ),
    );
  }

  Widget getLoaderBack(bool isLoading) {
    return isLoading
        ? Positioned.fill(
            child: ModalBarrier(
              color: Colors.black.withOpacity(0.8),
              dismissible: false,
            ),
          )
        : const SizedBox.shrink();
  }

  Widget getLoader(bool isLoading) {
    return isLoading
        ? Positioned.fill(
            child: Center(child: CircularProgressIndicator()),
          )
        : const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Expanded(
                  child: Theme(
                    data: keyboardToolbarTheme(context),
                    child: KeyboardActions(
                      tapOutsideBehavior: TapOutsideBehavior.translucentDismiss,
                      config: c.isCreator.value
                          ? _buildConfig(context)
                          : _buildConfig2(context),
                      child: Center(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                onPressed: () {
                                  authService.logout();
                                },
                                icon: SizedBox(
                                  height: 30.w,
                                  width: 30.w,
                                  child: Image.asset(
                                    AppImages.back,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                typeTab(
                                  controller: _tabController,
                                  tabs: [
                                    Tab(text: 'creator'.tr),
                                    Tab(text: 'business'.tr),
                                  ],
                                  onTap: (val) {
                                    // Log.d(
                                    //     'email :: ${c.emailController.value.text}');

                                    if (val == 0 && c.isCreator.value ||
                                        val == 1 && !c.isCreator.value) return;
                                    c.waitListFormKey.value.currentState!
                                        .reset();
                                    _loadEmail();

                                    if (val == 1) {
                                      setState(() {
                                        c.isCreator.value = false;
                                      });
                                    } else {
                                      setState(() {
                                        c.isCreator.value = true;
                                      });
                                    }
                                    c.channelHandleController.value.text = '';
                                    c.companyNameController.value.text = '';
                                    c.creatorTypeSelection = socialList.first;
                                    c.companyTypeSelection = companyType.first;
                                  },
                                ),
                                SizedBox(height: 40.0.h),
                                Text(
                                  'applyForPrivatePreview'.tr,
                                  textAlign: TextAlign.center,
                                  style: interTextStyle.copyWith(
                                    fontSize: 24.0.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFCED4E8),
                                  ),
                                ),
                                Text(
                                  'waitlistRequestMessage'.tr,
                                  textAlign: TextAlign.center,
                                  style: interTextStyle.copyWith(
                                    fontSize: 14.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFCED4E8),
                                  ),
                                ),
                                SizedBox(height: 40.0.h),
                                Form(
                                  key: c.waitListFormKey.value,
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 20.0),
                                        CustomTextFormField(
                                          controller: c.emailController.value,
                                          textInputAction: TextInputAction.next,
                                          textCapitalization:
                                              TextCapitalization.none,
                                          labelText: 'email'.tr,
                                          focusNode: c.emailNode,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          // onChanged: (value) {
                                          //   c.waitListFormKey.value.currentState
                                          //       ?.validate();
                                          // },
                                          errorStyle: errorTextStyle.copyWith(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          readOnly: true,
                                          enabled: false,
                                          errorBorder: errorBorder,
                                          focusedErrorBorder:
                                              focusedErrorBorder,
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF364670),
                                              width: 2.0,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF364670),
                                              width: 2.0,
                                            ),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8.0),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF364670),
                                              width: 2.0,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'pleaseEnterValidEmail'.tr;
                                            } else if (!value.isValidEmail()) {
                                              return 'pleaseEnterValidEmail'.tr;
                                            }
                                            return null;
                                          },
                                          labelStyle: interTextStyle.copyWith(
                                            color: AppColors.secondaryTextColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(height: 24.0),
                                        Stack(
                                          children: [
                                            CustomTextFormField(
                                              controller:
                                                  c.simpleBackground.value,
                                              labelText: 'Country',
                                              readOnly: true,
                                              labelStyle:
                                                  interTextStyle.copyWith(
                                                color: AppColors
                                                    .secondaryTextColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Positioned(
                                              left: 10.0,
                                              top: 15.0,
                                              right: 20,
                                              child: SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width -
                                                    20,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    openCountryPicker(context,
                                                        (country) {
                                                      Log.d(
                                                          'openCountryPicker :: $country');
                                                      setState(() {
                                                        c.country.value =
                                                            country;
                                                      });
                                                    });
                                                  },
                                                  child: Container(
                                                    width: 350.w,
                                                    color: Colors.transparent,
                                                    padding: EdgeInsets.only(
                                                        left: 10.w),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceAround,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(1.0),
                                                          decoration:
                                                              const BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: Colors.white,
                                                          ),
                                                          child: CountryFlag
                                                              .fromCountryCode(
                                                            c.country.value
                                                                .countryCode,
                                                            height: 26.0,
                                                            width: 26.0,
                                                            shape:
                                                                const Circle(),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 8.0),
                                                        Container(
                                                          height: 24,
                                                          width: 1.w,
                                                          color: const Color(
                                                              0xFF364670),
                                                        ),
                                                        const SizedBox(
                                                            width: 8.0),
                                                        Expanded(
                                                          child: Text(
                                                            c.country.value
                                                                .displayNameNoCountryCode
                                                                .split(' (')[0],
                                                            style:
                                                                interTextStyle
                                                                    .copyWith(
                                                              fontSize: 16.sp,
                                                            ),
                                                          ),
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .keyboard_arrow_down_outlined,
                                                          size: 24.sp,
                                                          color: AppColors
                                                              .secondaryTextColor,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 24.0),
                                        c.isCreator.value
                                            ? Stack(
                                                children: [
                                                  CustomTextFormField(
                                                    controller: c
                                                        .simpleBackground.value,
                                                    labelText:
                                                        'PrimarySocial'.tr,
                                                    labelStyle:
                                                        interTextStyle.copyWith(
                                                      color: AppColors
                                                          .secondaryTextColor,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    validator: (value) {},
                                                  ),
                                                  Positioned(
                                                    left: 0.0,
                                                    top: 10.0,
                                                    right: 0.0,
                                                    child: SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width -
                                                              20,
                                                      child: DropdownButton2<
                                                          String>(
                                                        value: c
                                                            .creatorTypeSelection,
                                                        onChanged:
                                                            (String? newValue) {
                                                          setState(() {
                                                            c.creatorTypeSelection =
                                                                newValue!;
                                                          });
                                                        },
                                                        isExpanded: true,
                                                        buttonStyleData:
                                                            ButtonStyleData(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            color: Colors
                                                                .transparent,
                                                          ),
                                                          height: 35,
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 20.w),
                                                          width:
                                                              double.maxFinite,
                                                          overlayColor:
                                                              MaterialStateProperty
                                                                  .all(Colors
                                                                      .transparent),
                                                        ),
                                                        dropdownStyleData:
                                                            DropdownStyleData(
                                                          maxHeight: 300,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            color: AppColors
                                                                .surfaceBackground,
                                                            border: Border.all(
                                                              color: AppColors
                                                                  .dividerColor,
                                                              width: 2.0,
                                                            ),
                                                          ),
                                                          offset: const Offset(
                                                              0, 0),
                                                          padding:
                                                              EdgeInsets.zero,
                                                          scrollbarTheme:
                                                              ScrollbarThemeData(
                                                            radius: const Radius
                                                                .circular(40),
                                                            thickness:
                                                                MaterialStateProperty
                                                                    .all(6),
                                                            thumbVisibility:
                                                                MaterialStateProperty
                                                                    .all(true),
                                                          ),
                                                        ),
                                                        menuItemStyleData:
                                                            const MenuItemStyleData(
                                                          height: 40,
                                                          padding:
                                                              EdgeInsets.zero,
                                                        ),
                                                        iconStyleData:
                                                            const IconStyleData(
                                                          icon: Icon(Icons
                                                              .keyboard_arrow_down_outlined),
                                                          iconSize: 24,
                                                          iconEnabledColor:
                                                              Colors.white,
                                                        ),
                                                        items: socialEntries.map<
                                                                DropdownMenuItem<
                                                                    String>>(
                                                            (MenuEntry entry) {
                                                          return DropdownMenuItem<
                                                              String>(
                                                            value: entry.value,
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal:
                                                                    16.0,
                                                                vertical: 8.0,
                                                              ),
                                                              child: Text(
                                                                entry.label,
                                                                style:
                                                                    interTextStyle
                                                                        .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        style: interTextStyle
                                                            .copyWith(
                                                          color: Colors.white,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                        underline:
                                                            const SizedBox(),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Stack(
                                                children: [
                                                  CustomTextFormField(
                                                    controller: c
                                                        .simpleBackground.value,
                                                    labelText: 'companyType'.tr,
                                                    labelStyle:
                                                        interTextStyle.copyWith(
                                                      color: AppColors
                                                          .secondaryTextColor,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  Positioned(
                                                    left: 0.0,
                                                    top: 10.0,
                                                    right: 0.0,
                                                    child: SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width -
                                                              20,
                                                      child: DropdownButton2<
                                                          String>(
                                                        value: c
                                                            .companyTypeSelection,
                                                        onChanged:
                                                            (String? newValue) {
                                                          setState(() {
                                                            c.companyTypeSelection =
                                                                newValue!;
                                                          });
                                                        },
                                                        isExpanded: true,
                                                        buttonStyleData:
                                                            ButtonStyleData(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            color: Colors
                                                                .transparent,
                                                          ),
                                                          height: 35,
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 20.w),
                                                          width:
                                                              double.maxFinite,
                                                          overlayColor:
                                                              MaterialStateProperty
                                                                  .all(Colors
                                                                      .transparent),
                                                        ),
                                                        dropdownStyleData:
                                                            DropdownStyleData(
                                                          maxHeight: 300,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            color: AppColors
                                                                .surfaceBackground,
                                                            border: Border.all(
                                                              color: AppColors
                                                                  .dividerColor,
                                                              width: 2.0,
                                                            ),
                                                          ),
                                                          offset: const Offset(
                                                              0, 0),
                                                          padding:
                                                              EdgeInsets.zero,
                                                          scrollbarTheme:
                                                              ScrollbarThemeData(
                                                            radius: const Radius
                                                                .circular(40),
                                                            thickness:
                                                                MaterialStateProperty
                                                                    .all(6),
                                                            thumbVisibility:
                                                                MaterialStateProperty
                                                                    .all(true),
                                                          ),
                                                        ),
                                                        menuItemStyleData:
                                                            const MenuItemStyleData(
                                                          height: 40,
                                                          padding:
                                                              EdgeInsets.zero,
                                                        ),
                                                        iconStyleData:
                                                            const IconStyleData(
                                                          icon: Icon(Icons
                                                              .keyboard_arrow_down_outlined),
                                                          iconSize: 24,
                                                          iconEnabledColor:
                                                              Colors.white,
                                                        ),
                                                        items: companyEntries.map<
                                                                DropdownMenuItem<
                                                                    String>>(
                                                            (ContryEntry
                                                                entry) {
                                                          return DropdownMenuItem<
                                                              String>(
                                                            value: entry.value,
                                                            child: Container(
                                                              width: double
                                                                  .infinity,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal:
                                                                    16.0,
                                                                vertical: 8.0,
                                                              ),
                                                              child: Text(
                                                                entry.label,
                                                                style:
                                                                    interTextStyle
                                                                        .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        }).toList(),
                                                        style: interTextStyle
                                                            .copyWith(
                                                          color: Colors.white,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                        underline:
                                                            const SizedBox(),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                        SizedBox(height: 24.0),
                                        c.isCreator.value
                                            ? CustomTextFormField(
                                                controller: c
                                                    .channelHandleController
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.done,
                                                textCapitalization:
                                                    TextCapitalization.none,
                                                focusNode: c.channelNode,
                                                labelText: 'channelHandle'.tr,
                                                errorStyle:
                                                    errorTextStyle.copyWith(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                errorBorder: errorBorder,
                                                focusedErrorBorder:
                                                    focusedErrorBorder,
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                labelStyle:
                                                    interTextStyle.copyWith(
                                                  color: AppColors
                                                      .secondaryTextColor,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.trim().isEmpty) {
                                                    return 'Please enter your channel handle';
                                                  }
                                                  return null;
                                                },
                                              )
                                            : CustomTextFormField(
                                                controller: c
                                                    .companyNameController
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.done,
                                                textCapitalization:
                                                    TextCapitalization.none,
                                                labelText: 'companyName'.tr,
                                                focusNode: c.companyNameNode,
                                                errorStyle:
                                                    errorTextStyle.copyWith(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                errorBorder: errorBorder,
                                                focusedErrorBorder:
                                                    focusedErrorBorder,
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8.0),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF364670),
                                                    width: 2.0,
                                                  ),
                                                ),
                                                labelStyle:
                                                    interTextStyle.copyWith(
                                                  color: AppColors
                                                      .secondaryTextColor,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.trim().isEmpty) {
                                                    return 'Please enter the company name';
                                                  }
                                                  return null;
                                                },
                                              ),
                                        SizedBox(height: 24.0),
                                        CustomButton(
                                          width: double.infinity,
                                          height: 48.h,
                                          elevation: 0,
                                          borderSide:
                                              const BorderSide(width: 0),
                                          buttonLabel: 'applyNow'.tr,
                                          onPressed: () async {
                                            if (c.waitListFormKey.value
                                                    .currentState
                                                    ?.validate() ??
                                                false) {
                                              c.applyWaitList();
                                            }
                                          },
                                          child: Center(
                                            child: Text(
                                              'applyNow'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w700,
                                                height: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 20.0),
                                      ],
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
                ),
                MediaQuery.of(context).viewInsets.bottom == 0
                    ? _important()
                    : const SizedBox.shrink(),
                SizedBox(height: 24.0.h),
              ],
            ),
          ),
          Obx(() => getLoaderBack(c.isLoading.value)),
          Obx(() => getLoader(c.isLoading.value)),
        ],
      ),
    );
  }
}
