import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

import '../../../data/global_constant.dart';
import '../../../models/contactmodel.dart';
import '../../../models/requestcontactmodel.dart';
import '../../../services/api_services/api_services.dart';
import '../../../services/authentication_service/authentication_service.dart';

class NetworkController extends GetxController {
  RxMap<String, List<Users>> groupedContacts = RxMap.from({});
  RxList<Users> filteredContacts = RxList.empty();
  RxMap<String, List<Users>> filteredGroupedContacts = RxMap.from({});

  final Rx<Contacts> _userContacts = Contacts().obs;
  Rx<Contacts> get userContacts => _userContacts;

  RxList<Users> contactList = RxList.empty();
  RxList<Users> contactSearchList = RxList.empty();

  // Rx<CreateUserContact> get CreateUserContacts => _CreateUserContacts ;

  final Rx<RequestContact> _userRequestContacts = RequestContact().obs;

  Rx<RequestContact> get userRequestContacts => _userRequestContacts;

  RxList<UserRequestData> requestContactList = RxList.empty();

  RxBool isContactLoading = true.obs;

  final _apiServices = Get.find<ApiServices>();

  final authService = Get.find<AuthenticationService>();

  RxBool isLoadingMore = false.obs;
  var isLoading = false.obs;
  bool haveMoreData = true;
  int pageIndex = 1;
  int searchPageIndex = 1;
  int requestPageIndex = 1;
  String searchString = '';

  @override
  Future<void> onInit() async {
    await getContact();
    FireBaseAnalytics.logEvent(page: 'ContactInviteView');
    sortedContactList();
    filteredContacts.value = List.from(contactList);
    filteredGroupedContacts.value = Map.from(groupedContacts);
    await getRequestContact();
    super.onInit();
  }

  void sortedContactList() {
    try {
      for (var contact in contactList) {
        if (contact.firstName!.isEmpty || contact.firstName == null) {
          contact.firstName = contact.emailAddresses![0].address!;
        }
      }
      contactList.sort((a, b) {
        return a.firstName!.toUpperCase().compareTo(b.firstName!.toUpperCase());
      });

      for (var contact in contactList) {
        String firstLetter = contact.firstName!.substring(0, 1).toUpperCase();
        if (!groupedContacts.containsKey(firstLetter)) {
          groupedContacts[firstLetter] = [];
        }
        groupedContacts[firstLetter]!.add(contact);
      }
    } catch (e, s) {
      Log.d(s);
    }
  }

  Future<void> searchList(String value) async {
    searchString = value;
    filteredContacts.clear();
    if (value.isEmpty) {
      pageIndex = 1;
      haveMoreData = true;
      await getContact();
      groupedContacts.clear();
      sortedContactList(); //After commenting this I got proper contact list
      filteredContacts.value = List.from(contactList);
      filteredGroupedContacts.value = Map.from(groupedContacts);
    } else {
      await getSearchContact(value);
      filteredContacts.value = List.from(contactSearchList);
      filteredGroupedContacts.value = {};
      for (var contact in filteredContacts) {
        if (contact.firstName!.isEmpty || contact.firstName == null) {
          contact.firstName = contact.emailAddresses![0].address!;
        }
      }
      filteredContacts.sort((a, b) =>
          a.firstName!.toUpperCase().compareTo(b.firstName!.toUpperCase()));
      for (var filterElement in filteredContacts) {
        String firstLetter = filterElement.firstName!
            .substring(0, 1)
            .toUpperCase(); //filterElement.firstName!.isNotEmpty ?filterElement.firstName!.substring(0, 1).toUpperCase():"";
        if (!filteredGroupedContacts.containsKey(firstLetter)) {
          filteredGroupedContacts[firstLetter] = [];
        }
        filteredGroupedContacts[firstLetter]!.add(filterElement);
      }
    }
  }

