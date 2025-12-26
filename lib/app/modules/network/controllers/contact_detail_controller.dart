import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/network/controllers/network_tab_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class ContactDetailController extends GetxController {
  final authService = Get.find<AuthenticationService>();
  PagingController<int, TransactionDetail> newTransactionListController =
      PagingController(firstPageKey: 1);
  Rx<Users> userData = Users().obs;
  final nameController = TextEditingController().obs;
  final emailController = TextEditingController().obs;
  final emailMessageController = TextEditingController().obs;
  final firstNameController = TextEditingController().obs;
  final lastNameController = TextEditingController().obs;
  final phoneNumberController = TextEditingController().obs;
  final formKey = GlobalKey<FormState>().obs;
  File? img;
  @override
  void onInit() {
    super.onInit();
    userData.value = Get.arguments[0];

    nameController.value.text = '${userData.value.displayName}';
    emailController.value.text =
        userData.value.emailAddresses![0].address ?? '';
    firstNameController.value.text = userData.value.firstName ?? '';
    lastNameController.value.text = userData.value.lastName ?? '';
    phoneNumberController.value.text =
        userData.value.phoneNumbers![0].number ?? '';
    emailMessageController.value.text =
        'Hi ${userData.value.knownName},\n\n${authService.user.value.firstName} is inviting you to join Mozaic to pay and get paid by your fellow creators.\n\nSign up below to get started!';

    authService.user.value.countryCode;
  }

  final _apiServices = Get.find<ApiServices>();

  RxList<TransactionDetail> transactionDetailData = <TransactionDetail>[].obs;

  void setUserRequestData(List<TransactionDetail> value) =>
      transactionDetailData.value = value;

  RxBool isLoading = false.obs;
  RxBool isListenerAdded = false.obs;

  Future<void> getPayments(int pageKey) async {
    if (pageKey == 1) {
      newTransactionListController.value.itemList?.clear();
      transactionDetailData.clear();
    }
    try {
      isLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.transferPaymentData,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          // 'Limit': GlobalConstant.pageLimit,
          'Page': pageKey,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          Transactions transactions =
              Transactions.fromJson(response.data['data']);
          List<TransactionDetail> data = [];
          transactions.transactions!.forEach((element) {
            if (userData.value.emailAddresses != null &&
                userData.value.emailAddresses![0].address != null) {
              if (element.from!.userId != null && element.to!.userId != null) {
                if ((element.from!.userId!.contains(userData.value.userId) ||
                        element.to!.userId!.contains(userData.value.userId)) ||
                    (element.from!.email!.contains(
                            userData.value.emailAddresses![0].address!) ||
                        element.to!.email!.contains(
                            userData.value.emailAddresses![0].address!))) {
                  data.add(element);
                }
              }
            }
          });
          setUserRequestData(data);

          final isLastPage =
              transactionDetailData.length < GlobalConstant.pageLimit;
          if (isLastPage) {
            newTransactionListController.appendLastPage(transactionDetailData);
          } else {
            final nextPageKey = pageKey + 1;
            newTransactionListController.appendPage(
                transactionDetailData, nextPageKey);
          }

          Log.d('Payment data ----- ${jsonEncode(transactionDetailData)}');
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      isLoading.value = false;
    } catch (error) {
      isLoading.value = false;
      Log.d(error.toString());
      if (error != null && error.toString() != '') {
        Toast.errorToast(message: error.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  NetworkTabController controller = Get.put(NetworkTabController());
}
