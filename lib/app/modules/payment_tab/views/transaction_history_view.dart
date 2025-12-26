import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

import '../../../widgets/shimmer/pending_payment_view_shimmer.dart';

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key});

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {

  final _paymentController = Get.put(PaymentTabController());

  bool isForPendingList = false;
  bool isFromContract = false;
  late String contractId;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TransactionHistoryView');
    List args = Get.arguments ?? [];
    isForPendingList = args.length > 0;
    if (args.length > 0 && args[0]['isFromContract'] != null) {
      isFromContract = true;
      isForPendingList = false;
      if (args.length > 0 && args[0]['id'] != null) {
        contractId = args[0]['id'];
      }
    }

    if (isFromContract) {
        if (!_paymentController.isListenerAdded) {
          _paymentController.newTransactionListController
              .addPageRequestListener((pageKey) {
            // _paymentController.pageKey.value = pageKey;
            _paymentController.isListenerAdded = true;
            _paymentController.getTransferPaymentDataByContractWithPagination(
                contractId,
                pageKey: pageKey);
          });
        } else {
          _paymentController.getTransferPaymentDataByContractWithPagination(
              contractId,
              pageKey: 1);
        }

    } else {
      if (!_paymentController.isListenerAdded) {
        _paymentController.newTransactionListController
            .addPageRequestListener((pageKey) {
          // _paymentController.pageKey.value = pageKey;
          _paymentController.isListenerAdded = true;
          _paymentController.getTransferPaymentDataWithPagination(
              pageKey: pageKey);
        });
      } else {
        _paymentController.getTransferPaymentDataWithPagination(pageKey: 1);
      }
    }
  }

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
      body: Column(children: [
        CustomAppBar(
          isLeadingWidget: true,
          isMiddleWidget: true,
          isTrailingWidget: true,
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            bottom: Platform.isAndroid ? 20.0 : 0,
            top: Platform.isAndroid ? 10.0 : 0,
          ),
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
            isForPendingList ? 'Pending Payment' : 'transactionsHistory'.tr,
            style: interTextStyle.copyWith(
                fontSize: 20.sp, fontWeight: FontWeight.w600),
          ),
          trailingWidget: SizedBox(
            height: 30.w,
            width: 30.w,
          ),
        ),
        Expanded(
            child: Obx(() => _paymentController.pendingPaymentLoading.value
                ? ListView.builder(
                    itemCount: 20,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    itemBuilder: (context, index) =>
                        PendingPaymentViewShimmer())
                : RefreshIndicator(
                    onRefresh: () async {
                      _paymentController.pendingPaymentLoading.value = true;
                      _paymentController
                          .newTransactionListController.value.itemList
                          ?.clear();
                      _paymentController.transactionData.clear();
                      _paymentController.newRecentTransactionList.clear();
                      isFromContract
                          ? _paymentController
                              .getTransferPaymentDataByContractWithPagination(
                                  contractId,
                                  pageKey: 1)
                          : _paymentController
                              .getTransferPaymentDataWithPagination(pageKey: 1);
                    },
                    child: PagedListView.separated(
                        pagingController:
                            _paymentController.newTransactionListController,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        separatorBuilder: (context, index) => SizedBox.shrink(),
                        physics: BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics()),
                        builderDelegate: PagedChildBuilderDelegate<
                                TransactionDetail>(
                            firstPageProgressIndicatorBuilder: (context) =>SizedBox(
                              height: 50.0,
                              width: 50.0,
                              child: ListView.builder(
                                  itemCount: 20,
                                  shrinkWrap: true,
                                  physics:
                                  const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(0),
                                  itemBuilder: (context, index) =>
                                      PendingPaymentViewShimmer()),
                            ),
                            noItemsFoundIndicatorBuilder: (context) => SizedBox(
                                  height: 50.0,
                                  width: 50.0,
                                  child: ListView.builder(
                                      itemCount: 20,
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.all(0),
                                      itemBuilder: (context, index) =>
                                          PendingPaymentViewShimmer()),
                                ),
                            firstPageErrorIndicatorBuilder: (context) =>
                                Center(child: CircularProgressIndicator()),
                            newPageProgressIndicatorBuilder: (context) =>
                                Center(child: CircularProgressIndicator()),
                            itemBuilder: (context, item, index) {
                              return transactionBox(
                                image: getTransactionProfile(item),
                                userName: item.direction == 'transfer'
                                    ? 'balanceTransfer'.tr
                                    : item.direction == 'payout' &&
                                            item.status == 'PayoutFailed'
                                        ? getCardNumForTransaction(item)
                                        : item.object == 'payment-transfer'
                                            ? getCardNumForTransaction(item)
                                            : getUserNameForTransaction(item),
                                transactionType: checkTransactionType(item),
                                quantity: item.amount!.formattedQuantity!,
                                transactionDate: item.transactionDate!,
                                status: item.paymentDisplayStatus!,
                                memo: item.memo ?? '',
                                isTransferred: item.direction == 'transfer'
                                    ? true
                                    : item.direction == 'payout' &&
                                            item.status == 'PayoutFailed'
                                        ? true
                                        : item.object == 'payment-transfer'
                                            ? true
                                            : false,
                                onTap: () {
                                  Get.toNamed(
                                    Routes.TRANSACTION_DETAIL_VIEW,
                                    arguments: [item],
                                  );
                                },
                              );
                            })))))
      ]),
    );
  }
  @override
  void dispose() {
    _paymentController.pendingPaymentLoading.value = false;
    _paymentController.newTransactionListController.itemList!.clear();
    _paymentController.newRecentTransactionList.clear();
    super.dispose();
  }
}
