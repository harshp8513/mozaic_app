import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/pending_payment_model.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

class PaymentTabController extends GetxController {
  final _apiServices = Get.find<ApiServices>();
  Rx<Transactions> transactionsList = Rx(Transactions());
  Rx<Transactions> transferPaymentListData = Rx(Transactions());
  RxList<TransactionDetail> recentTransactionList = <TransactionDetail>[].obs;
  PagingController<int, TransactionDetail> newTransactionListController =
      PagingController(firstPageKey: 1);
  RxList<TransactionDetail> newRecentTransactionList =
      <TransactionDetail>[].obs;

  RxInt pageIndex = 1.obs;
  bool isListenerAdded = false;
  final authService = Get.find<AuthenticationService>();

  @override
  Future<void> onInit() async {
    super.onInit();
    FireBaseAnalytics.logEvent(page: 'PaymentTab');
    await getPendingPayment();
    getTransferPaymentData();
    await refreshAllData();

    SystemChannels.lifecycle.setMessageHandler((msg) async {
      if (msg == AppLifecycleState.resumed.toString() &&
          await authService.getShouldRefreshProfile()) {
        await refreshAllData();
      }
      return null;
    });
  }

  Future<void> refreshAllData() async {
    pendingPaymentLoading.value = true;
    try {
      await getPendingPayment();
      await getTransferPaymentData();
    } catch (err) {
      Log.e('refreshAllData error: ${err.toString()}');
    } finally {
      pendingPaymentLoading.value = false;
    }
  }

  PagingController<int, TransactionDetail> transactionListController =
      PagingController(firstPageKey: 1);

  RxList<TransactionDetail> transactionData = <TransactionDetail>[].obs;

  RxBool pendingPaymentLoading = false.obs;
  RxList<PendingPaymentListModel> pendingPaymentListData =
      <PendingPaymentListModel>[].obs;

  void setPendingPaymentData(List<PendingPaymentListModel> value) =>
      pendingPaymentListData.value = value;

