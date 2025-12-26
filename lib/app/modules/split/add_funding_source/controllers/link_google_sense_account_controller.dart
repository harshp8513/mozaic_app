import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/connector_account_model.dart';
import 'package:mozaic/app/modules/split/add_funding_source/modal/funding_source_details_modal.dart';
import 'package:mozaic/app/modules/split/add_funding_source/modal/funding_source_model.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:url_launcher/url_launcher.dart';

class LinkGoogleSenseAccountController extends GetxController {
  final searchController = TextEditingController().obs;
  final _apiServices = Get.find<ApiServices>();
  final storage = Get.find<StorageService>();
  final RxList<ConnectorAccount> connectedAccounts = <ConnectorAccount>[].obs;
  Rx<FundingSourceModel> FundingSourceResponse = FundingSourceModel().obs;
   CreateSplitController _createSplitCtr = Get.put(CreateSplitController());

  final RxBool isLoading = false.obs;

  final Map<String, String> accountDetails = {
    'accountHolder': 'Youtube - Olivia Nathalie | Mozaic Virtual',
    'accountNumber': '8398186013',
    'achRouting': '026073150',
    'accountType': 'Checking',
    'bankName': 'Community Federal Savings Bank',
    'bankAddress': '89-16 Jamaica Ave, Woodhaven, NY, USA',
  };

  Future<void> LaunchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      Toast.errorToast(message: 'Could not launch $url');
    }
  }

  Future<bool> getFundingSource(String fundingSourceId) async {

    if(fundingSourceId == ''){
      fundingSourceId = _createSplitCtr.fundingSourceId.value;
    }
    print('fundingSourceId :: 2 :: $fundingSourceId');

    isLoading.value = true;
    try {
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.fundingSource}/${fundingSourceId}',
      );
      if (response != null) {

        if (response.statusCode == 200) {
          var data = response.data;   
          Log.d('getFundingSource DATA :: ${data}'); 
          FundingSourceResponse.value = FundingSourceModel.fromJson(data);
          print('FundingSourceResponse :: ${FundingSourceResponse.value.fundingSource?.receivingAccountInfo?.bankName}');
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
}
