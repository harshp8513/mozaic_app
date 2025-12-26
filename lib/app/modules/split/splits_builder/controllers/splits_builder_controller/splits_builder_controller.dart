import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/portfolio/models/portfolio_item.dart';
import 'package:mozaic/app/modules/portfolio/models/portfolio_response.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/add_assets_source/add_assets_source_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class SplitsBuilderController extends GetxController {
  final searchController = TextEditingController().obs;
  final _apiServices = Get.find<ApiServices>();
  final storage = Get.find<StorageService>();
  final addAssetsSourceController = Get.find<AddAssetsSourceController>();
  CreateSplitController createSplitCtr = Get.put(CreateSplitController());

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore =
      false.obs; // Add this for pagination loading state
  final RxBool hasMoreItems = true.obs; // Track if more items are available
  final RxInt currentPage = 1.obs; // Track current page
  final int itemsPerPage = 10; // Items per page

  final RxList dateFilter = ['Most Recent', 'Least Recent'].obs;
  final RxList countFilter = ['Most Recent', 'Least Recent'].obs;
  late RxString selectedDateFilter = ''.obs;
  late RxString selectedCountFilter = ''.obs;

  late TabController tabController;

  Rx<PortfolioResponse> portfolioResponse = PortfolioResponse().obs;
  RxList<PortfolioItem> portfolioItems = <PortfolioItem>[].obs;

  RxList<PortfolioItem> filteredPortfolioItems = <PortfolioItem>[].obs;

  bool isRefreshItems = false;
  String youtubeChannelId = '';

  Future<void> onInit() async {
    super.onInit();
    var channelId = await storage.readString(StorageKey.youtubeChannelId);

    List args = Get.arguments ?? [];
    isRefreshItems = args.length > 0 ? Get.arguments[0] : false;
    youtubeChannelId = args.length > 0
        ? Get.arguments[1] != ''
            ? Get.arguments[1]
            : channelId
        : channelId;
    print('isRefreshItems ==== $isRefreshItems');
    getPortfolioItems();
    print('youtubeChannelId ==== $youtubeChannelId');
  }

  List<Widget> tabList = [
    Text('All'),
    Text('Videos'),
    Text('Shorts'),
    Text('Livestreams'),
  ];

  RxList<String> selectedId = <String>[].obs;
  Rx<Income> incomeObj = Income().obs;

  updateSplit() async {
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
      portfolioItemIds: selectedId,
    );
    // List<Income> income = jsonDecode(incomeObj);
    final storage = Get.find<StorageService>();
    createSplitCtr.createSplitDynamicModel =
        await storage.readString(StorageKey.createSplitData);
    if (createSplitCtr.createSplitModel.value.simpleSplit == null) {
      createSplitCtr.createSplitModel.value.simpleSplit = SimpleSplit();
    }
    if (createSplitCtr.createSplitModel.value.simpleSplit!.incomes == null ||
        createSplitCtr.createSplitModel.value.simpleSplit!.incomes!.isEmpty) {
      createSplitCtr.createSplitModel.value.simpleSplit!.incomes = [Income()];
    }
    createSplitCtr.createSplitModel.value.simpleSplit!.incomes![0] =
        incomeObj.value;
    createSplitCtr.createSplitDynamicModel =
        jsonEncode(createSplitCtr.createSplitModel.value);
    print(
        'Create Split Model at youtube ----- ${createSplitCtr.createSplitDynamicModel}');
    storage.writeString(
        key: StorageKey.createSplitData,
        value: createSplitCtr.createSplitDynamicModel);
    // createSplitCtr.updateIncomes(incomeObj);
    await createSplitCtr.updateSplit(currentScreen: 'Income');
  }

  RxList<PortfolioItem> mostRecentVideos = <PortfolioItem>[].obs;
  RxList<PortfolioItem> leastRecentVideos = <PortfolioItem>[].obs;

  void filterPortfolioItems() {
    String searchText = searchController.value.text.toLowerCase();
    if (searchText.isEmpty) {
      filteredPortfolioItems.value = portfolioItems;
    } else {
      filteredPortfolioItems.value = portfolioItems.where((item) {
        return item.title?.toLowerCase().contains(searchText) ?? false;
      }).toList();

      print('Search results count: ${filteredPortfolioItems.length}');
    }
  }

  void updateRecentVideos() {
    List<PortfolioItem> sortedItems = List.from(portfolioItems);
    print('selectedDateFilter.value :: ${selectedDateFilter.value}');
    print('selectedCountFilter.value :: ${selectedCountFilter.value}');

    if (selectedDateFilter.value == 'Most Recent') {
      sortedItems.sort((a, b) {
        if (a.publishedAt == null && b.publishedAt == null) return 0;
        if (a.publishedAt == null) return 1;
        if (b.publishedAt == null) return -1;
        return b.publishedAt!.compareTo(a.publishedAt!);
      });
      filteredPortfolioItems.value = sortedItems.take(5).toList();
    }

    if (selectedDateFilter.value == 'Least Recent') {
      sortedItems.sort((a, b) {
        if (a.publishedAt == null && b.publishedAt == null) return 0;
        if (a.publishedAt == null) return 1;
        if (b.publishedAt == null) return -1;
        return a.publishedAt!.compareTo(b.publishedAt!);
      });
      filteredPortfolioItems.value = sortedItems.take(5).toList();
    }

    print(
        'Filter Most/Least recent videos count: ${filteredPortfolioItems.value.length}');
  }

  void resetFilter() {
    List<PortfolioItem> sortedItems = List.from(portfolioItems);

    filteredPortfolioItems.value = portfolioItems;
    print(
        'Filter Most/Least recent videos count: ${filteredPortfolioItems.value.length}');
  }

  Future<bool> getPortfolioItems({bool loadMore = false}) async {
    if (loadMore) {
      isLoadingMore.value = true;
      isRefreshItems = false;
    } else {
      isLoading.value = true;
      currentPage.value = 1;
      portfolioItems.clear();
      filteredPortfolioItems.clear();
    }

    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.connectItem,
        queryParameters: {
          'ChannelId': youtubeChannelId,
          'RefreshItems': isRefreshItems,
          'refreshitems': true,
          'Limit': itemsPerPage,
          'Page': currentPage.value,
        },
      );
      if (response != null) {
        Log.d('portfolioItems statusCode :: ${response.statusCode}');

        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('portfolioItems DATA :: ${data['data']}');

          // Create temporary variables instead of directly updating Rx variables
          final tempResponse = PortfolioResponse.fromJson(data);

          // Get all items first
          var allItems = tempResponse.data ?? [];
          if (!loadMore) {
            // Only initialize selectedId when loading the first page
            selectedId.value = addAssetsSourceController.addedIncome.value.portfolioItemIds ?? [];
          }
          // Remove the problematic loop that was adding all items
          // filteredPortfolioItems.forEach((element) {
          //   selectedId.contains(element.id);
          //   selectedId.add(element.id!);
          // });
          // Filter out items with type "Channel"
          final tempItems = allItems
              .where((item) => item.type?.toLowerCase() != 'channel')
              .toList();

          // Check if we have more items to load
          hasMoreItems.value =
              tempItems.isNotEmpty && tempItems.length >= itemsPerPage;

          if (loadMore) {
            // Append new items to existing list
            portfolioItems.addAll(tempItems);
            filteredPortfolioItems.addAll(tempItems);
          } else {
            // Replace existing items
            portfolioItems.assignAll(tempItems);
            filteredPortfolioItems.assignAll(tempItems);
          }

          // Increment page number for next load
          if (tempItems.isNotEmpty) {
            currentPage.value++;
          }

          Log.d(
              'portfolioItems count after filtering :: ${portfolioItems.length}');

          // Call update to ensure UI rebuilds properly
          update();
        }

        if (loadMore) {
          isLoadingMore.value = false;
        } else {
          isLoading.value = false;
        }
        return true;
      } else {
        if (loadMore) {
          isLoadingMore.value = false;
        } else {
          isLoading.value = false;
        }
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (loadMore) {
        isLoadingMore.value = false;
      } else {
        isLoading.value = false;
      }
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        // Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        // Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      if (loadMore) {
        isLoadingMore.value = false;
      } else {
        isLoading.value = false;
      }
      if (err != null && err.toString() != '') {
        // Toast.errorToast(message: err.toString());
      } else {
        // Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  // Function to load more items when user scrolls to bottom
  void loadMoreItems() {
    if (!isLoadingMore.value && !isLoading.value && hasMoreItems.value) {
      getPortfolioItems(loadMore: true);
    }
  }

  // Apply date filter selection
  void applyDateFilter(String filter) {
    selectedDateFilter.value = filter;

    if (filter == 'Most Recent') {
      // Use most recent videos
      filteredPortfolioItems.value = mostRecentVideos;
    } else if (filter == 'Least Recent') {
      // Use least recent videos
      filteredPortfolioItems.value = leastRecentVideos;
    } else {
      // Reset to all videos
      filteredPortfolioItems.value = portfolioItems;
    }
  }
}
