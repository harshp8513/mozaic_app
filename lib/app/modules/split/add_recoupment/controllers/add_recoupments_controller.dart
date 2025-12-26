import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class AddRecoupmentsController extends GetxController {
  RxList<Collaborator> selectedCollaboratorList = RxList.empty();
  final createSplitCtr = Get.find<CreateSplitController>();
  final storage = Get.find<StorageService>();

  PagingController<int, Users> contactPagingController = PagingController(firstPageKey: 1);
  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();
  RxList<Map> searchedCollaboratorList = RxList.empty();
  RxList<Users> contactsData = <Users>[].obs;
  RxList<Recoupable> selectedRecoupableList = <Recoupable>[].obs;

  // final amountController = TextEditingController().obs;
  // final percentageController = TextEditingController().obs;
  // final descriptionController = TextEditingController().obs;

  void setContactData(List<Users> value) => contactsData.value = value;
  RxList<Map<String, Object>> collaboratorList = <Map<String, Object>>[].obs;

  RxList<RecoupmentDetail> recoupmentDetails = RxList.empty();

  void addRecoupment() {
    // recoupmentList.add(false);
    selectedRecoupableList.add(
      Recoupable(
        entity: '',
        amount: 0.0,
        balance: 0.0,
        maximumTake: 0.0,
        takeMethod: '',
        description: '',
        from: ActivatedBy(),
        to: ActivatedBy(),
        percentageController: TextEditingController(),
        amountController: TextEditingController(),
        descriptionController: TextEditingController(),
      ),
    );
    log('Recoupable list after add ----- ${jsonEncode(selectedRecoupableList)}');
    // recoupmentDetails.add(
    //   RecoupmentDetail(
    //     amount: 0.0,
    //     percentage: 0.0,
    //     description: '',
    //     collaborators: [],
    //     amountController: TextEditingController(),
    //     percentageController: TextEditingController(),
    //     descriptionController: TextEditingController(),
    //     selectedCollaborator: RxMap<String, dynamic>(),
    //     isOpen: false.obs, // Add this line to initialize the isOpen RxMa
    //   ),
    // );
  }

  void deleteRecoupment(int index) {
    selectedRecoupableList.removeAt(index);
    log('Recoupable list after delete ----- ${jsonEncode(selectedRecoupableList)}');
  }

  //
  // void updateRecoupmentAmount(int index, String value) {
  //   recoupmentDetails[index].amount = double.tryParse(value) ?? 0.0;
  //   recoupmentDetails[index].amountController.text = value;
  //   recoupmentDetails.refresh();
  // }
  //
  // void updateRecoupmentPercentage(int index, String value) {
  //   recoupmentDetails[index].percentage = double.tryParse(value) ?? 0.0;
  //   recoupmentDetails[index].percentageController.text = value;
  //   recoupmentDetails.refresh();
  // }
  //
  // void updateRecoupmentDescription(int index, String value) {
  //   Log.d('value :: $value ${index}');
  //   recoupmentDetails[index].description = value;
  //   recoupmentDetails[index].descriptionController.text = value;
  //   recoupmentDetails.refresh();
  // }

  void addCollaborator(Collaborator collaborator) {
    if (!selectedCollaboratorList.contains(collaborator)) {
      selectedCollaboratorList.add(collaborator);
    }
  }

  // void removeCollaborator(Collaborator collaborator) {
  //   selectedCollaboratorList.remove(collaborator);
  // }

  // void addCollaboratorToRecoupment(int recoupmentIndex, Collaborator collaborator) {
  //   if (!recoupmentDetails[recoupmentIndex].collaborators.contains(collaborator)) {
  //     recoupmentDetails[recoupmentIndex].collaborators.add(collaborator);
  //     recoupmentDetails.refresh();
  //   }
  // }
  //
  // void removeCollaboratorFromRecoupment(int recoupmentIndex, Collaborator collaborator) {
  //   recoupmentDetails[recoupmentIndex].collaborators.remove(collaborator);
  //   recoupmentDetails.refresh();
  // }

  // Initialize with a dummy sheet for testing
  @override
  void onInit() {
    if (Get.arguments != null) {
      selectedRecoupableList.value = Get.arguments['recoupable'] ?? [];
      selectedRecoupableList.forEach((element) {
        element.amountController.text = element.amount.toString();
        element.percentageController.text = element.maximumTake.toString();
        element.descriptionController.text = element.description;
      });
      log('Recoupable list after Get argument ----- ${jsonEncode(selectedRecoupableList)}');
    } else {
      addRecoupment();
    }
    getContacts(1);
    super.onInit();
  }

  Future<void> getContacts(int pageKey) async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getContacts,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': pageKey,
        },
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          Contacts contactData = Contacts.fromJson(response.data);
          setContactData(contactData.data!);
          final isLastPage = contactData.data!.length < GlobalConstant.pageLimit;

          // Process the new contacts first
          List<Map<String, Object>> newCollaborators = [];
          for (Users user in contactsData) {
            newCollaborators.add({
              'user_account_id': user.userId ?? '',
              'profileImage': user.avatarUrl ?? AppImages.profileCollaborator,
              'name': user.displayName ?? '',
              'email': user.emailAddresses![0].address ?? '',
            });
          }

          // Update the lists
          collaboratorList.addAll(newCollaborators);
          searchedCollaboratorList.addAll(newCollaborators);

          // Handle pagination after processing the data
          if (isLastPage) {
            contactPagingController.appendLastPage(contactsData);
          } else {
            final nextPageKey = pageKey + 1;
            contactPagingController.appendPage(contactsData, nextPageKey);
          }

          Log.d('searchedCollaboratorList :: ${searchedCollaboratorList.length}');
        }
      }
    } catch (error) {
      contactPagingController.error = error;
      Log.d(error.toString());
    }
  }

  // void toggleSelected(int selectedCollabIndex, int index) {
  //   final Map<String, dynamic> item = Map<String, dynamic>.from(searchedCollaboratorList[index]);
  //
  //   recoupmentDetails[selectedCollabIndex].selectedCollaborator.value = Map<String, Object>.from(item);
  //   print(' selectedCollaborator :: ${recoupmentDetails[selectedCollabIndex].selectedCollaborator.value}');
  // }

  Future<void> createRecoupable() async {
    selectedRecoupableList.forEach((element) {
      element.to!.knownName = '';
      element.to!.email = '';
      element.to!.avatarUrl = '';
    });
    // List<Recoupable> recoupable = [];
    // for (final item in recoupmentDetails)
    //   recoupable.add(
    //     Recoupable(
    //       entity: 'recoupable',
    //       amount: item.amount,
    //       balance: 0,
    //       maximumTake: item.percentage,
    //       takeMethod: 'AsRate',
    //       description: item.description.toString(),
    //       from: ActivatedBy(userAccountId: await storage.readString(StorageKey.accountId) ?? '', role: 'Creator'),
    //       to: ActivatedBy(userAccountId: item.selectedCollaborator['user_account_id'], role: 'Artist'),
    //       percentageController: TextEditingController(),
    //       amountController: TextEditingController(),
    //       descriptionController: TextEditingController(),
    //     ),
    //   );
    createSplitCtr.createSplitDynamicModel = await storage.readString(StorageKey.createSplitData);
    createSplitCtr.createSplitModel.value.simpleSplit!.recoupables = selectedRecoupableList;
    createSplitCtr.createSplitDynamicModel = jsonEncode(createSplitCtr.createSplitModel.value);
    log('Create Split Model at recoupable ----- ${createSplitCtr.createSplitDynamicModel}');
    storage.writeString(key: StorageKey.createSplitData, value: createSplitCtr.createSplitDynamicModel);
    log('Create Split request ------- ${jsonEncode(selectedRecoupableList)}');
    // createSplitCtr.updateRecoupables(newRecoupables);
    // Get.toNamed('/owner-split-builder-view');

    // print('getUpdateContractDetails :: ${createSplitCtr.getUpdateContractDetails('recoupables', newRecoupables)}');
  }
}

class Collaborator {
  final String name;
  final String email;
  final String imageUrl;
  bool isSelected;

  Collaborator({
    required this.name,
    required this.email,
    required this.imageUrl,
    this.isSelected = false,
  });
}

class RecoupmentDetail {
  double amount;
  double percentage;
  String description;
  List<Collaborator> collaborators;
  TextEditingController amountController;
  TextEditingController percentageController;
  TextEditingController descriptionController;
  RxMap<String, dynamic> selectedCollaborator;
  Rx<bool> isOpen;

  RecoupmentDetail({
    this.amount = 0.0,
    this.percentage = 0.0,
    this.description = '',
    required this.collaborators,
    required this.amountController,
    required this.percentageController,
    required this.descriptionController,
    required this.selectedCollaborator,
    required this.isOpen,
  });
}
