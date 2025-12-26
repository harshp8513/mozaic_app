import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/network/controllers/network_tab_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class AddCollaboratorsController extends GetxController {
  final collaboratorsSearchController = TextEditingController().obs;
  final collaboratorsNameController = TextEditingController().obs;
  final collaboratorsEmailController = TextEditingController().obs;
  final collaboratorsEmailMessageController = TextEditingController().obs;
  NetworkTabController networkController = Get.put(NetworkTabController());
  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();
  CreateSplitController _createSplitCtr = Get.put(CreateSplitController());

  PagingController<int, Users> contactPagingController = PagingController(firstPageKey: 1);

  RxList<Map<String, Object>> collaboratorList = <Map<String, Object>>[].obs;
  RxList<Map> searchedCollaboratorList = RxList.empty();
  RxString searchString = ''.obs;

  RxList<Map<String, dynamic>> addedCollaborators = <Map<String, dynamic>>[].obs;

  RxBool isLoading = true.obs;
  RxBool isSearchActive = false.obs;

  RxBool isDisplayInvite = false.obs;
  RxList<Users> contactsData = <Users>[].obs;

  RxList<TentacledDescendent> splitAddedCollaboratorList = <TentacledDescendent>[].obs;
  RxList<Recoupable> splitAddedRecoupableList = <Recoupable>[].obs;

  void setContactData(List<Users> value) => contactsData.value = value;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      splitAddedCollaboratorList.value = Get.arguments['collaborators'] ?? [];
      _createSplitCtr.createSplitModel.value.simpleSplit = Get.arguments['splitData'] ?? SimpleSplit();
      splitAddedRecoupableList.value = Get.arguments['recoupable'] ?? [];
      splitAddedCollaboratorList.forEach((element) {
        element.isAdded = true;
      });
      _createSplitCtr.updateSplitId(_createSplitCtr.createSplitModel.value.simpleSplit!.contractId);
      log('Crate split model ----- ${jsonEncode(_createSplitCtr.createSplitModel.value)}');
      log('Edit data from owner ----- ${jsonEncode(splitAddedCollaboratorList)}');
    }
    getContacts(1);
  }

  void toggleSelected(int index) {
    final Map<String, dynamic> item = Map<String, dynamic>.from(searchedCollaboratorList[index]);
    int cIndex = collaboratorList.indexWhere((c) => c['id'] == item['id']); // Use ID for comparison instead of name
    final Map<String, dynamic> cItem = Map<String, dynamic>.from(collaboratorList[cIndex]);
    final bool newAddedState = !(item['isAdded'] as bool);

    searchedCollaboratorList[index] = {
      ...item,
      'isAdded': newAddedState,
    };
    collaboratorList[cIndex] = {
      ...cItem,
      'isAdded': newAddedState,
    };

    // Update addedCollaborators list
    if (newAddedState) {
      addedCollaborators.add(Map<String, dynamic>.from(item));
    } else {
      addedCollaborators.removeWhere((collab) => collab['name'] == item['name']);
    }

    print(' addedCollaborators :: ${addedCollaborators}');
    _createSplitCtr.otherCollaborators(addedCollaborators);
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
              'contact_id': user.id ?? '',
              'user_id': user.id ?? '',
              'user_account_id': user.userId ?? '',
              'first_name': user.firstName ?? '',
              'last_name': user.lastName ?? '',
              'role': 'Collaborator',
              'profileImage': user.avatarUrl ?? AppImages.profileCollaborator,
              'name': user.displayName ?? '',
              'email': user.emailAddresses![0].address ?? '',
              'isAdded': false,
              'mobile_number': user.phoneNumbers![0].number ?? '',
              'id': user.id ?? '',
              'phoneNumber': user.phoneNumbers![0].number ?? '',
            });
          }

          // Update the lists
          collaboratorList.addAll(newCollaborators);
          if (searchString.isEmpty) {
            searchedCollaboratorList.addAll(newCollaborators);
          }

          // Handle pagination after processing the data
          if (isLastPage) {
            contactPagingController.appendLastPage(contactsData);
          } else {
            final nextPageKey = pageKey + 1;
            contactPagingController.appendPage(contactsData, nextPageKey);
          }

          isLoading.value = false;
          Log.d('searchedCollaboratorList :: ${searchedCollaboratorList.length}');
        }
      }
    } catch (error) {
      contactPagingController.error = error;
      Log.d(error.toString());
      isLoading.value = false;
    }
  }

  Future<void> searchList(String value) async {
    searchString.value = value.toLowerCase();
    if (value.isEmpty) {
      // Reset search
      isSearchActive = false.obs;
      searchString.value = '';
      searchedCollaboratorList.value = List.from(collaboratorList);
      contactPagingController.refresh();
    } else {
      isSearchActive = true.obs;
      // Clear current results
      searchedCollaboratorList.clear();

      // Filter collaborators
      for (var filterCollaborator in collaboratorList) {
        String name = filterCollaborator['name'].toString().toLowerCase();
        String email = filterCollaborator['email'].toString().toLowerCase();

        if (name.contains(searchString.value) || email.contains(searchString.value)) {
          searchedCollaboratorList.add(filterCollaborator);
        }
      }

      print('Search results count: ${searchedCollaboratorList.length}');

      // Filter the Users objects for the paging controller
      List<Users> filteredUsers = contactsData.where((user) {
        String name = (user.displayName ?? '').toLowerCase();
        String email = (user.emailAddresses?.isNotEmpty == true ? user.emailAddresses![0].address ?? '' : '').toLowerCase();
        return name.contains(searchString.value) || email.contains(searchString.value);
      }).toList();

      // Important: Reset the paging controller with filtered results
      contactPagingController.itemList = filteredUsers;

      // Force UI update by notifying listeners
      contactPagingController.notifyListeners();

      // Handle empty results case
      if (searchedCollaboratorList.isEmpty) {
        if (searchString.value.isValidEmail()) {
          isDisplayInvite.value = true;
        } else {
          isDisplayInvite.value = false;
        }
      } else {
        isDisplayInvite.value = false;
      }
    }
  }

  // Add this method to reset the controller state
  void resetState() {
    // Clear text controllers
    collaboratorsSearchController.value.clear();
    collaboratorsNameController.value.clear();
    collaboratorsEmailController.value.clear();
    collaboratorsEmailMessageController.value.clear();

    // Reset search string
    searchString.value = '';

    // Clear lists but keep the base collaborator list
    addedCollaborators.clear();

    // Update the UI state
    isDisplayInvite.value = false;

    // Reset the search list to show all collaborators
    searchedCollaboratorList.value = List.from(collaboratorList);

    // Reset added state in collaborator lists
    for (int i = 0; i < collaboratorList.length; i++) {
      final Map<String, dynamic> item = Map<String, dynamic>.from(collaboratorList[i]);
      collaboratorList[i] = {
        ...item,
        'isAdded': false,
      };
    }

    for (int i = 0; i < searchedCollaboratorList.length; i++) {
      final Map<String, dynamic> item = Map<String, dynamic>.from(searchedCollaboratorList[i]);
      searchedCollaboratorList[i] = {
        ...item,
        'isAdded': false,
      };
    }
  }

  void removeAddedCollab(index) {
    final collaborator = addedCollaborators[index];

    final searchIndex = searchedCollaboratorList.indexWhere((item) => item['id'] == collaborator['id']);

    final collabIndex = collaboratorList.indexWhere((item) => item['id'] == collaborator['id']);

    if (searchIndex != -1) {
      final item = Map<String, dynamic>.from(searchedCollaboratorList[searchIndex]);
      searchedCollaboratorList[searchIndex] = {
        ...item,
        'isAdded': false,
      };
    }

    if (collabIndex != -1) {
      final item = Map<String, dynamic>.from(collaboratorList[collabIndex]);
      collaboratorList[collabIndex] = {
        ...item,
        'isAdded': false,
      };
    }

    addedCollaborators.removeAt(index);

    _createSplitCtr.otherCollaborators(addedCollaborators);
  }
}

extension EmailValidator on String {
  bool isValidEmail() {
    return RegExp(
            r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
        .hasMatch(this);
  }
}
