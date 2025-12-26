import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/requestcontactmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class NetworkTabController extends GetxController {
  RxInt currentIndex = 0.obs;
  final contactSearchController = TextEditingController().obs;
  final invitesSearchController = TextEditingController().obs;

  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();

  RxBool isContactSearchEnable = false.obs;
  RxBool isInviteSearchEnable = false.obs;

  RxInt invitationCount = 0.obs;

  RxList<Users> contactSearchData = <Users>[].obs;
  RxList<UserRequestData> inviteSearchData = <UserRequestData>[].obs;

  RxList<Users> contactsData = <Users>[].obs;

  void setContactData(List<Users> value) => contactsData.value = value;

  PagingController<int, Users> contactPagingController =
      PagingController(firstPageKey: 1);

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
          final isLastPage = contactData.data!.length <  GlobalConstant.pageLimit;
          if (isLastPage) {
            contactPagingController.appendLastPage(contactsData);
          } else {
            final nextPageKey = pageKey + 1;
            contactPagingController.appendPage(contactsData, nextPageKey);
          }
        }
      }
    } catch (error) {
      contactPagingController.error = error;
      Log.d(error.toString());
    }
  }

  RxList<UserRequestData> userRequestData = <UserRequestData>[].obs;

  void setUserRequestData(List<UserRequestData> value) =>
      userRequestData.value = value;

  PagingController<int, UserRequestData> invitesPagingController =
      PagingController(firstPageKey: 1);

  Future<void> getRequestContact(int pageKey) async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getRequestContacts,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': pageKey,
          'ContactStatus': 'invited'
        },
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          RequestContact contactData = RequestContact.fromJson(response.data);
          invitationCount.value = contactData.count ?? 0;
          setUserRequestData(contactData.data!);
          final isLastPage = contactData.data!.length < 10;
          if (isLastPage) {
            invitesPagingController.appendLastPage(userRequestData);
          } else {
            final nextPageKey = pageKey + 1;
            invitesPagingController.appendPage(userRequestData, nextPageKey);
          }
        }
      }
    } catch (error) {
      invitesPagingController.error = error;
      Log.d(error.toString());
    }
  }

  Future<bool> acceptContact({required String id, required int index}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.acceptInvitation}/${id}/accept-request',
        reqData: {
          'contact_status': 'accepted' // accepted or rejected
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          LoadingOverlay.of().hide();
          invitesPagingController.itemList!.removeAt(index);
          Toast.successToast(message: 'requestAccept'.tr);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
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
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  Future<bool> declineContact({required String id, required int index}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.declineInvitation}/${id}/reject-request',
        reqData: {
          'contact_status': 'rejected' // accepted or rejected
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          LoadingOverlay.of().hide();
          invitesPagingController.itemList!.removeAt(index);
          Toast.successToast(message: 'requestRejected'.tr);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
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
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }
}