  Future<void> getContact() async {
    try {
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.getContacts,
          queryParameters: {
            'Limit': GlobalConstant.pageLimit,
            'Page': pageIndex,
          },
          header: authService.user.value.tenantId!);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Contacts c = Contacts.fromJson(data);
          Log.d('data Loading == ${response.data}');
          if (isLoadingMore.isTrue) {
            userContacts.value.data!.addAll(c.data!);
            Log.d(
                'isLoadingMore.isTrue === ${userContacts.value.data!.length}');
            contactList.value = userContacts.value.data!;
            contactList.refresh();
          } else {
            userContacts.value = c;
            contactList.value = userContacts.value.data!;
          }
          if (userContacts.value.data!.length < GlobalConstant.pageLimit) {
            haveMoreData = false;
          }
          isContactLoading.value = false;
          isLoadingMore.value = false;
          isLoading.value = false;
        } else {
          isContactLoading.value = false;
          isLoadingMore.value = false;
          isLoading.value = false;
        }
      } else {
        isContactLoading.value = false;
        isLoadingMore.value = false;
        isLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isContactLoading.value = false;
      isLoadingMore.value = false;
      isLoading.value = false;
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
      isContactLoading.value = false;
      isLoadingMore.value = false;
      isLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  Future<void> getRequestContact() async {
    if (requestPageIndex == 1) {
      isContactLoading.value = true;
    }
    try {
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.getRequestContacts,
          queryParameters: {
            'Limit': GlobalConstant.pageLimit,
            'Page': requestPageIndex,
          },
          header: authService.user.value.tenantId!);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          RequestContact c = RequestContact.fromJson(data);
          Log.d('data Loading == ${response.data}');
          if (isLoadingMore.isTrue) {
            userRequestContacts.value.data!.addAll(c.data!);
            Log.d(
                'isLoadingMore.isTrue === ${userRequestContacts.value.data!.length}');
            requestContactList.value = userRequestContacts.value.data!;
            requestContactList.refresh();
          } else {
            userRequestContacts.value = c;
            requestContactList.value = userRequestContacts.value.data!;
          }
          if (userRequestContacts.value.data!.length <
              GlobalConstant.pageLimit) {
            haveMoreData = false;
          }
          isContactLoading.value = false;
          isLoadingMore.value = false;
        } else {
          isContactLoading.value = false;
          isLoadingMore.value = false;
        }
      } else {
        isContactLoading.value = false;
        isLoadingMore.value = false;
      }
    } on DioException catch (dioErr) {
      isContactLoading.value = false;
      isLoadingMore.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isContactLoading.value = false;
      isLoadingMore.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
    }
  }

  Future<void> getSearchContact(String searchWord) async {
    try {
      if (searchPageIndex == 1) {
        isContactLoading.value = true;
      }
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.getSearchContacts,
          queryParameters: {
            'Term': searchWord,
            'Limit': GlobalConstant.pageLimit,
            'Page': searchPageIndex,
          },
          header: authService.user.value.tenantId!);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Contacts c = Contacts.fromJson(data);
          if (isLoadingMore.isTrue) {
            userContacts.value.data!.addAll(c.data!);
            Log.d(
                'isLoadingMore.isTrue === ${userContacts.value.data!.length}');
            contactSearchList.value = userContacts.value.data!;
            contactSearchList.refresh();
          } else {
            userContacts.value = c;
            contactSearchList.value = userContacts.value.data!;
          }
          if (userContacts.value.data!.length < GlobalConstant.pageLimit) {
            haveMoreData = false;
          }
          isContactLoading.value = false;
          isLoadingMore.value = false;
        } else {
          isContactLoading.value = false;
          isLoadingMore.value = false;
        }
      } else {
        isContactLoading.value = false;
        isLoadingMore.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.type == DioExceptionType.cancel) {
        return;
      }
      isContactLoading.value = false;
      isLoadingMore.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isContactLoading.value = false;
      isLoadingMore.value = false;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }
}