import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/home/controllers/home_controller.dart';
import 'package:mozaic/app/modules/home/widget/common_widgets.dart';
import 'package:mozaic/app/modules/identification_flow/views/select_type_view.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';
import 'package:mozaic/app/widgets/shimmer/pending_payment_view_shimmer.dart';

import '../../../data/over_and_loading.dart';
import '../../bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class PaymentTabView extends StatefulWidget {
  const PaymentTabView({super.key});

  @override
  State<PaymentTabView> createState() => _PaymentTabViewState();
}

class _PaymentTabViewState extends State<PaymentTabView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentTabView');
  }

  final _paymentController = Get.find<PaymentTabController>();
  final authService = Get.find<AuthenticationService>();
  final _homeController = Get.find<HomeController>();
  final bottomNavController = Get.find<BottomNavBarController>();
  final dashboardController = Get.put(DashboardController());

  String checkTransactionType(TransactionDetail transactionDetail) {
    return _paymentController.authService.user.value.tenantId == null ||
            _paymentController.authService.user.value.tenantId!.isEmpty
        ? '+'
        : transactionDetail.to!.userId == null &&
                transactionDetail.from!.userId ==
                    _paymentController.authService.user.value.tenantId!
            ? '-'
            : transactionDetail.to!.userId ==
                    _paymentController.authService.user.value.tenantId!
                ? '+'
                : '-';
  }

  String getTransactionProfile(TransactionDetail transactionDetail) {
    String status = checkTransactionType(transactionDetail);
    if (status == '-') {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.to!.userAccountId!}'
          '?avatar-type=profile#';
    } else {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.from!.userAccountId!}'
          '?avatar-type=profile#';
    }
  }

  String getCardNumForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    String paymentMethod = '';

    paymentMethod = transactionDetail.paymentProcessingDetail!.paymentMethod! ==
            'bank_account'
        ? 'bankAccount'.tr
        : transactionDetail.paymentProcessingDetail!.paymentMethod!;
    userName = paymentMethod +
        ' ****' +
        transactionDetail.paymentProcessingDetail!.last4Digits!;
    return userName;
  }

  String getUserNameForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    if (_paymentController.authService.user.value.tenantId == null ||
        _paymentController.authService.user.value.tenantId!.isEmpty) {
      userName = transactionDetail.from!.name!;
    } else if (transactionDetail.to!.userId == null &&
        transactionDetail.from!.userId ==
            _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.to!.name!;
    } else if (transactionDetail.to!.userId ==
        _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.from!.name!;
    } else {
      userName = transactionDetail.to!.name!;
    }

    return userName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: AppColors.backgroundColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: SafeArea(
              child: Obx(
                () => RefreshIndicator(
                  onRefresh: () async {
                    if (authService.isFromSignup == false) {
                      _paymentController.pendingPaymentLoading.value = true;
                      await _paymentController.authService.getBalance();
                      await _paymentController.getTransferPaymentData();
                      await _paymentController.getPendingPayment();
                      // final homeController = Get.find<HomeController>();
                      // homeController.getTransaction();
                    }
                  },
                  child: SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 20.0.h),
                        Text(
                          'payments'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.0.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 24.0.h),
                        authService.user.value.balance == null
                            ? availableBalanceShimmer()
                            : totalBalance(
                                title: 'availableBalance'.tr,
                                availableBalance:
                                    authService.user.value.balance!.available ??
                                        0.00,
                                pendingBalance: authService
                                        .user.value.balance!.pendingBalances ??
                                    0.00,
                                processingBalance: authService.user.value
                                        .balance!.processingBalance ??
                                    0.00,
                                superTooltipController: bottomNavController.superTooltipController
                              ),
                        SizedBox(height: 24.0.h),
                        Row(
                          children: [
                            Expanded(
                              child: sendMoneyOption(
                                icon: Icons.file_upload_outlined,
                                title: 'pay'.tr,
                                desc: 'makeAPayment'.tr,
                                onTap: () async {
                                  if (authService.user.value.payoutSteps
                                              .tasks[0].isInProgress ==
                                          false &&
                                      authService.user.value.payoutSteps
                                              .tasks[0].status ==
                                          false) {
                                    showVerifyBottomSheet();
                                  } else {
                                    if (dashboardController
                                            .isIdentityVerified() ==
                                        false) {
                                      showVerifyBottomSheet();
                                    } else {
                                      if (authService.user.value.payoutSteps
                                              .tasks[1].status ==
                                          false) {
                                        Get.toNamed(
                                            Routes.ADD_PAYMENT_METHOD_VIEW,
                                            arguments: [true]);
                                      } else {
                                        LoadingOverlay.of().show();
                                        bool getPermission = await authService
                                            .getPermission(true);
                                        LoadingOverlay.of().hide();
                                        if (getPermission == true) {
                                          Get.toNamed('/send-money-view');
                                        } else {
                                          Get.toNamed(
                                              '/payment-waiting-list-view');
                                        }
                                      }
                                    }
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 8.0.w),
                            Expanded(
                              child: sendMoneyOption(
                                icon: Icons.file_download_outlined,
                                title: 'transfer'.tr,
                                desc: 'transferFunds'.tr,
                                onTap: () async {
                                  if (authService.user.value.payoutSteps
                                              .tasks[0].isInProgress ==
                                          false &&
                                      authService.user.value.payoutSteps
                                              .tasks[0].status ==
                                          false) {
                                    showVerifyBottomSheet();
                                  } else {
                                    if (dashboardController
                                            .isIdentityVerified() ==
                                        false) {
                                      showVerifyBottomSheet();
                                    } else {
                                      if (authService.user.value.payoutSteps
                                              .tasks[1].status ==
                                          false) {
                                        Get.toNamed(
                                            Routes.ADD_PAYMENT_METHOD_VIEW,
                                            arguments: [true]);
                                      } else {
                                        Get.toNamed(Routes.TRANSFER_FUNDS);
                                        // LoadingOverlay.of().show();
                                        // bool getPermission = await authService.getPermission(true);
                                        // LoadingOverlay.of().hide();
                                        // if (getPermission == true) {
                                        //   Get.toNamed(Routes.TRANSFER_FUNDS);
                                        // } else {
                                        //   Get.toNamed('/payment-waiting-list-view');
                                        // }
                                      }
                                    }
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        _paymentController.pendingPaymentLoading.value
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 15.0),
                                  Text(
                                    'recentTransactions'.tr,
                                    style: interTextStyle.copyWith(
                                      fontSize: 18.0.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 10.0),
                                  PendingPaymentViewShimmer(),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 15.0),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'recentTransactions'.tr,
                                        style: interTextStyle.copyWith(
                                          fontSize: 18.0.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      _paymentController.recentTransactionList
                                                  .length >
                                              5
                                          ? TextButton(
                                              onPressed: () {
                                                Get.toNamed(
                                                    '/transaction-history-view');
                                              },
                                              child: Text(
                                                'viewAll'.tr,
                                                style: interTextStyle.copyWith(
                                                  fontSize: 14.0.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFFC3B8FA),
                                                  decoration:
                                                      TextDecoration.underline,
                                                  decorationColor:
                                                      Color(0xFFC3B8FA),
                                                  height: 1.0,
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ],
                                  ),
                                  _paymentController
                                          .recentTransactionList.isEmpty
                                      ? SizedBox(
                                          height: 200.h,
                                          child: Center(
                                            child: Text(
                                              'noTransactionFound'.tr,
                                              style: interTextStyle.copyWith(
                                                color: Colors.white,
                                                fontSize: 16.0.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          itemCount: _paymentController
                                                      .recentTransactionList
                                                      .length >
                                                  5
                                              ? 5
                                              : _paymentController
                                                  .recentTransactionList.length,
                                          padding: EdgeInsets.zero,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemBuilder: (context, index) {
                                            TransactionDetail userTransaction =
                                                _paymentController
                                                        .recentTransactionList[
                                                    index];
                                            return transactionBox(
                                              image: getTransactionProfile(
                                                  userTransaction),
                                              userName: userTransaction
                                                          .direction ==
                                                      'transfer'
                                                  ? 'balanceTransfer'.tr
                                                  : userTransaction.direction ==
                                                              'payout' &&
                                                          userTransaction
                                                                  .status ==
                                                              'PayoutFailed'
                                                      ? getCardNumForTransaction(
                                                          userTransaction)
                                                      : userTransaction
                                                                  .object ==
                                                              'payment-transfer'
                                                          ? getCardNumForTransaction(
                                                              userTransaction)
                                                          : getUserNameForTransaction(
                                                              userTransaction),
                                              transactionType:
                                                  checkTransactionType(
                                                      userTransaction),
                                              quantity: userTransaction
                                                  .amount!.formattedQuantity!,
                                              transactionDate: userTransaction
                                                  .transactionDate!,
                                              status: userTransaction
                                                  .paymentDisplayStatus!,
                                              memo: userTransaction.memo ?? '',
                                              isTransferred: userTransaction
                                                          .direction ==
                                                      'transfer'
                                                  ? true
                                                  : userTransaction.direction ==
                                                              'payout' &&
                                                          userTransaction
                                                                  .status ==
                                                              'PayoutFailed'
                                                      ? true
                                                      : userTransaction
                                                                  .object ==
                                                              'payment-transfer'
                                                          ? true
                                                          : false,
                                              onTap: () {
                                                _homeController
                                                    .setSelectedTransactionIndex(
                                                        index);
                                                Get.toNamed(
                                                  Routes
                                                      .TRANSACTION_DETAIL_VIEW,
                                                  arguments: [userTransaction],
                                                );
                                              },
                                            );
                                          },
                                        ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          bottomNavLine(),
        ],
      ),
    );
  }

  availableBalanceShimmer() {
    return Container(
      width: kWidth,
      decoration: BoxDecoration(
        color: const Color(0xFF1D2335),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.disableButtonColor),
      ),
      padding: EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        children: [
          customShimmer(
            child: Container(
              height: 15.0.h,
              width: 71.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0),
              ),
            ),
          ),
          SizedBox(height: 8.0.h),
          customShimmer(
            child: Container(
              height: 24.0.h,
              width: 139.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0),
              ),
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
          height: kHeight * 0.40,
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
                    padding:
                        const EdgeInsets.only(top: 16.0, left: 16, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('verifyYourID'.tr,
                            textAlign: TextAlign.center,
                            style: interTextStyle.copyWith(
                              color: AppColors.textWhiteColor,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                            )),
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
                      padding: const EdgeInsets.all(
                          20.0), // Adjust padding as needed
                      child: SvgPicture.asset(
                        AppImages.copyIdVerification,
                        // color: Colors.white, // Color for the SVG
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 30),
                  child: Text(
                    'verifyYourIdToWithdrawFunds'.tr,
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
                      if (authService.user.value.payoutSteps.tasks[0]
                                  .isInProgress ==
                              false &&
                          authService.user.value.payoutSteps.tasks[0].status ==
                              false) {
                        Get.toNamed(Routes.IDENTIFICATION_VIEW);
                      } else {
                        if (dashboardController.isIdentityVerified() == false) {
                          final selectedType =
                              authService.user.value.entityType ?? 'individual';
                          final selectedIcon = selectedType == 'individual'
                              ? AppImages.userRound
                              : AppImages.building;
                          Get.toNamed(Routes.IDENTIFICATION_VIEW, arguments: [
                            'firstPayout',
                            4,
                            selectedType,
                            selectedIcon
                          ]);
                        } else {
                          if (authService
                                  .user.value.payoutSteps.tasks[1].status ==
                              false) {
                            Get.toNamed(Routes.ADD_PAYMENT_METHOD_VIEW,
                                arguments: [true]);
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
                          'beginIdVerification'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16.0.sp,
                            // height: 1.5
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
