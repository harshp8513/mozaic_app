import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class TopCollaboratorsController extends GetxController
{
  @override
  void onInit() {
    // TODO: implement onInit
    getTopCollaborators();
    super.onInit();
  }

  final _apiServices = Get.find<ApiServices>();
  RxBool isCollaboratorsLoading = false.obs;

  RxList<Users> collaboratorList = RxList.empty();
  RxList<Users> searchedCollaboratorList = RxList.empty();
  final collaboratorsSearchController = TextEditingController().obs;

  final Rx<Contacts> _userContacts = Contacts().obs;
  Rx<Contacts> get userContacts => _userContacts;
  final authService = Get.find<AuthenticationService>();

  RxString searchString = ''.obs;
  RxBool isSearchActive = false.obs;

  Future<void> getTopCollaborators() async {
    try {
      isCollaboratorsLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getContacts,
        header: authService.user.value.tenantId!,
        queryParameters: {
          'Limit': 1000,
          'include_self' : false,
          'sort_by_field_name' : 'knownName',
          'sort_by_ascending' : true,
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
        String email = filterCollaborator.emailAddresses![0].address.toString().toLowerCase();

        if (name.contains(searchString.value) ||
            email.contains(searchString.value)) {
          searchedCollaboratorList.add(filterCollaborator);
        }
      }
      searchedCollaboratorList.refresh();
      print('Search results count: ${searchedCollaboratorList.length}');
    }
  }
}