import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/connector_account_model.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/splits_builder_controller/splits_builder_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class AddAssetsSourceController extends GetxController {
  final searchController = TextEditingController().obs;
  final _apiServices = Get.find<ApiServices>();
  final storage = Get.find<StorageService>();
  final RxList<ConnectorAccount> connectedAccounts = <ConnectorAccount>[].obs;
  CreateSplitController createSplitCtr = Get.put(CreateSplitController());

  final RxBool isLoading = false.obs;

  Rx<Income> addedIncome = Income().obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      addedIncome.value = Get.arguments['income'] ?? Income();
      createSplitCtr.createSplitModel.value.simpleSplit = Get.arguments['splitData'] ?? SimpleSplit();
      createSplitCtr.updateSplitId(createSplitCtr.createSplitModel.value.simpleSplit!.contractId);
    }
  }

  Future<bool> getConnectedAccounts() async {
    isLoading.value = true;
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.youtubeCheck,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data is List) {
            if (data.isNotEmpty) {
              connectedAccounts.value = ConnectorAccountResponse.fromJsonList(data).accounts;
            } else {
              connectedAccounts.value = [];
            }
          } else if (data is Map<String, dynamic>) {
            connectedAccounts.value = ConnectorAccountResponse.fromJson(data).accounts;
          }
        }
        isLoading.value = false;
        return true;
      } else {
        isLoading.value = false;
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      isLoading.value = false;
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('Error in getConnectedAccounts: ${err.toString()}');
      return false;
    }
  }

  Future<bool> getYoutubeRevoke() async {
    try {
      final response = await _apiServices.delete(
        endPoint: ApiEndpoints.youtubeRevoke,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          Log.d('getYoutubeRevoke :: ${response.data}');
        }
        return true;
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('Error in getConnectedAccounts: ${err.toString()}');
      return false;
    }
  }
  
  Rx<Income> incomeObj = Income().obs;

  updateSplit() async {
    // List<Map<String, Object>> incomeObj = [
    //   {
    //     '\$entity': 'income',
    //     'id': '',
    //     'description': '',
    //     'funding_source_id': 'funding_id',
    //     'portfolio_catalog_ids': [],
    //     'portfolio_item_ids': []
    //   }
    // ];
    // print('selectedId :: ${incomeObj}');
    // createSplitCtr.updateIncomes(incomeObj);
    // // await createSplitCtr.updateSplit();

    // createSplitCtr.updateSplit().then((value) {
    //   // Get.toNamed(Routes.ADD_FUNDING_SOURCE_VIEW);
    //   Get.toNamed(Routes.LINK_GOOGLE_SENSE_ACCOUNT_VIEW);
    // });

    incomeObj.value = Income(
      entity: 'income',
      id: '',
      description: 'Streaming royalties',
      descendents: [],
      previousBalance: PreviousBalance(
        left: 0.0,
        itemGross: 0.0,
        lineItemGross: 0.0,
        previousBalanceIn: 0.0,
        take: 0.0,
      ),
      fundingSourceId: 'fund_001',
      portfolioItemIds: [],
    );
    // List<Income> income = jsonDecode(incomeObj);
    final storage = Get.find<StorageService>();
    createSplitCtr.createSplitDynamicModel = await storage.readString(StorageKey.createSplitData);
    if (createSplitCtr.createSplitModel.value.simpleSplit == null) {
      createSplitCtr.createSplitModel.value.simpleSplit = SimpleSplit();
    }
    if (createSplitCtr.createSplitModel.value.simpleSplit!.incomes == null) {
      createSplitCtr.createSplitModel.value.simpleSplit!.incomes = [Income()];
    }
    createSplitCtr.createSplitModel.value.simpleSplit!.incomes![0] = incomeObj.value;
    createSplitCtr.createSplitDynamicModel = jsonEncode(createSplitCtr.createSplitModel.value);
    print('Create Split Model at youtube ----- ${createSplitCtr.createSplitDynamicModel}');
    storage.writeString(key: StorageKey.createSplitData, value: createSplitCtr.createSplitDynamicModel);
    // createSplitCtr.updateIncomes(incomeObj);
    await createSplitCtr.updateSplit(currentScreen: 'Income');
    
  }

//
}
