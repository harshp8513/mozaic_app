import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/string_extendtions.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/network/controllers/invitation_view_controller.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class InvitationView extends StatefulWidget {
  const InvitationView({super.key});

  @override
  State<InvitationView> createState() => _InvitationViewState();
}

class _InvitationViewState extends State<InvitationView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'InvitationView');
  }

  InvitationViewController controller = Get.put(InvitationViewController());
  final authService = Get.find<AuthenticationService>();
  final c = Get.put(InvitationViewController());

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: AppColors.keyboardToolbar,
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            focusNode: c.nameNode,
          ),
          KeyboardActionsItem(
            focusNode: c.emailNode,
          )
        ]);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        body: Column(
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              bottomSafeArea: false,
              padding: EdgeInsets.only(
                top: 10.0.h,
                left: 20.w,
                right: 20.w,
                bottom: 20.0.h,
              ),
              leadingWidget: GestureDetector(
                onTap: () {
                  Get.back();
                },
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
                'inviteContact'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailingWidget: SizedBox(
                height: 30.w,
                width: 30.w,
              ),
            ),
            SizedBox(height: 20.0.h),
            Form(
              key: controller.formKey.value,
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
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Focus(
                              onFocusChange: (value) {
                                controller.isNameFieldFocused.value = value;
                              },
                              child: Obx(
                                () => TextFormField(
                                  textInputAction: TextInputAction.next,
                                  controller: controller.nameController.value,
                                  cursorColor: Colors.white,
                                  onFieldSubmitted: (value) {
                                    FocusScope.of(context)
                                        .requestFocus(c.emailNode);
                                  },
                                  keyboardType: TextInputType.text,
                                  style: interTextStyle.copyWith(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  focusNode: c.nameNode,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF364670),
                                        width: 2.0,
                                      ),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    hintText: 'name'.tr,
                                    labelText: 'name'.tr,
                                    labelStyle: interTextStyle.copyWith(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: controller.isNameFieldFocused.value
                                          ? AppColors.buttonColor
                                          : Color(0xFF747C91),
                                    ),
                                    hintStyle: interTextStyle.copyWith(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF747C91),
                                    ),
                                    prefixIcon: const Icon(
                                      CupertinoIcons.person,
                                      color: Colors.white,
                                    ),
                                    contentPadding: EdgeInsets.fromLTRB(
                                        16.0.w, 8.0.h, 6.0.w, 8.0.h),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Color(0xFF364670), width: 2.0),
                                      borderRadius:
                                          BorderRadius.circular(8.0.w),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: AppColors.buttonColor,
                                          width: 2.0),
                                      borderRadius:
                                          BorderRadius.circular(8.0.w),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    controller.name.value = value;
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'pleaseEnterName'.tr;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 24.0.h),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Focus(
                              onFocusChange: (value) {
                                controller.isEmailFieldFocused.value = value;
                              },
                              child: Obx(
                                () => TextFormField(
                                  onFieldSubmitted: (value) async {
                                    if (controller.formKey.value.currentState!
                                        .validate()) {
                                      if (authService.user.value.name !=
                                          controller.emailController.value.text
                                              .toLowerCase()) {
                                        disposeKeyboard();
                                        await controller.inviteUser(
                                          name: controller
                                              .nameController.value.text,
                                          email: controller
                                              .emailController.value.text,
                                        );
                                      } else {
                                        Toast.warningToast(
                                            message:
                                                'youCantUserYourOwnEmailAddress'
                                                    .tr);
                                      }
                                    } else {
                                      if (controller
                                          .nameController.value.text.isEmpty) {
                                        c.nameNode.requestFocus();
                                      } else {
                                        c.emailNode.requestFocus();
                                      }
                                    }
                                  },
                                  textInputAction: TextInputAction.done,
                                  controller: controller.emailController.value,
                                  cursorColor: Colors.white,
                                  keyboardType: TextInputType.emailAddress,
                                  style: interTextStyle.copyWith(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  focusNode: c.emailNode,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF364670),
                                        width: 2.0,
                                      ),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    hintText: 'email'.tr,
                                    labelText: 'email'.tr,
                                    labelStyle: interTextStyle.copyWith(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          controller.isEmailFieldFocused.value
                                              ? AppColors.buttonColor
                                              : Color(0xFF747C91),
                                    ),
                                    hintStyle: interTextStyle.copyWith(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF747C91),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                      color: Colors.white,
                                    ),
                                    contentPadding: EdgeInsets.fromLTRB(
                                        16.0.w, 8.0.h, 6.0.w, 8.0.h),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Color(0xFF364670), width: 2.0),
                                      borderRadius:
                                          BorderRadius.circular(8.0.w),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: AppColors.buttonColor,
                                          width: 2.0),
                                      borderRadius:
                                          BorderRadius.circular(8.0.w),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    controller.email.value = value;
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'pleaseEnterEmail'.tr;
                                    } else if (value.isValidEmail() == false) {
                                      return 'pleaseEnterValidEmail'.tr;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Spacer(),
            Obx(
              () => Padding(
                  padding: EdgeInsets.only(
                    top: 20.0,
                    left: 20.0,
                    right: 20.0,
                    bottom: controller.isNameFieldFocused.value ||
                            controller.isEmailFieldFocused.value
                        ? 55.0.h
                        : 20.0.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'invitationConfirmation'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                      SizedBox(height: 12.w),
                      CustomButton(
                        height: 50.0.h,
                        borderSide: BorderSide.none,
                        buttonLabel: '',
                        backgroundColor: controller.email.value.isNotEmpty &&
                                controller.name.value.isNotEmpty
                            ? AppColors.buttonColor
                            : AppColors.disableButtonColor,
                        onPressed: () async {
                          if (controller.formKey.value.currentState!
                              .validate()) {
                            if (authService.user.value.name !=
                                controller.emailController.value.text
                                    .toLowerCase()) {
                              disposeKeyboard();
                              await controller.inviteUser(
                                name: controller.nameController.value.text,
                                email: controller.emailController.value.text,
                              );
                            } else {
                              Toast.warningToast(
                                  message: 'youCantUserYourOwnEmailAddress'.tr);
                            }
                          } else {
                            if (controller.nameController.value.text.isEmpty) {
                              c.nameNode.requestFocus();
                            } else {
                              c.emailNode.requestFocus();
                            }
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'sendInvitation'.tr,
                              style: customButtonTextStyle.copyWith(
                                fontSize: 16.0.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8.0.w),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 24.0.sp,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
