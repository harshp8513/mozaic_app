import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/split/add_collaborators/contollers/add_collaborators_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/split_detail_controller.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class SplitAgreementController extends GetxController {
  final createSplitCtr = Get.find<CreateSplitController>();
  final addCollaboratorsCtr = Get.find<AddCollaboratorsController>();
  SplitDetailController splitDetailController = Get.put(SplitDetailController());
  final storage = Get.find<StorageService>();

  // RxList<Users> selectedUserForSplit = <Users>[].obs;
  // RxList<Map<String, dynamic>> splitItem = <Map<String, dynamic>>[].obs;
  RxList<Rx<TextEditingController>> splitAmountControllers = <Rx<TextEditingController>>[].obs;
  RxList<FocusNode> assetNodes = <FocusNode>[].obs;

  RxDouble? leftAssets = 100.00.obs;
  RxBool isEnable = true.obs;

  // RxBool isEnable = false.obs;
  RxBool isSplits = false.obs;
  RxBool isAgreementViewLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    isAgreementViewLoading.value = true;
    final collaboratorsCount = addCollaboratorsCtr.splitAddedCollaboratorList.length;
    // for (final data in addCollaboratorsCtr.splitAddedUserList) {
    //   selectedUserForSplit.add(data);
    // }
    for (int i = 0; i < collaboratorsCount; i++) {
      splitAmountControllers.add(TextEditingController().obs);
      splitAmountControllers[i].value.text = '0.00';
      assetNodes.add(FocusNode());
    }

    splitEqually();
    isAgreementViewLoading.value = false;
  }

  void splitEqually() {
    if (isEnable.value) {
      isSplits.value = true;
      final int numberOfCollaborators = splitAmountControllers.length;
      final double equalShare = (100.00 / numberOfCollaborators);
      final String equalShareFormatted = equalShare.toStringAsFixed(2);
      double totalAfterRounding = 0.0;
      for (int i = 0; i < splitAmountControllers.length; i++) {
        splitAmountControllers[i].value.text = equalShareFormatted;
        totalAfterRounding += double.parse(equalShareFormatted);
      }
      double difference = 100.00 - totalAfterRounding;
      if (difference != 0) {
        double firstShare = double.parse(splitAmountControllers[0].value.text) + difference;
        splitAmountControllers[0].value.text = firstShare.toStringAsFixed(2);
      }
      calculateLeftAssets();
    }
  }

  void calculateLeftAssets() {
    double total = 0.0;
    for (var controller in splitAmountControllers) {
      total += double.parse(controller.value.text.isEmpty ? '0.00' : controller.value.text);
    }

    for (int i = 0; i < addCollaboratorsCtr.splitAddedCollaboratorList.length; i++) {
      addCollaboratorsCtr.splitAddedCollaboratorList[i].rate = double.parse(splitAmountControllers[i].value.text);
    }

    leftAssets?.value = 100.00 - total;
  }

  void splitAssets() {
    bool allEmpty = true;
    for (var controller in splitAmountControllers) {
      if (controller.value.text.isNotEmpty && double.parse(controller.value.text) != 0.00) {
        allEmpty = false;
        break;
      }
    }
    isSplits.value = !allEmpty;

    for (int i = 0; i < splitAmountControllers.length; i++) {
      if (splitAmountControllers[i].value.text.isEmpty) {
        if (!assetNodes[i].hasFocus) {
          splitAmountControllers[i].value.text = '0.00';
        }
      }
    }

    double total = 0.0;
    for (var controller in splitAmountControllers) {
      total += double.parse(controller.value.text.isEmpty ? '0.00' : controller.value.text);
    }

    if (total > 100.00) {
      for (int i = 0; i < splitAmountControllers.length; i++) {
        if (assetNodes[i].hasFocus) {
          // Adjust other values proportionally
          double remaining = 100.00 - double.parse(splitAmountControllers[i].value.text);
          for (int j = 0; j < splitAmountControllers.length; j++) {
            if (j != i) {
              splitAmountControllers[j].value.text = '0.00';
            }
          }
          break;
        }
      }
    }
    calculateLeftAssets();
  }

  // Add this method to reset the controller state
  Future<void> enableSplit() async {
    addCollaboratorsCtr.splitAddedCollaboratorList.forEach((element) {
      element.rate = element.rate / 100;
      element.to!.knownName = '';
      element.to!.email = '';
      element.to!.avatarUrl = '';
    });
    List<SplitTier> splitTiers = [];
    splitTiers.add(
      SplitTier(
        entity: 'tiered-group',
        id: 'tiered_001',
        ceiling: 0,
        descendents: [
          SplitTierDescendent(
            entity: 'tier',
            ceiling: 10000,
            descendents: addCollaboratorsCtr.splitAddedCollaboratorList,
            // descendents: [
            //   for (final item in selectedUserForSplit)
            //     TentacledDescendent(
            //       entity: 'flat-rate',
            //       rate: double.parse(item.rate.toString()) / 100,
            //       description: '-',
            //       from: ActivatedBy(
            //         userAccountId: await storage.readString(StorageKey.accountId) ?? '',
            //         role: 'Creator',
            //       ),
            //       to: ActivatedBy(
            //         userAccountId: item.userId,
            //         role: 'Collaborator',
            //       ),
            //     ),
            // ],
          ),
        ],
      ),
    );
    createSplitCtr.createSplitDynamicModel = await storage.readString(StorageKey.createSplitData);
    createSplitCtr.createSplitModel.value.simpleSplit!.splitTiers = splitTiers;
    createSplitCtr.createSplitDynamicModel = jsonEncode(createSplitCtr.createSplitModel.value);
    log('Create Split Model at split_tier ----- ${createSplitCtr.createSplitDynamicModel}');
    storage.writeString(key: StorageKey.createSplitData, value: createSplitCtr.createSplitDynamicModel);
    log('Create Split request ------- ${jsonEncode(splitTiers)}');
    // List<Map<String, Object>> newSplitTier = [];
    // newSplitTier.add({
    //   '\$entity': 'tiered-group',
    //   'id': 'tiered_001',
    //   'ceiling': 0,
    //   'descendents': [
    //     {
    //       '\$entity': 'tier',
    //       'ceiling': 10000,
    //       'descendents': [
    //         for (final item in splitItem)
    //           {
    //             '\$entity': 'flat-rate',
    //             'rate': double.parse(item['rate'].toString()) / 100,
    //             'description': '-',
    //             'from': {
    //               'user_account_id': await storage.readString(StorageKey.accountId),
    //               'role': 'Creator',
    //             },
    //             'to': {
    //               'user_account_id': item['id'],
    //               'role': item['role'],
    //             },
    //           },
    //       ],
    //     },
    //   ],
    // });
    //
    // print('splitTierList :: ${jsonEncode(newSplitTier)}');
    // createSplitCtr.updateSplitTiers(newSplitTier);
    // print('getUpdateContractDetails :: ${createSplitCtr.getUpdateContractDetails('split_tiers', newSplitTier)}');

    // print('getUpdateContractDetails :: ${createSplitCtr.getUpdateContractDetails('incomes', incomeObj)}');
  }

  void resetState() {
    addCollaboratorsCtr.splitAddedCollaboratorList.clear();
    for (var controller in splitAmountControllers) {
      controller.value.text = '0.00';
    }
    splitAmountControllers.clear();

    for (var node in assetNodes) {
      if (!node.hasFocus) node.unfocus();
    }
    assetNodes.clear();

    leftAssets?.value = 100.00;
    isEnable.value = false;
    isSplits.value = false;
  }

  @override
  void onClose() {
    for (var controller in splitAmountControllers) {
      controller.value.dispose();
    }
    for (var node in assetNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
