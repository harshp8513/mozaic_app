import 'dart:async';
import 'dart:convert';

import 'package:auth0_flutter/auth0_flutter.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/tokenmodel.dart';
import 'package:mozaic/app/models/usermodel.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/integrate_funding_controller/integrate_funding_controller.dart';
import 'package:mozaic/app/modules/waitlist/waitlist_view.dart';
import 'package:mozaic/app/notification/notification_service.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthenticationService extends GetxService {
  final storage = Get.find<StorageService>();
  final apiService = Get.find<ApiServices>();

  final NotificationService notificationService = NotificationService();
  final integrateFundingController = Get.put(IntegrateFundingController());

  Rx<bool> isLoggedIn = false.obs;
  Rx<bool> isSessionTimeout = false.obs;
  Rx<bool> isRemoveWaitlist = true.obs;
  Rx<UserModel> user = UserModel().obs;
  Rx<bool> isLoading = true.obs;
  Rx<bool> isOnboarded = false.obs;
  bool isFromSignup = false;
  bool isIdentified = false;
  RxBool isSaveLoading = false.obs;
  bool isFromNotification = false;
  bool _isLoggingOut = false;

  late Map<String, dynamic> checkWaitlistResultData;

  late PackageInfo packageInfo;

  String managementToken = '';

  Auth0 auth0 = Auth0(
    GlobalConstant.domainUrl,
    GlobalConstant.clientId,
  );

  RxBool justFinishedSteps = false.obs;

  @override
  void onInit() async {
    super.onInit();
    getPackageInfo();
  }

  @override
  void onReady() async {
    checkLoggedIn();
    super.onReady();
  }

  Future<bool> getShouldRefreshProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('shouldRefreshProfile') ?? false;
  }

  Future<void> setShouldRefreshProfile(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('shouldRefreshProfile', value);
  }

  void getPackageInfo() async {
    packageInfo = await PackageInfo.fromPlatform();
  }

  Future<void> checkLoggedIn() async {
    // generateManagementToken();
    var token = await storage.readString(StorageKey.auth0TokenData);
    isLoggedIn.value = (token != null && token.contains('accessToken'));
    if (isLoggedIn.isTrue) {
      isLoading.value = true;
      user.value.sub = await storage.readString(StorageKey.userSub) ?? '';
      user.value.nickName =
          await storage.readString(StorageKey.userNickName) ?? '';
      user.value.name = await storage.readString(StorageKey.userName) ?? '';
      user.value.picture =
          await storage.readString(StorageKey.userPicture) ?? '';
      user.value.updatedAt =
          await storage.readString(StorageKey.userUpdatedAt) ?? '';
      user.value.tenantId = await storage.readString(StorageKey.tenantId) ?? '';
      user.value.countryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      if (user.value.sub!.isEmpty ||
          user.value.nickName!.isEmpty ||
          user.value.name!.isEmpty ||
          user.value.picture!.isEmpty ||
          user.value.updatedAt!.isEmpty) {
        await getUserProfile();
      }
      if (user.value.tenantId == null ||
          user.value.tenantId!.isEmpty ||
          user.value.countryCode == null ||
          user.value.countryCode!.isEmpty) {
        await getTenant();
        await getBalance();
      } else {
        await getBalance();
      }

      await Future.wait([
        getTenant(),
        getTenant(),
      ]);
      var isCheckWaitlist = await storage.readBool(StorageKey.isCheckWaitlist);

      await hasPaymentsOrContracts(
          isCheckWaitlist == null || isCheckWaitlist == false ? false : true);

      // Log.d(
      //     ' isCheckWaitlist :: ${isCheckWaitlist == null || isCheckWaitlist == false ? false : true}');

      // if (checkStatus) {
      await getTaskList();
      await getBalance();
      // }
    }
  }

  Future<UserModel> getUserProfile() async {
    final userProfile =
        await apiService.getAuth0(endPoint: ApiEndpoints.getAuth0UserProfile);
    Map<String, dynamic> userDetails = json.decode(userProfile.toString());
    user.value = UserModel.fromJson(userDetails);

    //stored user value in preference
    storage.writeString(key: StorageKey.userSub, value: user.value.sub!);
    storage.writeString(
        key: StorageKey.userNickName, value: user.value.nickName!);
    storage.writeString(key: StorageKey.userName, value: user.value.name!);
    storage.writeString(
        key: StorageKey.userPicture, value: user.value.picture!);
    storage.writeString(
        key: StorageKey.userUpdatedAt, value: user.value.updatedAt!);
    user.value.sub = await storage.readString(StorageKey.userSub) ?? '';
    user.value.nickName =
        await storage.readString(StorageKey.userNickName) ?? '';
    user.value.name = await storage.readString(StorageKey.userName) ?? '';
    user.value.picture = await storage.readString(StorageKey.userPicture) ?? '';
    user.value.updatedAt =
        await storage.readString(StorageKey.userUpdatedAt) ?? '';
    Log.d('userSub ---- ${user.value.sub}');
    Log.d('userNickName ---- ${user.value.nickName}');
    Log.d('userName ---- ${user.value.name}');
    Log.d('userPicture ---- ${user.value.picture}');
    Log.d('userUpdatedAt ---- ${user.value.updatedAt}');
    return user.value;
  }

  Future<bool> getTenant() async {
    try {
      final tenantResult = await apiService.get(
        endPoint: ApiEndpoints.tenants,
        header: '',
      );
      Map<String, dynamic> tenantData = json.decode(tenantResult.toString());
      if (tenantData['id'] != null) {
        isOnboarded.value = true;
        isFromSignup = false;
        isIdentified = true;

        storage.writeString(key: StorageKey.tenantId, value: tenantData['id']);

        storage.writeString(
            key: StorageKey.accountId, value: tenantData['account_id']);

        storage.writeString(
            key: StorageKey.countryCode,
            value: tenantData['address'] == null ||
                    tenantData['address']['country_code'] == null
                ? 'US'
                : tenantData['address']['country_code']);
        user.value.email = tenantData['email_address'];
        user.value.tenantId = await storage.readString(StorageKey.tenantId);
        user.value.accountId = await storage.readString(StorageKey.accountId);
        user.value.countryCode =
            await storage.readString(StorageKey.countryCode);
        if (tenantData['entity_type'] == 'organization') {
          getBusinessTenant();
        } else {
          user.value.handleTenantResult(tenantData);
        }
        Log.d('tenantId ---- ${tenantData}');
        Log.d('accountId ---- ${user.value.accountId}');
        Log.d('countryCode ---- ${user.value.countryCode}');
        isLoading.value = false;
      } else {
        // Redirect to onboarding flow
        isIdentified = false;
        isOnboarded.value = false;
        isLoading.value = false;
      }
      return true;
    } on DioException catch (dioErr) {
      isLoggedIn.value = false;
      isLoading.value = false;
      Log.d('Error of tenant API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
      return false;
    } catch (e) {
      isLoggedIn.value = false;
      isLoading.value = false;
      Log.d('Error of tenant API ==== ${e}');
      // Toast.errorToast(message: 'somethingWentWrong'.tr);
      return false;
    }
  }

  Future<bool> getBusinessTenant() async {
    try {
      final tenantResult = await apiService.get(
          endPoint: ApiEndpoints.tenants,
          header: '',
          queryParameters: {'isLightVersion': false});
      Map<String, dynamic> tenantData = json.decode(tenantResult.toString());
      if (tenantData['id'] != null) {
        isOnboarded.value = true;
        isFromSignup = false;
        isIdentified = true;
        storage.writeString(key: StorageKey.tenantId, value: tenantData['id']);
        storage.writeString(
            key: StorageKey.accountId, value: tenantData['account_id']);

        storage.writeString(
            key: StorageKey.countryCode,
            value: tenantData['address'] == null ||
                    tenantData['address']['country_code'] == null
                ? 'US'
                : tenantData['address']['country_code']);
        user.value.tenantId = await storage.readString(StorageKey.tenantId);
        user.value.accountId = await storage.readString(StorageKey.accountId);
        user.value.countryCode =
            await storage.readString(StorageKey.countryCode);

        if (tenantData['entity_type'] == 'organization') {
          user.value.handleBusinessTenantResult(tenantData);
        } else {
          user.value.handleTenantResult(tenantData);
        }
        Log.d('tenantId ---- ${tenantData}');
        Log.d('countryCode ---- ${user.value.countryCode}');
        isLoading.value = false;
      } else {
        // Redirect to onboarding flow
        isIdentified = false;
        isOnboarded.value = false;
        isLoading.value = false;
      }
      return true;
    } on DioException catch (dioErr) {
      isLoggedIn.value = false;
      isLoading.value = false;
      Log.d('Error of tenant API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
      return false;
    } catch (e) {
      isLoggedIn.value = false;
      isLoading.value = false;
      Log.d('Error of tenant API ==== ${e}');
      Toast.errorToast(message: 'somethingWentWrong'.tr);
      return false;
    }
  }

  Future<bool> hasPaymentsOrContracts([bool isFromWaitlist = false]) async {
    isLoading.value = false;
    try {
      final hasPaymentsOrContractsResult = await apiService.get(
        endPoint: ApiEndpoints.hasPaymentsOrContracts,
        header: '',
      );
      var hasPaymentsOrContractsData =
          json.decode(hasPaymentsOrContractsResult.toString());

      if (hasPaymentsOrContractsData) {
        if (isFromWaitlist) {
          Get.offAllNamed(
            '/waitlist-completed-view',
          );
          return false;
        } else {
          return true;
        }
      } else {
        return await getPermission(false, isFromWaitlist);
      }
    } on DioException catch (dioErr) {
      Log.d('Error --- $dioErr');
      return await getPermission(false, isFromWaitlist);
    } catch (error) {
      return await getPermission(false, isFromWaitlist);
    }
  }

  Future<bool> getPermission(bool makePayment,
      [bool isFromWaitlist = false]) async {
    try {
      final permissionResult = await apiService.get(
        endPoint: ApiEndpoints.permission,
        header: '',
      );
      if (permissionResult!.data
          .toString()
          .contains('Jammber.RainCloud.Payments.Create.')) {
        return true;
      } else {
        await checkWaitlist();
        if (makePayment) {
          postWaitlist();
        } else {
          if (isFromWaitlist) {
            Get.offAll(WaitlistView());
          } else {
            Log.d(
                'checkWaitlistResultData :: ${checkWaitlistResultData['properties']['email']}');
            Log.d(
                'checkWaitlistResultData :: ${checkWaitlistResultData['properties']['user_type']}');
            if (checkWaitlistResultData['properties']['user_type'] != null) {
              Get.offAll(WaitlistView());
            } else {
              storage.writeString(
                  key: StorageKey.waitListEmail, value: user.value.email ?? '');
              Get.toNamed(Routes
                  .APPLY_WAITLIST_VIEW); // Get.toNamed(ApplyWaitlistView()); //toNamed //offAllNamed //off
            }
          }
        }
        return false;
      }
    } on DioException catch (dioErr) {
      Log.d('Error --- $dioErr');
      if (makePayment) {
        postWaitlist();
      } else {
        await checkWaitlist();
        if (isFromWaitlist) {
          Get.offAll(WaitlistView());
        } else {
          if (checkWaitlistResultData['properties']['user_type'] != null) {
            Get.offAll(WaitlistView());
          } else {
            storage.writeString(
                key: StorageKey.waitListEmail, value: user.value.email ?? '');
            Get.toNamed(Routes.APPLY_WAITLIST_VIEW);
          }
        }
      }
      return false;
    } catch (e) {
      if (makePayment) {
        postWaitlist();
      } else {
        await checkWaitlist();
        if (isFromWaitlist) {
          Get.offAll(WaitlistView());
        } else {
          if (checkWaitlistResultData['properties']['user_type'] != null) {
            Get.offAll(WaitlistView());
          } else {
            storage.writeString(
                key: StorageKey.waitListEmail, value: user.value.email ?? '');
            Get.toNamed(Routes.APPLY_WAITLIST_VIEW);
          }
        }
      }
      return false;
    }
  }

  Future<bool> checkWaitlist() async {
    try {
      final result = await apiService.get(
        endPoint: ApiEndpoints.waitlist,
        header: '',
      );
      Map<String, dynamic> resultData = json.decode(result.toString());
      checkWaitlistResultData = json.decode(result.toString());
      Log.d('Result --- $resultData');

      return true;
    } catch (e) {
      return postWaitlist();
    }
  }

  Future<bool> postWaitlist() async {
    try {
      var reqData = {
        'first_name': user.value.name.toString(),
        'last_name': user.value.lastName.toString(),
        'email_address': user.value.email.toString(),
        'lifecycle': 'applicationWaitlist'
      };
      final result = await apiService.post(
        endPoint: ApiEndpoints.waitlist,
        reqData: reqData,
      );
      Log.d('Result --- $result');
      return true;
    } on DioException catch (dioErr) {
      Log.d('Error --- $dioErr');
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> removeFromWaitlist() async {
    try {
      isRemoveWaitlist.value = false;
      await apiService.delete(endPoint: '${ApiEndpoints.waitlist}');
    } catch (error) {
      Log.e('Error while delete device token ---- $error');
    } finally {}
  }

  Future<void> getBalance() async {
    final balanceResult = await apiService.get(endPoint: ApiEndpoints.balance);
    if (balanceResult != null) {
      if (balanceResult.statusCode == 200) {
        Map<String, dynamic> balanceData = balanceResult.data;
        if (balanceData['available_balance'] != null) {
          isOnboarded.value = true;
          Balance balance = Balance.fromJson(balanceData);
          user.value.setBalance(balance);
          isLoading.value = false;
          Log.d('user.value.tenantId ==== ${user.value.tenantId}');
          Log.d('isIdentified ==== ${isIdentified}');
          if (user.value.tenantId != null && user.value.tenantId != '') {
            isIdentified = true;
          }
          user.refresh();
        } else {
          isOnboarded.value = false;
          isLoading.value = false;
        }
      }
    }
  }

  Future decryptToken(String token) async {
    final result =
        await apiService.get(endPoint: ApiEndpoints.contactInvite + token);
    if (result != null) {
      if (result.statusCode == 200) {
        return result.data;
      }
    }
  }

  Future<bool> youtubeConnect(String token) async {
    try {
      final response = await apiService.get(
        endPoint: '${ApiEndpoints.youtubeConnect}?code=${token}&IsSmartAuth=false',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('youtubeConnect :: ${data['data']}');
          String channel_id = data['data'][0]['channel_id'];
          storage.writeString(
              key: StorageKey.youtubeChannelId, value: channel_id);

          Get.toNamed(Routes.SELECT_ASSETS_VIEW, arguments: [true, '']);
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        integrateFundingController.isLoading.value = false;
        return true;
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        integrateFundingController.isLoading.value = false;
        return false;
      }
    } on DioException catch (dioErr) {
      integrateFundingController.isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      integrateFundingController.isLoading.value = false;
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  Future<void> saveData(
    bool value,
    Map<dynamic, dynamic> getPersonalData,
    String firstname,
    lastname,
    phone,
    city,
    postalCode,
    state,
    streetAddress,
    streetAddress2,
    date,
    legalBusinessNameController,
    legalBusinessIdentityController,
    businessNameController,
    website,
  ) async {
    isSaveLoading.value = true;
    try {
      Map<String, dynamic> data;
      final authService = Get.find<AuthenticationService>();
      value
          ? data = {
              'entity_type': 'organization',
              'business_details': {
                'business_address': {
                  'line1': streetAddress,
                  'line2': streetAddress2,
                  'city': city,
                  'postal_code': postalCode,
                  'state_region': state,
                  'country_code': 'US'
                },
                'business_persons': authService.user.value.businessPersonData,
                'business_name': businessNameController,
                'business_legal_name': legalBusinessNameController,
                'business_ein': legalBusinessIdentityController,
                'business_website': website,
                'is_business_owners_provided': true,
                'business_phone_number': phone
              },
              'type': '[Tenants] Update Tenant'
            }
          : data = {
              'individual_details': {
                'address': {
                  'city': city,
                  'line1': streetAddress,
                  'line2': streetAddress2,
                  'state_region': state,
                  'country_code': user.value.countryCode,
                  'postal_code': postalCode,
                },
                'dob': date.toString().replaceAll('-', '/'),
                'first_name': firstname,
                'entity_type': user.value.entityType.toString(),
                'last_name': lastname,
                'phone': phone
              },
              'type': '[Tenants] Update Tenant'
            };

      // data = {"entity_type: organization, business_details: {business_name: djndjdnjdn, business_legal_name: aaa, business_ein: 515151515, business_website: ww.hdbdhbdh.com, business_phone_number: (161) 166 1616, business_address: {common_name: djndjdnjdn, city: ndjdndjnd, line1: jfnjfnjfn, line2: jdnjdndjdnjddnjd, state_region: California, country_code: US, postal_code: 10005}, is_business_owners_provided: true, business_persons: [{first_name: hdbdhbhdb, last_name: shbshsbhsb, job_title: sbshsbh, dob: 1994-10-02T18:30:00.000Z, address: {city: New York, line1: Bd bd db, line2: babahabah, state_region: Colorado, country_code: US, postal_code: 10005}, phone: (232) 515 1514, email: ahbahab@jammber.com, relationship_options: {is_owner: true, is_representative: true, is_executive: false, is_director: false}}]};
      final balanceResult = await apiService.put(
          endPoint: ApiEndpoints.tenants + '?isLightVersion=false',
          reqData: data);
      if (balanceResult != null) {
        if (balanceResult.statusCode == 200) {
          setShouldRefreshProfile(true);
          user.value.firstName = firstname;
          user.value.lastName = lastname;
          user.value.phone = phone;
          user.value.address.stateRegion = state;
          user.value.address.city = city;
          user.value.address.postalCode = postalCode;
          user.value.dob = date.split('T').first;
          user.value.address.line1 = streetAddress;
          user.value.address.line2 = streetAddress2;
          user.refresh();
          // Get.back();
          isSaveLoading.value = false;
          Toast.successToast(message: 'accountUpdatedSuccessfully'.tr);
        } else {
          isOnboarded.value = false;
          isSaveLoading.value = false;
        }
      } else {}

      Get.back();
    } on DioException catch (dioErr) {
      isLoggedIn.value = false;
      isSaveLoading.value = false;
      Log.d('Error of tenant API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
    } catch (e) {
      isLoggedIn.value = false;
      isSaveLoading.value = false;
      Log.d('Error of tenant API ==== ${e}');
      if (e != null) {
        Toast.errorToast(message: e.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } finally {
      isSaveLoading.value = false;
    }
  }

  Future<void> deleteDeviceToken() async {
    try {
      var registeredId = await storage.readString(StorageKey.registeredId);
      final response = await apiService.delete(
          endPoint: '${ApiEndpoints.deleteDeviceToken}/$registeredId');
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          storage.writeBool(
              key: StorageKey.isDeviceTokenRegistered, value: false);
          Log.d('DEVICE TOKEN DELETE SUCCESSFULLY!');
          // Toast.successToast(
          //   message: data,
          // );
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      // if (dioErr.response != null) {
      //   final data = dioErr.response!.data;
      //   Toast.errorToast(
      //     message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
      //   );
      // } else {
      //   Toast.errorToast(
      //     message: 'somethingWentWrong'.tr,
      //   );
      // }
    } catch (error) {
      Log.e('Error while delete device token ---- $error');
      // if (error != null && error.toString() != '') {
      //   Toast.errorToast(message: error.toString());
      // } else {
      //   Toast.errorToast(message: 'somethingWentWrong'.tr);
      // }
    }
  }

  Future<void> logout(
      {bool isTokenExpired = false, bool fromWaitList = false}) async {
    // Prevent multiple calls if logout is already in progress
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    try {
      if (!isTokenExpired) await deleteDeviceToken();
      // await auth0.webAuthentication(scheme: 'mozaicapp').logout();
      await auth0.credentialsManager.clearCredentials();
      await storage.removeFromStorageKeys(listKey: [StorageKey.auth0TokenData]);
      await storage.clearStorage();
      isLoggedIn.value = false;
      // Get.offAllNamed('/passwordless-auth', parameters: {'isFromLogout': 'true'});
      if (fromWaitList) {
        Get.offNamed(
          Routes.PASSWORD_LESS_AUTH_LOGIN,
          parameters: {'fromWaitlist': 'true'},
        );
        // Get.offNamed(Routes.PASSWORD_LESS_AUTH,
        //     parameters: {'fromWaitlist': 'true'});
      } else {
        Get.offAll(() => Auth0SignUpView());
      }
      user.value = UserModel();
      // Future.delayed(const Duration(seconds: 1), () {
      //   Get.delete<BottomNavBarController>();
      // });
    } catch (e) {
      e.toString();
    } finally {
      // Reset the flag once the logout process completes
      _isLoggingOut = false;
    }
  }

  Future<String> renewToken() async {
    try {
      var token = await storage.readString(StorageKey.auth0TokenData);
      Map<String, dynamic> tokenDetails = json.decode(token!);
      TokenModel tokenObj = TokenModel.fromJson(tokenDetails);

      final reqData = {
        'grant_type': GlobalConstant.refreshTokenGrant,
        'client_id': GlobalConstant.clientId,
        'client_secret': GlobalConstant.clientSecret, // for web applications
        'refresh_token': tokenObj.refreshToken!,
        'scope': GlobalConstant.scope
      };

      final reqDataUpdated = {
        'refresh_token': tokenObj.refreshToken!,
      };

      Log.d('renewToken payload ==== $reqData');
      Log.d('renewToken payload ==== Updated :: $reqDataUpdated');

      final result = await apiService.authPost(
          endPoint: ApiEndpoints.mozaicAuthRefreshToken,
          reqData: reqDataUpdated);
      // await apiService.postAuth0(endPoint: ApiEndpoints.auth0VerifyOtp, reqData: reqData);

      if (result != null && result.data != null) {
        Map<String, dynamic> data = <String, dynamic>{};
        data['scope'] = result.data['scope'] ?? '';
        data['expiresInTimestamp'] = result.data['expiresInTimestamp'] ?? '0';
        data['expiresIn'] = result.data['expires_in'].toString();
        data['idToken'] = result.data['id_token'] ?? '';
        data['accessToken'] = result.data['access_token'] ?? '';
        data['tokenType'] = result.data['token_type'] ?? '';
        data['refreshToken'] =
            result.data['refresh_token'] ?? tokenObj.refreshToken!;

        TokenModel token = TokenModel.fromJson(data);
        storage.writeString(
            key: StorageKey.auth0TokenData, value: jsonEncode(data));
        storage.writeString(
            key: StorageKey.bearerToken, value: token.accessToken);
        return token.accessToken;
      } else {
        return 'Token Expired!';
      }
    } on DioException {
      return 'Token Expired!';
    } catch (err) {
      return 'Token Expired!';
    }
  }

  void generateManagementToken() {
    Object reqData = {
      'grant_type': GlobalConstant.m2mGrantType,
      'client_id': GlobalConstant.m2mClientId,
      'client_secret': GlobalConstant.m2mClientSecret,
      'audience': GlobalConstant.m2mAudience + ApiEndpoints.m2mApiVersion,
    };

    apiService.generateMgmtToken(
        endPoint: ApiEndpoints.auth0VerifyOtp,
        reqData: reqData,
        headers: {
          'content-type': 'application/x-www-form-urlencoded'
        }).then((tokenRes) {
      Log.d('generateManagementToken() ===== $tokenRes');
      if (tokenRes != null && tokenRes.data != null) {
        managementToken = tokenRes.data['access_token'];
        Log.d('management token is::: $managementToken');
      }
    }).catchError((error) {
      Log.d('generateManagementToken() error ===== $error');
    });
  }

  Future<bool> getTaskList() async {
    try {
      final taskResult =
          await apiService.get(endPoint: ApiEndpoints.taskList, header: '');
      Log.d('taskResult ==== $taskResult');
      Map<String, dynamic> taskData = json.decode(taskResult.toString());
      if (taskData['key'] != null) {
        user.value.handleTaskListResult(taskData);
        user.value.createdAt = taskData['created_at'];
        user.refresh();
        storage.writeString(
            key: StorageKey.createdDate, value: user.value.createdAt ?? '');
      } else {
        Log.d('No task list available === $taskResult');
      }
      return true;
    } on DioException catch (dioErr) {
      Log.d('Error of task list API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
      return false;
    } catch (e) {
      Log.d('Error of task list API ==== ${e}');
      Toast.errorToast(message: 'somethingWentWrong'.tr);
      return false;
    }
  }

  // Possible newStatus are
  // notStarted
  // inProgress
  // completed
  // force_completed - for the app level usage, not related to API

  Future<void> updateTaskStatus(int index,
      {String newStatus = 'completed'}) async {
    final activityKey = user.value.payoutSteps.key ?? '';
    final taskId = user.value.payoutSteps.tasks[index].id ?? '';
    final status = newStatus == 'force_completed' || newStatus == 'inProgress'
        ? false
        : user.value.payoutSteps.tasks[index].status ?? false;
    if (activityKey.isEmpty || taskId.isEmpty || status == true) {
      return;
    }
    try {
      final taskResult = await apiService.put(
          endPoint: ApiEndpoints.updateTask
              .replaceFirst('!@activity-key', activityKey)
              .replaceFirst('!@task-id', taskId),
          reqData: {
            'key': activityKey,
            'type': 'firstPayout',
            'status': newStatus == 'force_completed' ? 'completed' : newStatus,
            'task_id': taskId
          });
      Log.d('taskResult ==== $taskResult');
      Map<String, dynamic> taskData = json.decode(taskResult.toString());
      if (taskData['key'] != null) {
        if (newStatus != 'force_completed' ||
            (user.value.entityType == 'individual')) {
          await getTenant();
        }
        user.value.handleTaskListResult(taskData);
        final count = user.value.payoutSteps.tasks
            .where((item) => item.status == true)
            .length;
        justFinishedSteps.value = count == user.value.payoutSteps.tasks.length;
        user.refresh();
        Log.d('user.value === ${user.value.payoutSteps.tasks.toString()}');
      } else {
        Log.d('No task list available === $taskResult');
      }
    } on DioException catch (dioErr) {
      Log.d('Error of update task API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
    } catch (e) {
      Log.d('Error of update task API ==== ${e}');
      if (e != null) {
        Toast.errorToast(message: e.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  Future<bool> verifyFullSSN(String ssn) async {
    try {
      final verifyResult =
          await apiService.put(endPoint: ApiEndpoints.verification, reqData: {
        'individual_details': {'full_ssn': ssn}
      });
      Log.d('verifyResult ==== $verifyResult');
      if (verifyResult != null) {
        if (verifyResult.statusCode == 200) {
          await getTenant();
        }
      }
      return true;
    } on DioException catch (dioErr) {
      Log.d('Error of saveFullSSN API ==== ${dioErr}');
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
      return false;
    } catch (e) {
      Log.d('Error of saveFullSSN API ==== ${e}');
      if (e != null) {
        Toast.errorToast(message: e.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      return false;
    }
  }

  Future<void> deleteAccount() async {
    isLoading.value = true;
    try {
      final response =
          await apiService.delete(endPoint: '${ApiEndpoints.deleteAccount}');
      if (response != null) {
        if (response.statusCode == 200) {
          Toast.infoToast(message: response.data['message']);
          logout();
        }
      }
    } catch (error) {
      Toast.errorToast(message: 'blockAccount'.tr);
      Log.e('Error while delete device token ---- $error');
    } finally {
      isLoading.value = false;
    }
  }
}
