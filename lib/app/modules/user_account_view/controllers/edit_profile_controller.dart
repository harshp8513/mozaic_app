import 'dart:convert';
import 'dart:io';

import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/json/load_country_json.dart';
import 'package:mozaic/app/data/json/select_state_model.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/dashboard/widget/extensions.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';

import '../../../data/json/country_json.dart';
import '../../../services/authentication_service/authentication_service.dart';

class EditProfileController extends GetxController {
  final formKey = GlobalKey<FormState>().obs;
  final addOwnerKey = GlobalKey<FormState>();

  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> emailAddressController =
      TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> countryController = TextEditingController().obs;
  Rx<TextEditingController> streetController = TextEditingController().obs;
  Rx<TextEditingController> streetControlle2 = TextEditingController().obs;
  Rx<TextEditingController> dobController = TextEditingController().obs;
  Rx<TextEditingController> stateController = TextEditingController().obs;
  Rx<TextEditingController> cityController = TextEditingController().obs;
  Rx<TextEditingController> postalCodeController = TextEditingController().obs;
  Rx<TextEditingController> legalBusinessNameController =
      TextEditingController().obs;
  Rx<TextEditingController> legalBusinessIdentityController =
      TextEditingController().obs;
  Rx<TextEditingController> businessNameController =
      TextEditingController().obs;
  Rx<TextEditingController> websiteController = TextEditingController().obs;

  Rx<TextEditingController> legalFirstNameController =
      TextEditingController().obs;
  Rx<TextEditingController> legalLastNameController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeEmailAddressController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeJobTitleController =
      TextEditingController().obs;
  Rx<TextEditingController> representativePhoneNumberController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeCountryController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeStreetController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeStreetControlle2 =
      TextEditingController().obs;
  Rx<TextEditingController> representativeStateController =
      TextEditingController().obs;
  Rx<TextEditingController> representativeCityController =
      TextEditingController().obs;
  Rx<TextEditingController> representativePostalCodeController =
      TextEditingController().obs;

  Rx<TextEditingController> ownerFirstNameController =
      TextEditingController().obs;
  Rx<TextEditingController> ownerLastNameController =
      TextEditingController().obs;
  Rx<TextEditingController> ownerEmailController = TextEditingController().obs;
  Rx<TextEditingController> ownerShareController = TextEditingController().obs;

  Rx<Country> country = Country.from(json: {
    'e164_cc': '1',
    'iso2_cc': 'US',
    'e164_sc': 0,
    'geographic': true,
    'level': 1,
    'name': 'United States',
    'example': '2012345678',
    'display_name': 'United States (US) [+1]',
    'full_example_with_plus_sign': '+12012345678',
    'display_name_no_e164_cc': 'United States (US)',
    'e164_key': '1-US-0',
    'capital': 'Washington, D.C.',
    'language': 'English',
    'currency': {'name': 'US Dollar', 'code': 'USD', 'symbol': '\$'},
    'popular_sports': ['American Football', 'Basketball', 'Baseball'],
    'calling_code': '+1',
    'time_zone': 'Multiple Time Zones',
    'region': 'Americas',
    'subregion': 'Northern America',
    'demonym': 'American',
    'internet_tld': '.us',
    'flag_emoji': '🇺🇸'
  }).obs;

  final authService = Get.find<AuthenticationService>();
  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode phoneNumberNode = FocusNode();
  FocusNode emailAddressNode = FocusNode();
  FocusNode addressNode = FocusNode();
  FocusNode stateNode = FocusNode();
  FocusNode cityNode = FocusNode();
  FocusNode postalNode = FocusNode();
  FocusNode addressLine1 = FocusNode();
  FocusNode addressLine2 = FocusNode();

  FocusNode ownerFirstNameNode = FocusNode();
  FocusNode ownerLastNameNode = FocusNode();
  FocusNode ownerEmailNode = FocusNode();
  FocusNode ownerShareNode = FocusNode();

  FocusNode legalBusinessNameNode = FocusNode();
  FocusNode employerIdentificationNode = FocusNode();
  FocusNode businessNameNode = FocusNode();
  FocusNode businessPhoneNumberNode = FocusNode();
  FocusNode businessWebsiteNode = FocusNode();
  FocusNode businessAddress1Node = FocusNode();
  FocusNode businessAddress2Node = FocusNode();
  FocusNode businessCityNode = FocusNode();
  FocusNode businessPostalCodeNode = FocusNode();

