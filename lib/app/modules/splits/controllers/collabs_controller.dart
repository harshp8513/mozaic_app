import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class CollabsController extends GetxController
{
  final searchController = TextEditingController().obs;

  late TabController tabController;
  final _apiServices = Get.find<ApiServices>();
  RxBool isSplitsLoading = false.obs;
  RxBool isSorted = false.obs;
  // RxList<SplitsDetailModel> splitsDetailsList = RxList.empty();
  // RxList<DashboardSplitModel> splitsDetailsList = <DashboardSplitModel>[].obs;
  // RxList<SplitList> activeSplitsDetailsList = <SplitList>[].obs;
  // RxList<SplitList> draftSplitsDetailsList = <SplitList>[].obs;
  // RxList<SplitList> completedSplitsDetailsList = <SplitList>[].obs;
  // RxList<SplitList> expireSplitsDetailsList = <SplitList>[].obs;



  @override
  void onInit() async{
    super.onInit();
    await getBearerToken();
  }


  List<Widget> tabList = [
    Text('All'),
    Text('Active'),
    Text('Draft'),
    Text('Completed'),
    Text('Expire'),
  ];

  final authService = Get.find<AuthenticationService>();

  final storage = Get.find<StorageService>();
  String bearerToken = '';

  Future<void> getBearerToken()
  async{
    bearerToken = await storage.readString(StorageKey.bearerToken) ?? '';
  }

  RxList<SimpleSplit> allSplitsDetailsList = <SimpleSplit>[].obs;

  void setSplitData(List<SimpleSplit> value) => allSplitsDetailsList.value = value;

  PagingController<int, SimpleSplit> splitPagingController =
  PagingController(firstPageKey: 1);

  Future<void> getAllSplitsDetails(int pageKey) async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.simpleSplit,
        queryParameters: {
          'limit': 100,
          'page': pageKey,
          'latestOnly' : true
        },
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          SplitListModel splitListModel = SplitListModel.fromJson(response.data);
          setSplitData(splitListModel.data!);
          final isLastPage = splitListModel.data!.length <  GlobalConstant.pageLimit;
          Log.d('COLLABS DATA ------------');
          Log.d(splitListModel.data!);
          if (isLastPage) {
            splitPagingController.appendLastPage(allSplitsDetailsList);
          } else {
            final nextPageKey = pageKey + 1;
            splitPagingController.appendPage(allSplitsDetailsList, nextPageKey);
          }
        }
      }
    } catch (error) {
      splitPagingController.error = error;
      Log.d(error.toString());
    }
  }

  // Future<void> etAllSplitsDetails() async {
  //   isSplitsLoading.value = true;
  //   try {
  //     final response = await _apiServices.get(
  //       endPoint: '${ApiEndpoints.simpleSplit}?latestOnly=true',
  //       header: authService.user.value.tenantId!,
  //       queryParameters: {
  //         'Limit': 100,
  //         'Page': 1,
  //       },
  //     );
  //     if (response != null) {
  //       if (response.statusCode == 200) {
  //         var data = response.data['data'];
  //         SplitListModel splitListModel = SplitListModel.fromJson(response.data);
  //         allSplitsDetailsList.value = splitListModel.data!;
  //         log('Split list data ---- ${allSplitsDetailsList}');
  //         isSplitsLoading.value = false;
  //         Log.d('data Loading == ${response.data}');
  //       } else {
  //         Toast.errorToast(message: 'Something Went Wrong');
  //         isSplitsLoading.value = false;
  //       }
  //     }
  //   } on DioException catch (dioErr) {
  //     isSplitsLoading.value = false;
  //     if (dioErr.type == DioExceptionType.cancel) {
  //       return;
  //     }
  //     if (dioErr.response != null) {
  //       final data = dioErr.response!.data;
  //       Log.d('DATA - $data');
  //     } else {
  //       final data = dioErr.response!.data;
  //       Log.d('DATA - $data');
  //     }
  //     Log.e('dioErr.toString() ==== ${dioErr.toString()}');
  //   } catch (err) {
  //     isSplitsLoading.value = false;
  //     Log.e('dioErr.toString() ==== ${err.toString()}');
  //   }
  // }

  RxList selectedId = [].obs;


  List<Map> collaborators = [
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
    {
      'name': 'Eleanor P',
      'image': 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
    },
  ];

  String getImageUrl({required String contractId})
  {
    return 'https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${contractId}/image';
  }
}