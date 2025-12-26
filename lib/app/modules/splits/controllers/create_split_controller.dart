import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/split/add_collaborators/contollers/add_collaborators_controller.dart';
import 'package:mozaic/app/modules/split/add_recoupment/controllers/add_recoupments_controller.dart';
import 'package:mozaic/app/modules/split/split_agreement/controller/split_agreement_controller.dart';
import 'package:mozaic/app/modules/splits/views/owner_split_builder_view.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class CreateSplitController extends GetxController {
  // final addCollaboratorsCtr = Get.find<AddCollaboratorsController>();
  // final addRecoupmentsController = Get.find<AddRecoupmentsController>();
  // Main contract details
  final contractId = ''.obs;
  final id = ''.obs;
  final title = 'Test Split API'.obs;
  final description = 'Test Split API from Mobile'.obs;

  Rx<SimpleSplit> splitResponseData = SimpleSplit().obs;
  Rx<CreateSplitListModel> createSplitModel = CreateSplitListModel().obs;
  dynamic createSplitDynamicModel = jsonEncode(CreateSplitListModel());
  final storage = Get.find<StorageService>();

  final titleController = TextEditingController().obs;
  final descriptionController = TextEditingController().obs;

  // Split Tiers Array with specific type
  List<dynamic> splitTiers = [].obs;

  // final splitTiers = <Map<String, dynamic>>[].obs;

  // Income Array with specific type
  List<dynamic> incomes = [].obs;

  // final incomes = <Map<String, dynamic>>[].obs;

  // Recoupables Array with specific type
  List<dynamic> recoupables = [].obs;

  // final recoupables = <Map<String, dynamic>>[].obs;

  // Additional contract details
  final tags = <dynamic>[].obs;
  final otherCollaborators = [].obs;
  final portfolioCatalogIds = <String>[].obs;
  final portfolioItemIds = <String>[].obs;
  final operationTarget = 'gross'.obs;
  final fundingSourceId = ''.obs;

  // Avatar related fields
  final hasPrivateAvatarImage = false.obs;
  final privateAvatarImage = ''.obs;
  final avatar = [].obs;

  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();
  RxBool isLoading = true.obs;

  RxBool isHowToSplitExpanded = true.obs;
  RxBool isWhatToSplitExpanded = true.obs;
  RxBool isFromSelectSplit = false.obs;

  RxBool isEditMode = false.obs;
  RxBool isReturnAfterEdit = false.obs;

  // Method to combine all details into a single contract object
  Map<String, dynamic> getContractDetails() {
    return {
      'expand': 'contact',
      'simple_split': {
        'id': contractId.value,
        'contract_id': contractId.value,
        'title': title.value,
        'description': description.value,
        'incomes': incomes,
        'split_tiers': splitTiers,
        'recoupables': recoupables,
        'tags': tags,
        // 'other_collaborators': otherCollaborators,
        'private_avatar_image': privateAvatarImage.value,
        'has_private_avatar_image': hasPrivateAvatarImage.value,
        'avatar': avatar,
        'OperationTarget': 'gross',
        // 'funding_source_id': fundingSourceId.value,
        // 'portfolio_catalog_ids': portfolioCatalogIds,
        // 'OperationTarget': operationTarget.value,
        // 'portofolio_item_ids': portfolioItemIds
      }
    };
  }

  void updateSplitId(String splitID) {
    contractId.value = splitID;
  }

  void updateFundingSourceId(String fundingId) {
    fundingSourceId.value = fundingId;
  }

  Future<void> updateSplitDetail(data) async {
    print('Create split response data ----- $data');
    SimpleSplit simpleSplit = SimpleSplit(
      id: data['id'],
      contractId: data['contract_id'],
      title: data['title'],
      description: data['description'],
      // incomes: data['incomes'] ?? [],
      // splitTiers: data['split_tiers'] ?? [],
      // recoupables: data['recoupables'] ?? [],
      // tags: data['tags'] ?? [],
      // hasPrivateAvatarImage: data['has_private_avatar_image'],
      // privateAvatarImage: data['private_avatar_image'],
      // avatar: data['avatar'] ?? [],
    );
    // if (createSplitModel.value.data == null) {
    // }
    createSplitModel.value.simpleSplit = simpleSplit;
    createSplitDynamicModel = jsonEncode(createSplitModel.value);
    print('Create Split Model ----- ${createSplitDynamicModel}');
    final storage = Get.find<StorageService>();
    storage.writeString(key: StorageKey.createSplitData, value: createSplitDynamicModel);
    // createSplitModel.value.data![0] = simpleSplit;
    // createSplitDynamicModel = jsonEncode(createSplitModel.value);
    // print('Create Split Model ----- ${createSplitDynamicModel}');
    // print('Data ----- ${data}');
    // id.value = data['id'];
    // contractId.value = data['contract_id'];
    // title.value = data['title'];
    // description.value = data['description'];
    // // incomes.value = data['incomes'];
    // // splitTiers.value = data['split_tiers'];
    // // recoupables.value = data['recoupables'];
    // incomes = data['incomes'] ?? [];
    // splitTiers = data['split_tiers'] ?? [];
    // recoupables = data['recoupables'] ?? [];
    // tags.value = data['tags'] ?? [];
    // hasPrivateAvatarImage.value = data['has_private_avatar_image'];
    // privateAvatarImage.value = data['private_avatar_image'];
    // avatar.value = data['avatar'] ?? [];
    // // operationTarget.value = data['OperationTarget'];
  }

  void updateSplitTiers(List<Map<String, Object>> tiers) {
    splitTiers = tiers;
  }

  void updateIncomes(List<Map<String, Object>> newIncomes) {
    incomes = newIncomes;
  }

  void updateRecoupables(List<Map<String, Object>> newRecoupables) {
    recoupables = newRecoupables;
  }

  void printContractDetails() {
    log('getContractDetails ::: ${jsonEncode(getContractDetails())}');
    Clipboard.setData(
      ClipboardData(text: getContractDetails().toString()),
    );
  }

  Future<void> createSplit() async {
    try {
      final response = await _apiServices.post(
        endPoint: ApiEndpoints.simpleSplit,
        reqData: getContractDetails(),
      );
      if (response != null) {
        if (response.statusCode == 200) {
          // Get.toNamed(Routes.EMPTY_SPLIT_BUILDER_VIEW);
          Toast.successToast(message: 'Split Created Successfully with ${response}');

          splitTiers.clear();
          incomes.clear();
          recoupables.clear();
          // otherCollaborators.clear();

          if (Get.isRegistered<SplitAgreementController>()) {
            Get.find<SplitAgreementController>().resetState();
          }

          // if (Get.isRegistered<AddCollaboratorsController>()) {
          //   Get.find<AddCollaboratorsController>().resetState();
          // }
          Get.toNamed('/owner-split-builder-view');
          // collaController.addedCollaborators.clear();
          isLoading.value = false;
        }
      }
    } catch (error) {
      isLoading.value = false;
    }
  }

  Map<String, dynamic> getUpdateContractDetails(String updateObject, List<Map<String, Object>> object) {
    if (updateObject == 'incomes') {
      return {
        'simple_split': {
          'id': contractId.value,
          'contract_id': contractId.value,
          'incomes': object,
        }
      };
    } else if (updateObject == 'split_tiers') {
      return {
        'simple_split': {
          'id': contractId.value,
          'contract_id': contractId.value,
          'split_tiers': object,
        }
      };
    } else if (updateObject == 'recoupables') {
      return {
        'simple_split': {
          'id': contractId.value,
          'contract_id': contractId.value,
          'recoupables': object,
        }
      };
    } else {
      return {};
    }
  }

  Future<void> updateSplit({String currentScreen = ''}) async {
    Object data = createSplitDynamicModel;
    log('Calling PUT ::  ${data}');
    try {
      LoadingOverlay.of().show();
      isLoading.value = true;
      final response = await _apiServices.put(
        // endPoint: ApiEndpoints.simpleSplit,
        endPoint: '${ApiEndpoints.simpleSplit}/${contractId.value.toString()}?group=Mozaic',
        reqData: data,
        // reqData: getUpdateContractDetails(updateObject, object),
      );
      if (response != null) {
        if (response.statusCode == 200) {
          final apiData = response.data;
          // await updateSplitDetail(response.data);
          SimpleSplit splitResponseModel = SimpleSplit.fromJson(response.data);
          createSplitDynamicModel = await storage.readString(StorageKey.createSplitData);
          createSplitModel.value.simpleSplit = splitResponseModel;
          createSplitDynamicModel = jsonEncode(createSplitModel.value);
          log('Updated create split dynamic model ----- ${createSplitDynamicModel}');
          storage.writeString(key: StorageKey.createSplitData, value: createSplitDynamicModel);
          splitResponseData.value = splitResponseModel;
          // addRecoupmentsController.selectedRecoupableList.clear();
          // addCollaboratorsCtr.splitAddedCollaboratorList.clear();
          if (Get.isRegistered<SplitAgreementController>()) {
            Get.find<SplitAgreementController>().resetState();
          }
          log('Response of put :: ${jsonEncode(response.data)}');

          if (response.data['incomes'] != null && response.data['incomes'].isNotEmpty) {
            // print('fundingSourceId :: 1 :: ${response.data['incomes'][0]['funding_source_id']}');
            fundingSourceId.value = response.data['incomes'][0]['funding_source_id'];
            // incomes.value = response.data['incomes'];
          }

          LoadingOverlay.of().hide();
          // Get.toNamed(
          //   '/owner-split-builder-view',
          //   arguments: {
          //     'data': splitResponseData.value,
          //   },
          // );
          if (currentScreen == 'Agreement') {
            isLoading.value = false;
            if (isEditMode.value) {
              isEditMode.value = false;
              isReturnAfterEdit.value = true;
              bool found = false;
              Get.until((route) {
                if (route.settings.name == '/OwnerSplitBuilderView') {
                  found = true;
                }
                return found;
              });
              if (!found) {
                Get.toNamed(Routes.OWNER_SPLIT_BUILDER_VIEW);
                Get.delete<AddCollaboratorsController>();
                Get.delete<AddRecoupmentsController>();
                Get.delete<SplitAgreementController>();
              }
            } else {
              Get.to(() => OwnerSplitBuilderView(
                    isFromSelectSplit: false,
                    splitList: splitResponseData.value,
                  ));
              Get.delete<AddCollaboratorsController>();
              Get.delete<AddRecoupmentsController>();
              Get.delete<SplitAgreementController>();
            }
          } else if (currentScreen == 'Recoupment') {
            isLoading.value = false;
            Get.toNamed(Routes.SPLIT_AGREEMENT_VIEW);
          } else if (currentScreen == 'Income') {
            isLoading.value = false;
            if (isEditMode.value) {
              isEditMode.value = false;
              isReturnAfterEdit.value = true;
              bool found = false;
              Get.until((route) {
                if (route.settings.name == '/OwnerSplitBuilderView') {
                  found = true;
                }
                return found;
              });
              if (!found) {
                Get.toNamed(Routes.OWNER_SPLIT_BUILDER_VIEW);
                Get.delete<AddCollaboratorsController>();
                Get.delete<AddRecoupmentsController>();
                Get.delete<SplitAgreementController>();
              }
            } else {
              Get.toNamed(Routes.LINK_GOOGLE_SENSE_ACCOUNT_VIEW);
            }
          } else {
            isLoading.value = false;
          }
          // collaController.addedCollaborators.clear();
        }
      }
    } catch (error) {
      LoadingOverlay.of().hide();
      isLoading.value = false;
    }
  }
}
