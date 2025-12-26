
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/account/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/user_account_view/controllers/set_payment_methods_controller.dart';
import 'package:mozaic/app/modules/user_account_view/views/account_information/account_information_view.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

import '../../../../flavors/build_config.dart';
import '../../../services/authentication_service/authentication_service.dart';
import '../../../widgets/custom_text_form_field.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/account_controller.dart';

class AccountView extends GetView<AccountController> {
  AccountView({Key? key}) : super(key: key);
  final c = Get.put(AccountController());
  final homeC = Get.put(HomeController());
  final authService = Get.find<AuthenticationService>();
  final dashboardController = Get.put(DashboardController());
  final setPaymentMethodsController = Get.put(SetPaymentMethodsController());

  @override
  Widget build(BuildContext context) {
    FireBaseAnalytics.logEvent(page: 'AccountView');
    if (authService.user.value.capabilities.isPaymentMethodVerified == null) {
      c.isPaymentMethodAdded.value = 'null';
    } else {
      c.isPaymentMethodAdded.value = '';
      c.isPaymentMethodVerified.value = authService.user.value.capabilities.isPaymentMethodVerified!;
    }
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          SafeArea(
              child: Padding(
            padding: EdgeInsets.only(top: 10.h, left: 20.w, right: 20.w),
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
                    padding: const EdgeInsets.all(0),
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
                      'accountSettings'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 20.0.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    trailingWidget: const SizedBox(),
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  GetBuilder<AccountController>(
                      init: c,
                      builder: (controller) {
                        return Obx(() => accountUserInfo(
                            userImage:
                                '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${authService.user.value.accountId}?avatar-type=profile#${c.isImageUpdated.value ? DateTime.now().millisecondsSinceEpoch : ''}',
                            name: c.authService.user.value.name ?? '',
                            nickname: authService.user.value.entityType == 'organization'
                                ? '${c.authService.user.value.business_legal_name}'
                                : c.authService.user.value.firstName == null
                                    ? 'N/A'
                                    : '${c.authService.user.value.firstName} ${c.authService.user.value.lastName}'
                                        '',
                            shoTag: authService.user.value.payoutSteps.tasks.isEmpty ? false : authService.user.value.payoutSteps.tasks[0].status!));
                      }),
                  SizedBox(
                    height: 16.0.h,
                  ),
                  _divider(),
                  SizedBox(
                    height: 24.0.h,
                  ),
                  Text(
                    'account'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 14.sp,
                      color: Color(0xFF747C91),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    height: 8.0.h,
                  ),
                  option(
                    onTap: () {
                      if (authService.user.value.payoutSteps.tasks[0].isInProgress == false &&
                          authService.user.value.payoutSteps.tasks[0].status == false) {
                        Get.toNamed(Routes.IDENTIFICATION_VIEW);
                      } else {
                        if (dashboardController.isIdentityVerified() == false) {
                          final selectedType = authService.user.value.entityType ?? 'individual';
                          final selectedIcon = selectedType == 'individual' ? AppImages.userRound : AppImages.building;
                          Get.toNamed(Routes.IDENTIFICATION_VIEW, arguments: ['firstPayout', 4, selectedType, selectedIcon]);
                        } else {
                          Get.to(() => const AccountInformationView())?.then((e) {
                            c.update();
                          });
                        }
                      }
                    },
                    optionName: 'accountInformation'.tr,
                    image: AppImages.userEdit,
                  ),
                  option(
                    onTap: () {
                      if (authService.user.value.payoutSteps.tasks[0].isInProgress == false &&
                          authService.user.value.payoutSteps.tasks[0].status == false) {
                        showVerifyBottomSheet();
                      } else {
                        if (dashboardController.isIdentityVerified() == false) {
                          showVerifyBottomSheet();
                        } else {
                          if (authService.user.value.payoutSteps.tasks[1].status == false) {
                            Get.toNamed(Routes.ADD_PAYMENT_METHOD_VIEW, arguments: [true]);
                          } else {
                            Get.toNamed('/payment-method-view')!.then((value) {
                              if (authService.user.value.capabilities.isPaymentMethodVerified == null) {
                                c.isPaymentMethodAdded.value = 'null';
                                c.update();
                              } else {
                                c.isPaymentMethodAdded.value = '';
                                c.isPaymentMethodVerified.value = authService.user.value.capabilities.isPaymentMethodVerified!;
                                c.update();
                              }
                            });
                          }
                        }
                      }
                    },
                    optionName: 'paymentMethodAccount'.tr,
                    titleWidget: Obx(
                      () => c.isPaymentMethodAdded.value == 'null'
                          ? Text(
                              'addPaymentMethod'.tr,
                              style: interTextStyle.copyWith(
                                color: Color(0xFFFFCA63),
                                fontWeight: FontWeight.w500,
                                fontSize: 14.0.sp,
                              ),
                            )
                          : c.isPaymentMethodVerified.value
                              ? const SizedBox()
                              : Text(
                                  'verifyPaymentMethod'.tr,
                                  style: interTextStyle.copyWith(
                                    color: Color(0xFFFE768E),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.0.sp,
                                  ),
                                ),
                    ),
                    image: AppImages.cardTick,
                  ),
                  option(
                    onTap: () {
                      Get.toNamed(Routes.NOTIFICATION_SETTING);
                      // Get.to(DeviceTokenView());
                    },
                    optionName: 'notifications'.tr,
                    image: AppImages.notification,
                  ),
                  SizedBox(height: 24.0.h),
                  Text(
                    'OTHER SETTINGS',
                    style: interTextStyle.copyWith(fontSize: 14.sp, color: Color(0xFF747C91), fontWeight: FontWeight.w600),
                  ),
                  option(
                    onTap: () {
                      openMailComposer(GlobalConstant.contactUsEmailId);
                    },
                    optionName: 'contactSupport'.tr,
                    image: AppImages.messageQuestion,
                  ),
                  option(
                    onTap: () {
                      openLink(GlobalConstant.webUrl, GlobalConstant.privacyPolicy);
                    },
                    optionName: 'privacyPolicy'.tr,
                    image: AppImages.shieldSecurity,
                  ),
                  option(
                    onTap: () {
                      openLink(GlobalConstant.webUrl, GlobalConstant.termsOfService);
                    },
                    optionName: 'termsConditions'.tr,
                    image: AppImages.termCondition,
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  _divider(),
                  option(
                    onTap: () {
                      signOut();
                    },
                    optionName: 'singOut'.tr,
                    image: AppImages.signOut,
                  ),
                  option(
                    onTap: () async {
                      c.isLoading.value = true;
                      await authService.getBalance().then((e) {
                        c.isLoading.value = false;
                        if (authService.user.value.balance!.available! > 0.0) {
                          transferAccountDialog();
                        } else {
                          confirmDeleteAccount();
                        }
                      });
                    },
                    optionName: 'closeAccount'.tr,
                    image: AppImages.profileDelete,
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  Center(
                    child: _appInfo(),
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                ],
              ),
            ),
          )),
          Obx(() => getLoaderBack(c.isLoading.value)),
          Obx(() => getLoader(c.isLoading.value)),
          // bottomNavLine(),
        ],
      ),
    );
  }

  _appInfo() {
    return Text('DEV • v${authService.packageInfo.version}(${authService.packageInfo.buildNumber})');
  }

  _divider() {
    return const Divider(
      color: Color(0xFF364670),
      thickness: 1,
    );
  }

  option({
    required void Function()? onTap,
    required String image,
    required String optionName,
    Widget titleWidget = const SizedBox(),
    String color = '',
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: listTile(
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: Color(0xFF2A334C), shape: BoxShape.circle),
            child: Image.asset(
              image,
              height: 25,
              width: 25,
            ),
          ),
          title: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                optionName,
                style: interTextStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: optionName == 'closeAccount'.tr
                        ? AppColors.closeAccountColor
                        : color.isEmpty
                            ? AppColors.textWhiteColor
                            : Color(0xFFFE768E)),
              ),
              titleWidget,
            ],
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 18.sp,
            color: AppColors.whiteColor,
          ),
          spaceTitleSubTitle: 0,
          spaceLeadingTitle: 10.0,
        ),
      ),
    );
  }

  transferAccountDialog() {
    return Get.dialog(
      barrierDismissible: false,
      Form(
        key: c.formKey.value,
        child: SimpleDialog(
          backgroundColor: Color(0xFF1d2336),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          children: [
            SizedBox(height: 20.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'closeAccount'.tr,
                    style: interTextStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 20.0.sp,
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
                'transferAccount'.tr,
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
                          color: AppColors.buttonColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Center(
                          child: Text(
                            'ok'.tr,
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
      ),
    );
  }

  confirmDeleteAccount() {
    c.deleteController.value.text = '';
    return Get.dialog(
      barrierDismissible: false,
      Form(
        key: c.formKey.value,
        child: SimpleDialog(
          backgroundColor: Color(0xFF1d2336),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          children: [
            SizedBox(height: 20.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'closeAccount'.tr,
                    style: interTextStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 20.0.sp,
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
            SizedBox(height: 12.0.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'deleteAccountConfirmation'.tr,
                style: interTextStyle.copyWith(
                  color: AppColors.secondaryTextColor,
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 12.0.h),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: CustomTextFormField(
                textInputAction: TextInputAction.done,
                maxLines: 1,
                controller: c.deleteController.value,
                hintText: 'close'.tr,
                hintStyle: interTextStyle.copyWith(
                  color: const Color(0xFF64748F),
                  fontSize: 15.sp,
                ),
                errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                errorBorder: errorBorder,
                focusedErrorBorder: focusedErrorBorder,
                border: border,
                textStyle: interTextStyle.copyWith(color: Colors.white, fontSize: 16.sp),
                validator: (value) {
                  if (value == null || value != 'CLOSE' || value.isEmpty) {
                    return 'Please Enter CLOSE';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 10.0.h),
            Container(
              width: kWidth,
              margin: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 14.h,
              ),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Color(0xFF2A334C),
                borderRadius: BorderRadius.circular(
                  12,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    softWrap: true,
                    maxLines: 20,
                    'closeAccountDescription1'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.secondaryTextColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 14.0.sp,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 15),
                    child: Text(
                      softWrap: true,
                      maxLines: 20,
                      'closeAccountDescription2'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.0.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
                        if (c.formKey.value.currentState!.validate()) {
                          Get.back();
                          c.isLoading.value = true;
                          c.update();
                          authService.deleteAccount();
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Center(
                          child: Text(
                            'closeAccount'.tr,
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
      ),
    );
  }

  signOut() {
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
                Text(
                  'singOut'.tr,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.sp,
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
          SizedBox(height: 12.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'singOutConfirmationMessage'.tr,
              style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 20.0.h),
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
                        borderRadius: BorderRadius.circular(50.0),
                        border: Border.all(color: Color(0xFF99A0A7)),
                      ),
                      child: Center(
                        child: Text(
                          'cancel'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.0.sp,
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
                      Get.back();
                      c.isLoading.value = true;
                      await c.authService.logout();
                      c.isLoading.value = false;
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Center(
                        child: Text(
                          'yes'.tr + ', ' + 'singOut'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 14.0.sp,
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

  showVerifyBottomSheet() {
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
        child: Container(
          height: kHeight * 0.45,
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
                SizedBox(height: 14.0.h),
                Container(
                  height: 5.0.h,
                  width: 40.0.w,
                  decoration: BoxDecoration(
                    color: Color(0xFFD0D5DD).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox.shrink(),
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
                    )),
                SizedBox(height: kHeight * 0.05),
                Center(
                  child: Container(
                    width: 100, // Set the size for the circle
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF991EFF), // Blue color
                          Color(0xFF42E9FF), // Purple color
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0), // Adjust padding as needed
                      child: SvgPicture.asset(
                        AppImages.verificationSvg,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20.0),
                  child: Text(
                    'completeVerification'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
                  child: Text(
                    'addPaymentDescription'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 20.0.w),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      if (authService.user.value.payoutSteps.tasks[0].isInProgress == false &&
                          authService.user.value.payoutSteps.tasks[0].status == false) {
                        Get.toNamed(Routes.IDENTIFICATION_VIEW);
                      } else {
                        if (dashboardController.isIdentityVerified() == false) {
                          final selectedType = authService.user.value.entityType ?? 'individual';
                          final selectedIcon = selectedType == 'individual' ? AppImages.userRound : AppImages.building;
                          Get.toNamed(Routes.IDENTIFICATION_VIEW, arguments: ['firstPayout', 4, selectedType, selectedIcon]);
                        } else {
                          if (authService.user.value.payoutSteps.tasks[1].status == false) {
                            Get.toNamed(Routes.ADD_PAYMENT_METHOD_VIEW, arguments: [true]);
                          } else {
                            Get.toNamed('/payment-method-view');
                          }
                        }
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: AppColors.buttonColor,
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: Text(
                          'verifyNow'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16.0.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.0.w),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