  final stateSearchController = TextEditingController().obs;
  RxList<States> searchStateData = <States>[].obs;
  RxList<States> stateAsCityData = <States>[].obs;
  RxBool isStateSearch = false.obs;
  RxList<CountriesModel> countriesModel = <CountriesModel>[].obs;

  File? img;

  RxList businessOwnersList = RxList.empty();
  RxList selectedOwnersList = RxList.empty();

  RxList checkOwnersList = RxList.empty();

  RxBool isOwnerDataValid = true.obs;
  RxBool isTermsAccepted = false.obs;
  RxBool isVerifiedUser = false.obs;
  RxBool isWebViewOpened = false.obs;
  int selectedEditIndex = -1;

  @override
  void onInit() {
    super.onInit();
    isVerifiedUser.value =   authService.user.value.payoutSteps.tasks.isEmpty ? false : authService.user.value.payoutSteps.tasks[0].status!;
    update();
    getCountry();
    getBusinessTenant();
  }

  Future<void> putImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      img = File(image.path);
      update();
    } else {
      Log.d('No image selected.');
    }
  }

  bool isRepresentativeAdded() {
    bool isRepresentativeAdded = false;
    selectedOwnersList.forEach((owner) {
      if (owner['relationship_options']['is_representative'] == true) {
        isRepresentativeAdded = true;
      }
    });
    Log.d('isRepresentativeAdded === $isRepresentativeAdded');
    return isRepresentativeAdded;
  }

  void clearAddOwnerFields() {
    ownerFirstNameController.value.clear();
    ownerLastNameController.value.clear();
    ownerEmailController.value.clear();
    ownerShareController.value.clear();
  }

  bool isRepresentativeExists({String email = ''}) {
    bool isRepresentativeExists = false;
    businessOwnersList.forEach((owner) {
      if (email.trim().isEmpty) {
        if (owner['relationship_options']['is_representative'] == true) {
          isRepresentativeExists = true;
        }
      } else {
        if (owner['email'] == email && selectedEditIndex == -1) {
          isRepresentativeExists = true;
        }
      }
    });
    Log.d('isRepresentativeExists === $isRepresentativeExists');
    return isRepresentativeExists;
  }

  double isPercentageValue({String percentage = ''}) {
    double isRepresentativePercentage = double.parse(percentage);
    businessOwnersList.forEach((owner) {
      if (owner['relationship_options']['percent_ownership'] != null) {
        isRepresentativePercentage += double.parse(
            owner['relationship_options']['percent_ownership'].toString());
      }
    });
    return isRepresentativePercentage;
  }

  Future<void> uploadImage() async {
    try {
      final formData = dio.FormData.fromMap({
        'File':
            await dio.MultipartFile.fromFile(img!.path, filename: 'avatar.jpg'),
        'avatar-type': 'profile',
      });

      final response = await apiService.put(
        endPoint: ApiEndpoints.uploadAvatars +
            authService.user.value.accountId.toString(),
        reqData: formData,
      );
      if (response != null) {
        if (response.statusCode == 200) {}
      }
    } catch (error) {
      Log.e('Error while Uploading Image ---- $error');
    }
  }

  void updateOwnerAsRepresentative() {
    int index = businessOwnersList.indexWhere(
        (owner) => owner['relationship_options']['is_representative'] == true);
    businessOwnersList[index]['relationship_options']['is_representative'] =
        false;

    index = -1;

    index = selectedOwnersList.indexWhere(
        (owner) => owner['relationship_options']['is_representative'] == true);
    if (index >= 0) {
      selectedOwnersList[index]['relationship_options']['is_representative'] =
          false;
    }
  }

  void addOwner({bool isForRepresentative = false, int index = 0}) {
    if (selectedEditIndex > -1) {
      Map<String, dynamic> owner = {
        'first_name': ownerFirstNameController.value.text.trim(),
        'last_name': ownerLastNameController.value.text.trim(),
        'email': ownerEmailController.value.text.trim(),
        'relationship_options': {
          'is_owner': true,
          'is_representative': isTermsAccepted.isTrue,
          'is_executive': false,
          'is_director': false,
          'percent_ownership': ownerShareController.value.text.trim(),
        }
      };
      selectedOwnersList[selectedEditIndex] = owner;
      businessOwnersList[selectedEditIndex] = owner;
      selectedEditIndex = -1;
    } else {
      if (isForRepresentative) {
        Map<String, dynamic> owner = businessOwnersList[index];
        owner['relationship_options']['is_owner'] = true;
        int idx =
            selectedOwnersList.indexWhere((e) => e['email'] == owner['email']);
        if (idx == -1) {
          selectedOwnersList.add(owner);
        }
      } else {
        Map<String, dynamic> owner = {
          'first_name': ownerFirstNameController.value.text.trim(),
          'last_name': ownerLastNameController.value.text.trim(),
          'email': ownerEmailController.value.text.trim(),
          'relationship_options': {
            'is_owner': true,
            'is_representative': isTermsAccepted.isTrue,
            'is_executive': false,
            'is_director': false,
            'percent_ownership': ownerShareController.value.text.trim(),
          }
        };
        selectedOwnersList.add(owner);
        businessOwnersList.add(owner);
      }
    }
  }

  getCountry() async {
    await loadCountriesFromAssets().then((value) {
      countriesModel.value = value;
    });
    countriesModel.forEach((element) {
      if (authService.user.value.countryCode == element.iso2) {
        if (element.states != null && element.states!.isNotEmpty) {
          stateAsCityData.addAll(element.states!);
        }
      }
    });
  }

  final apiService = Get.find<ApiServices>();

  RxBool isTenantLoading = false.obs;

  Future<void> getBusinessTenant() async {
    isTenantLoading.value = true;
    try {
      final tenantResult = await apiService.get(
          endPoint: ApiEndpoints.tenants,
          header: '',
          queryParameters: {'isLightVersion': false});
      Map<String, dynamic> tenantData = json.decode(tenantResult.toString());
      if (tenantData['id'] != null) {
        if (authService.user.value.entityType == 'organization') {
          authService.user.value.handleBusinessTenantResult(tenantData);
          legalBusinessNameController.value.text =
              authService.user.value.business_legal_name ?? '';
          legalBusinessIdentityController.value.text =
              authService.user.value.business_ein ?? '';
          businessNameController.value.text =
              authService.user.value.business_name ?? '';
          websiteController.value.text =
              authService.user.value.business_website ?? '';
          phoneNumberController.value.text =
              (authService.user.value.business_phone ?? '')
                  .replaceFirst('+1-', '');
          countryController.value.text =
              authService.user.value.address.countryCode ?? 'US';
          countryCodes.forEach((element) {
            if (element['iso2_cc'].toString().toLowerCase().contains(
                countryController.value.text.toString().toLowerCase())) {
              countryController.value.text = element['name'].toString();
            }
          });
          streetController.value.text =
              authService.user.value.address.line1 ?? '';
          streetControlle2.value.text =
              authService.user.value.address.line2 ?? '';
          stateController.value.text =
              authService.user.value.address.stateRegion ?? '';
          stateAsCityData.forEach((element) {
            if (element.stateCode.toString().toLowerCase().contains(
                stateController.value.text.toString().toLowerCase())) {
              stateController.value.text = element.name.toString();
            }
          });

          cityController.value.text = authService.user.value.address.city ?? '';
          postalCodeController.value.text =
              authService.user.value.address.postalCode ?? '';
          legalFirstNameController.value.text =
              authService.user.value.representativeFirstname ?? '';
          legalLastNameController.value.text =
              authService.user.value.representativeLastName ?? '';
          representativeEmailAddressController.value.text =
              authService.user.value.representativeEmail ?? '';
          representativeJobTitleController.value.text =
              authService.user.value.jobTitle ?? '';
          representativePhoneNumberController.value.text = authService
              .user.value.representativePhone
              .toString()
              .replaceFirst('+1-', '');
          representativeCountryController.value.text =
              authService.user.value.representativeAddress.countryCode ?? '';

          countryCodes.forEach((element) {
            if (element['iso2_cc'].toString().toLowerCase().contains(
                representativeCountryController.value.text
                    .toString()
                    .toLowerCase())) {
              representativeCountryController.value.text =
                  element['name'].toString();
            }
          });

          representativeStateController.value.text =
              authService.user.value.representativeAddress.stateRegion ?? '';

          stateAsCityData.forEach((element) {
            if (element.stateCode.toString().toLowerCase().contains(
                representativeStateController.value.text
                    .toString()
                    .toLowerCase())) {
              representativeStateController.value.text =
                  element.name.toString();
            }
          });

          representativeCityController.value.text =
              authService.user.value.representativeAddress.city ?? '';
          representativePostalCodeController.value.text =
              authService.user.value.representativeAddress.postalCode ?? '';
          representativeStreetController.value.text =
              authService.user.value.representativeAddress.line1 ?? '';
          representativeStreetControlle2.value.text =
              authService.user.value.representativeAddress.line2 ?? '';
          phoneNumberController.value.text =
              (authService.user.value.phone ?? '').replaceFirst('+1-', '');
          dobController.value.text =
              authService.user.value.representativeDob ?? '';
          if (dobController.value.text.trim().isNotEmpty) {
            DateTime d = DateFormat('yyyy-MM-ddT00:00:00')
                .parse(dobController.value.text.trim());
            dobController.value.text = d.format('MM/dd/yyyy');
          }
          authService.user.value.businessPersonData.forEach((e) {
            Map<String, dynamic> owner = {
              'id': e['id'],
              'first_name': e['first_name'],
              'last_name': e['last_name'],
              'email': e['email'],
              'relationship_options': {
                'is_owner': e['relationship_options']['is_owner'],
                'is_representative': e['relationship_options']
                    ['is_representative'],
                'is_executive': false,
                'is_director': false,
                'percent_ownership': e['relationship_options']
                    ['percent_ownership'],
              }
            };
            selectedOwnersList.add(owner);
            businessOwnersList.add(owner);
            checkOwnersList.add(owner);

            selectedOwnersList.sort((a, b) {
              if (a['relationship_options']['is_representative'] &&
                  !b['relationship_options']['is_representative']) return -1;
              if (!a['relationship_options']['is_representative'] &&
                  b['relationship_options']['is_representative']) return 1;

              return 0;
            });
          });

          isTenantLoading.value = false;
        } else {
          authService.user.value.handleIndividualTenantResult(tenantData);
          firstNameController.value.text =
              authService.user.value.firstName ?? '';
          lastNameController.value.text = authService.user.value.lastName ?? '';
          emailAddressController.value.text = authService.user.value.name ?? '';
          phoneNumberController.value.text =
              (authService.user.value.phone ?? '').replaceFirst('+1-', '');
          countryController.value.text =
              authService.user.value.countryCode ?? 'US';

          countryCodes.forEach((element) {
            if (element['iso2_cc'].toString().toLowerCase().contains(
                countryController.value.text.toString().toLowerCase())) {
              countryController.value.text = element['name'].toString();
            }
          });

          streetController.value.text =
              authService.user.value.address.line1 ?? '';
          streetControlle2.value.text =
              authService.user.value.address.line2 ?? '';
          cityController.value.text = authService.user.value.address.city ?? '';
          stateController.value.text =
              authService.user.value.address.stateRegion ?? '';

          stateAsCityData.forEach((element) {
            if (element.stateCode.toString().toLowerCase().contains(
                stateController.value.text.toString().toLowerCase())) {
              stateController.value.text = element.name.toString();
            }
          });

          postalCodeController.value.text =
              authService.user.value.address.postalCode ?? '';
          isTenantLoading.value = false;
        }
        Log.d('Business Account detail ===== ${jsonEncode(authService.user)}');
      } else {
        isTenantLoading.value = false;
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } on dio.DioException catch (dioErr) {
      Log.d('Error of tenant API ==== ${dioErr}');
      isTenantLoading.value = false;
      Toast.errorToast(message: dioErr.message ?? 'somethingWentWrong'.tr);
    } catch (e) {
      Log.d('Error of tenant API ==== ${e}');
      isTenantLoading.value = false;
      Toast.errorToast(message: 'somethingWentWrong'.tr);
    }
  }

  Future<void> putTenantForBusiness() async {
    try {
      LoadingOverlay.of().show();
      if (img != null) {
        uploadImage();
      }
      Map<String, dynamic> data;
      data = {
        'entity_type': 'organization',
        'business_details': {
          'business_address': {
            'line1': streetController.value.text.trim(),
            'line2': streetControlle2.value.text.trim(),
            'city': cityController.value.text.trim(),
            'postal_code': postalCodeController.value.text.trim(),
            'state_region': stateController.value.text.trim(),
            'country_code': 'US'
          },
          'business_persons': [...selectedOwnersList],
          'business_name': businessNameController.value.text.trim() == ''
              ? legalBusinessNameController.value.text.trim()
              : businessNameController.value.text.trim(),
          'business_legal_name': legalBusinessNameController.value.text.trim(),
          'business_ein': legalBusinessIdentityController.value.text.trim(),
          'business_website': websiteController.value.text.trim(),
          'is_business_owners_provided': true,
          'business_phone_number': phoneNumberController.value.text.trim(),
        },
        'type': '[Tenants] Update Tenant'
      };
      Log.d('Request payload ==== ${jsonEncode(data)}');
      final response =
          await apiService.put(endPoint: ApiEndpoints.tenants, reqData: data);
      if (response != null) {
        if (response.statusCode == 200) {
          authService.user.value.handleBusinessTenantResult(response.data);
          if (response.data['id'] != null) {
            legalBusinessNameController.value.text =
                authService.user.value.business_legal_name ?? '';
            legalBusinessIdentityController.value.text =
                authService.user.value.business_ein ?? '';
            businessNameController.value.text =
                authService.user.value.business_name ?? '';
            websiteController.value.text =
                authService.user.value.business_website ?? '';
            phoneNumberController.value.text =
                (authService.user.value.business_phone ?? '')
                    .replaceFirst('+1-', '');
            countryController.value.text =
                authService.user.value.address.countryCode ?? 'US';
            countryCodes.forEach((element) {
              if (element['iso2_cc'].toString().toLowerCase().contains(
                  countryController.value.text.toString().toLowerCase())) {
                countryController.value.text = element['name'].toString();
              }
            });
            streetController.value.text =
                authService.user.value.address.line1 ?? '';
            streetControlle2.value.text =
                authService.user.value.address.line2 ?? '';
            stateController.value.text =
                authService.user.value.address.stateRegion ?? '';

            stateAsCityData.forEach((element) {
              if (element.stateCode.toString().toLowerCase().contains(
                  stateController.value.text.toString().toLowerCase())) {
                stateController.value.text = element.name.toString();
              }
            });
            cityController.value.text =
                authService.user.value.address.city ?? '';
            postalCodeController.value.text =
                authService.user.value.address.postalCode ?? '';

            legalFirstNameController.value.text =
                authService.user.value.representativeFirstname ?? '';
            legalLastNameController.value.text =
                authService.user.value.representativeLastName ?? '';
            representativeEmailAddressController.value.text =
                authService.user.value.representativeEmail ?? '';
            representativeJobTitleController.value.text =
                authService.user.value.jobTitle ?? '';
            representativePhoneNumberController.value.text = authService
                .user.value.representativePhone
                .toString()
                .replaceFirst('+1-', '');
            representativeCountryController.value.text =
                authService.user.value.representativeAddress.countryCode ?? '';
            countryCodes.forEach((element) {
              if (element['iso2_cc'].toString().toLowerCase().contains(
                  representativeCountryController.value.text
                      .toString()
                      .toLowerCase())) {
                representativeCountryController.value.text =
                    element['name'].toString();
              }
            });
            representativeStateController.value.text =
                authService.user.value.representativeAddress.stateRegion ?? '';

            stateAsCityData.forEach((element) {
              if (element.stateCode.toString().toLowerCase().contains(
                  representativeStateController.value.text
                      .toString()
                      .toLowerCase())) {
                representativeStateController.value.text =
                    element.name.toString();
              }
            });

            representativeCityController.value.text =
                authService.user.value.representativeAddress.city ?? '';
            representativePostalCodeController.value.text =
                authService.user.value.representativeAddress.postalCode ?? '';
            representativeStreetController.value.text =
                authService.user.value.representativeAddress.line1 ?? '';
            representativeStreetControlle2.value.text =
                authService.user.value.representativeAddress.line2 ?? '';
            dobController.value.text =
                authService.user.value.representativeDob ?? '';

            if (dobController.value.text.trim().isNotEmpty) {
              DateTime d = DateFormat('yyyy-MM-ddT00:00:00')
                  .parse(dobController.value.text.trim());
              dobController.value.text = d.format('MM/dd/yyyy');
            }

            selectedOwnersList.clear();
            businessOwnersList.clear();

            authService.user.value.businessPersonData.forEach((e) {
              Map<String, dynamic> owner = {
                'id': e['id'],
                'first_name': e['first_name'],
                'last_name': e['last_name'],
                'email': e['email'],
                'relationship_options': {
                  'is_owner': e['relationship_options']['is_owner'],
                  'is_representative': e['relationship_options']
                      ['is_representative'],
                  'is_executive': false,
                  'is_director': false,
                  'percent_ownership': e['relationship_options']
                      ['percent_ownership'],
                }
              };
              selectedOwnersList.add(owner);
              businessOwnersList.add(owner);

              selectedOwnersList.sort((a, b) {
                if (a['relationship_options']['is_representative'] &&
                    !b['relationship_options']['is_representative']) return -1;
                if (!a['relationship_options']['is_representative'] &&
                    b['relationship_options']['is_representative']) return 1;

                return 0;
              });
            });
            LoadingOverlay.of().hide();
            authService.setShouldRefreshProfile(true);
            Toast.successToast(message: 'Profile updated successfully!');
          } else {
            LoadingOverlay.of().hide();
            Toast.errorToast(message: 'somethingWentWrong'.tr);
          }
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } on dio.DioException catch (dioErr) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        if (data is List) {
          String msg = data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr;
          if (msg.toLowerCase().contains(
              'SSN last 4 is only available for US accounts.'.toLowerCase())) {
            msg =
                'We are supporting US only for now, please select US as a country.';
          }
          Toast.errorToast(message: msg);
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  Future<void> putTenantForIndividual() async {
    Get.closeAllSnackbars();
    try {
      LoadingOverlay.of().show();

      if (img != null) {
        uploadImage();
      }

      Map<String, dynamic> data;
      data = {
        'individual_details': {
          'address': {
            'city': cityController.value.text,
            'line1': streetController.value.text,
            'line2': streetControlle2.value.text,
            'state_region': stateController.value.text,
            'country_code': 'US',
            'postal_code': postalCodeController.value.text
          },
          // 'dob': '2000-01-01T00:00:00',
          'first_name': firstNameController.value.text,
          'last_name': lastNameController.value.text,
          'entity_type': 'individual',
          'phone': phoneNumberController.value.text
        },
        'type': '[Tenants] Update Tenant'
      };
      Log.d('Request payload ==== ${jsonEncode(data)}');
      final response =
          await apiService.put(endPoint: ApiEndpoints.tenants, reqData: data);
      Map<String, dynamic> tenantData = json.decode(response.toString());
      if (response != null) {
        if (response.statusCode == 200) {
          authService.user.value.handleIndividualTenantResult(tenantData);
          if (response.data['id'] != null) {
            Get.closeAllSnackbars();
            LoadingOverlay.of().hide();
            authService.setShouldRefreshProfile(true);
            Toast.successToast(message: 'Profile updated successfully!');
          } else {
            Get.closeAllSnackbars();
            LoadingOverlay.of().hide();
            Toast.errorToast(message: 'somethingWentWrong'.tr);
          }
        } else {
          Get.closeAllSnackbars();
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Get.closeAllSnackbars();
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } on dio.DioException catch (dioErr) {
      Get.closeAllSnackbars();
      LoadingOverlay.of().hide();
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        if (data is List) {
          String msg = data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr;
          if (msg.toLowerCase().contains(
              'SSN last 4 is only available for US accounts.'.toLowerCase())) {
            msg =
                'We are supporting US only for now, please select US as a country.';
          }
          Toast.errorToast(message: msg);
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }
}