  Future<void> getPendingPayment() async {
    try {
      pendingPaymentLoading.value = true;
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.pendingPayment,
          header: authService.user.value.tenantId!);
      if (response != null) {
        if (response.statusCode == 200) {
          PendingPaymentModel pendingPaymentData =
              PendingPaymentModel.fromJson(response.data);
          setPendingPaymentData(pendingPaymentData.data!);
        } else {}
      } else {}
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('dioErr.toString() ==== ${err.toString()}');
    } finally {
      pendingPaymentLoading.value = false;
    }
  }

  Future<void> acceptDeclinePendingPayment({
    required String status,
    required String accountId,
    required int index,
  }) async {
    try {
      LoadingOverlay.of().show();
      var reqData = {
        'account_id': accountId,
        'status': status,
      };

      Log.d('req --- ${jsonEncode(reqData)}');

      final response = await _apiServices.post(
        endPoint: ApiEndpoints.acceptDeclinePendingPayment,
        reqData: reqData,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          pendingPaymentListData.removeAt(index);
          if (status == 'accepted') {
            await authService.updateTaskStatus(2);
          }
          await getPendingPayment();
          await authService.getBalance();
          LoadingOverlay.of().hide();
          Toast.successToast(
            message:
                status == 'accepted' ? 'paymentAccept'.tr : 'paymentDecline'.tr,
          );
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } catch (err) {
      Log.d(err);
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  Future<void> getTransferPaymentData() async {
    pendingPaymentLoading.value = true;
    try {
      final response = await _apiServices
          .get(endPoint: ApiEndpoints.transferPaymentData, queryParameters: {
        'Limit': GlobalConstant.pageLimit,
        'Page': pageIndex,
      });
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          Transactions list = Transactions.fromJson(data);
          transferPaymentListData.value = list;
          // transactionsList.value.transactions!
          //     .forEach((element) => element.isTransferTransaction = false);
          // transferPaymentListData.value.transactions!
          //     .forEach((element) => element.isTransferTransaction = true);
          recentTransactionList.value = [
            // ...(transactionsList.value.transactions ?? []),
            ...(transferPaymentListData.value.transactions ?? [])
          ];
          // recentTransactionList.sort((a, b) {
          //   DateTime dateA = DateTime.parse(a.createdAt!);
          //   DateTime dateB = DateTime.parse(b.createdAt!);
          //   return dateB.compareTo(dateA);
          // });
          // log('Merged list --- ${jsonEncode(recentTransactionList)}');
          pendingPaymentLoading.value = false;
        } else {
          pendingPaymentLoading.value = false;
        }
      } else {
        pendingPaymentLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      pendingPaymentLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('err.toString() ==== ${err.toString()}');
      pendingPaymentLoading.value = false;
    } finally {
      pendingPaymentLoading.value = false;
    }
  }

  Future<void> getTransferPaymentDataWithPagination({int pageKey = 1}) async {
    if (pageKey == 1) {
      newTransactionListController.value.itemList?.clear();
      newRecentTransactionList.clear();
    }
    try {
      final response = await _apiServices
          .get(endPoint: ApiEndpoints.transferPaymentData, queryParameters: {
        'Limit': GlobalConstant.pageLimit,
        'Page': pageKey,
      });
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          transferPaymentListData.value.transactions!.clear();
          Transactions list = Transactions.fromJson(data);
          transferPaymentListData.value = list;
          // transactionsList.value.transactions!
          //     .forEach((element) => element.isTransferTransaction = false);
          // transferPaymentListData.value.transactions!
          //     .forEach((element) => element.isTransferTransaction = true);
          // newRecentTransactionList.value = [
          //   // ...(transactionsList.value.transactions ?? []),
          //   ...(transferPaymentListData.value.transactions ?? [])
          // ];

          newRecentTransactionList.value =
              transferPaymentListData.value.transactions ?? [];

          final isLastPage =
              newRecentTransactionList.length < GlobalConstant.pageLimit;
          if (isLastPage) {
            newTransactionListController
                .appendLastPage(newRecentTransactionList);
          } else {
            final nextPageKey = pageKey + 1;
            newTransactionListController.appendPage(
                newRecentTransactionList, nextPageKey);
          }

          // recentTransactionList.sort((a, b) {
          //   DateTime dateA = DateTime.parse(a.createdAt!);
          //   DateTime dateB = DateTime.parse(b.createdAt!);
          //   return dateB.compareTo(dateA);
          // });
          // log('Merged list --- ${jsonEncode(newRecentTransactionList)}');
          pendingPaymentLoading.value = false;
        } else {
          pendingPaymentLoading.value = false;
        }
      } else {
        pendingPaymentLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      pendingPaymentLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('err.toString() ==== ${err.toString()}');
      pendingPaymentLoading.value = false;
    } finally {
      pendingPaymentLoading.value = false;
    }
  }

  Future<void> getTransferPaymentDataByContractWithPagination(String contractId,
      {int pageKey = 1}) async {
    if (pageKey == 1) {
      newTransactionListController.value.itemList?.clear();
      newRecentTransactionList.clear();
    }
    try {
      final response = await _apiServices.get(
          endPoint:
              ApiEndpoints.getTransactions.replaceFirst('!@id', contractId),
          queryParameters: {
            'Limit': GlobalConstant.pageLimit,
            'Page': pageKey,
          });
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          transferPaymentListData.value.transactions!.clear();
          Transactions list = Transactions.fromJson(data);
          transferPaymentListData.value = list;

          newRecentTransactionList.value =
              transferPaymentListData.value.transactions ?? [];

          final isLastPage =
              newRecentTransactionList.length < GlobalConstant.pageLimit;
          if (isLastPage) {
            newTransactionListController
                .appendLastPage(newRecentTransactionList);
          } else {
            final nextPageKey = pageKey + 1;
            newTransactionListController.appendPage(
                newRecentTransactionList, nextPageKey);
          }

          // recentTransactionList.sort((a, b) {
          //    DateTime dateA = DateTime.parse(a.createdAt!);
          //    DateTime dateB = DateTime.parse(b.createdAt!);
          //    return dateB.compareTo(dateA);
          //  });
          // log('Merged list --- ${jsonEncode(newTransactionListController)}');
          pendingPaymentLoading.value = false;
        } else {
          pendingPaymentLoading.value = false;
        }
      } else {
        pendingPaymentLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      pendingPaymentLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('err.toString() ==== ${err.toString()}');
      pendingPaymentLoading.value = false;
    } finally {
      pendingPaymentLoading.value = false;
    }
  }

  Future<void> getTransferPaymentDataByContract(String contractId) async {
    pendingPaymentLoading.value = true;
    try {
      final response = await _apiServices.get(
          endPoint:
              ApiEndpoints.getTransactions.replaceFirst('!@id', contractId));
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          Transactions list = Transactions.fromJson(data);
          transferPaymentListData.value = list;
          // transferPaymentListData.value.transactions!
          //     .forEach((element) => element.isTransferTransaction = true);
          recentTransactionList.value = [
            ...(transferPaymentListData.value.transactions ?? [])
          ];
          // recentTransactionList.sort((a, b) {
          //    DateTime dateA = DateTime.parse(a.createdAt!);
          //    DateTime dateB = DateTime.parse(b.createdAt!);
          //    return dateB.compareTo(dateA);
          //  });
          // log('Merged list --- ${jsonEncode(recentTransactionList)}');
          pendingPaymentLoading.value = false;
        } else {
          pendingPaymentLoading.value = false;
        }
      } else {
        pendingPaymentLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      pendingPaymentLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('err.toString() ==== ${err.toString()}');
      pendingPaymentLoading.value = false;
    } finally {
      pendingPaymentLoading.value = false;
    }
  }
}
