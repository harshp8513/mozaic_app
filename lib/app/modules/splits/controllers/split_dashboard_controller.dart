import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class ChartDataPoint {
  final DateTime date;
  final double value;
  final String formattedDate;

  ChartDataPoint({
    required this.date,
    required this.value,
  }) : formattedDate = DateFormat('MMM dd, yyyy').format(date);
}

class SplitDashboardController extends GetxController {
  final selectedTab = 0.obs;
  RxList<TransactionDetail> recentTransactionList = <TransactionDetail>[].obs;
  int selectedTransactionIndex = -1;

  final _apiServices = Get.find<ApiServices>();
  RxBool isSplitsLoading = false.obs;
  RxBool isSplitsImageLoading = false.obs;
  RxBool isCollaboratorsLoading = false.obs;

  RxList<SimpleSplit> splitsDetailsList = <SimpleSplit>[].obs;
  final Rx<Contacts> _userContacts = Contacts().obs;

  RxString draftSplitID = ''.obs;
  RxString splitImage = ''.obs;

  RxList<Users> collaboratorList = RxList.empty();
  RxList<Users> searchedCollaboratorList = RxList.empty();
  final collaboratorsSearchController = TextEditingController().obs;

  Rx<Contacts> get userContacts => _userContacts;
  final authService = Get.find<AuthenticationService>();

  CreateSplitController _createSplitCtr = Get.put(CreateSplitController());

  final storage = Get.find<StorageService>();
  String bearerToken = '';

  Future<void> getBearerToken()
  async{
    bearerToken = await storage.readString(StorageKey.bearerToken) ?? '';
  }

  @override
  void onInit() {
    super.onInit();
    getTopCollaborators();
    getAllSplitsDetails();
    getBearerToken();
  }

  final List<ChartDataPoint> chartData = [
    ChartDataPoint(date: DateTime(2025, 1, 1), value: 50),
    ChartDataPoint(date: DateTime(2025, 2, 1), value: 100),
    ChartDataPoint(date: DateTime(2025, 3, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 4, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 5, 1), value: 250),
    ChartDataPoint(date: DateTime(2025, 6, 1), value: 150),
    ChartDataPoint(date: DateTime(2025, 7, 1), value: 200),
    ChartDataPoint(date: DateTime(2025, 8, 1), value: 400),
    ChartDataPoint(date: DateTime(2025, 9, 1), value: 500),
    ChartDataPoint(date: DateTime(2025, 10, 1), value: 750),
    ChartDataPoint(date: DateTime(2025, 11, 1), value: 900),
    ChartDataPoint(date: DateTime(2025, 12, 1), value: 1000),
  ];

  List<FlSpot> getChartData() {
    return chartData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();
  }

  String getTooltipDate(int index) {
    if (index >= 0 && index < chartData.length) {
      return chartData[index].formattedDate;
    }
    return '';
  }

  double getMinY() =>
      chartData.map((e) => e.value).reduce((a, b) => a < b ? a : b);

  double getMaxY() =>
      chartData.map((e) => e.value).reduce((a, b) => a > b ? a : b);

  void setSelectedTransactionIndex(int index) {
    selectedTransactionIndex = index;
  }

  // RxList<DashboardSplitModel> dashboardSplitModelList = <DashboardSplitModel>[].obs;

  Future<void> getAllSplitsDetails() async {
    isSplitsLoading.value = true;
    try {
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.simpleSplit}?latestOnly=true',
        header: authService.user.value.tenantId!,
        queryParameters: {
          'Limit': 100,
          'Page': 1,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          SplitListModel splitListModel = SplitListModel.fromJson(response.data);
          splitsDetailsList.value = splitListModel.data!;
          log('Split list data ---- ${splitsDetailsList}');
          isSplitsLoading.value = false;
          // data.forEach((element) async{
          //   // print('https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${element['id']}/image');
          //   dashboardSplitModelList.add(DashboardSplitModel(
          //     image: 'https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${element['id']}/image',
          //     id: element['id'] ?? '',
          //     title: element['title'] ?? '',
          //     description: element['description'] ?? '',
          //     startDate: element['start_date'] == null ? null : DateTime.parse(element['start_date']),
          //     endDate: element['end_date'] == null ? null : DateTime.parse(element['end_date']),
          //     isActive: element['is_active'] ?? false,
          //   ));
          // });
          // splitsDetailModel.value = SplitsDetailModel.fromJson(data);
          Log.d('data Loading == ${response.data}');
        } else {
          Toast.errorToast(message: 'Something Went Wrong');
          isSplitsLoading.value = false;
        }
      }
    } on DioException catch (dioErr) {
      isSplitsLoading.value = false;
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isSplitsLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  Future<void> getTopCollaborators() async {
    try {
      isCollaboratorsLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getContacts,
        header: authService.user.value.tenantId!,
        queryParameters: {
          'Limit': 1000,
          'include_self': false,
          'sort_by_field_name': 'knownName',
          'sort_by_ascending': true,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Contacts c = Contacts.fromJson(data);
          Log.d('data Loading == ${response.data}');
          userContacts.value = c;
          collaboratorList.value = userContacts.value.data!;
          isCollaboratorsLoading.value = false;
        } else {
          isCollaboratorsLoading.value = false;
        }
      } else {
        isCollaboratorsLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isCollaboratorsLoading.value = false;
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isCollaboratorsLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  Future<void> createSplitAsDraft() async {
    try {
      LoadingOverlay.of().show();
      var reqData = {
        'simple_split': {'title': 'Simple split', 'description': 'Description'}
      };

      Log.d('req --- ${jsonEncode(reqData)}');

      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.simpleSplit}?group=Mozaic',
        reqData: reqData,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          draftSplitID.value = data['contract_id'];
          Log.d('data Loading == ${response.data}');
          _createSplitCtr.updateSplitId(data['contract_id']);
          // _createSplitCtr.updateFundingSourceId(data['funding_source_id']);
          // postFundingSource()
          await _createSplitCtr.updateSplitDetail(data);
          LoadingOverlay.of().hide();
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
    }
  }

  Future<bool> postFundingSource() async {
    LoadingOverlay.of().show();
    var reqData = {
      'type': 'invoice',
      'simulated_info': {'amount': 0},
      'balance_type': 'account',
      'amount': {
        'currency': 'USD',
        'wallet_id': 'stripe-us',
        'quantity': 5,
        'source_currency': 'string',
        'source_quantity': 0,
        'exchange_rate': 0,
        'rate_date': '2025-05-01T04:17:23.501Z'
      },
      'invoice_id': 'string',
      'memo': 'string',
      'external_id': 'string'
    };

    try {
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.fundingSource}',
        reqData: reqData,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('postFundingSource DATA :: ${data}');
        }
        LoadingOverlay.of().hide();
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      LoadingOverlay.of().hide();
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
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('Error in getConnectedAccounts: ${err.toString()}');
      return false;
    }
  }

  RxString searchString = ''.obs;
  RxBool isSearchActive = false.obs;

  Future<void> searchList(String value) async {
    searchString.value = value.toLowerCase();
    if (value.isEmpty) {
      // Reset search
      isSearchActive = false.obs;
      searchString.value = '';
      searchedCollaboratorList.value = List.from(collaboratorList);
      searchedCollaboratorList.refresh();
      // contactPagingController.refresh(); // This will reload all items
    } else {
      isSearchActive = true.obs;
      // Clear current results
      searchedCollaboratorList.clear();

      // Filter collaborators
      for (var filterCollaborator in collaboratorList) {
        String name = filterCollaborator.knownName.toString().toLowerCase();
        String email = filterCollaborator.emailAddresses![0].address
            .toString()
            .toLowerCase();

        if (name.contains(searchString.value) ||
            email.contains(searchString.value)) {
          searchedCollaboratorList.add(filterCollaborator);
        }
      }

      searchedCollaboratorList.refresh();
      print('Search results count: ${searchedCollaboratorList.length}');
    }
  }

  Future<void> getSplitImage({required id}) async {
    try {
      splitImage.value = '';
      isSplitsImageLoading.value = true;
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.simpleSplit}/${id}/image',
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          splitImage.value = data;
          Log.d('IMAGE DATA - $data');
          isSplitsImageLoading.value = false;
        } else {
          splitImage.value = '';
          isSplitsImageLoading.value = false;
        }
      } else {
        splitImage.value = '';
        isSplitsImageLoading.value = false;
      }
    } on DioException catch (dioErr) {
      splitImage.value = '';
      isSplitsImageLoading.value = false;
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isSplitsImageLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  String getImageUrl({required String contractId})
  {
    return 'https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${contractId}/image';
  }


}
