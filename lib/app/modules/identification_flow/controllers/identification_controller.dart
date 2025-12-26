import 'dart:convert';

import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/json/country_json.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/json/load_country_json.dart';
import 'package:mozaic/app/data/json/select_state_model.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/usermodel.dart';
import 'package:mozaic/app/modules/add_payment_method/views/add_bank_account_view.dart';
import 'package:mozaic/app/modules/add_payment_method/views/add_card_view.dart';
import 'package:mozaic/app/modules/add_payment_method/views/deposit_method_view.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/modules/identification_flow/views/additional_verification_view.dart';
import 'package:mozaic/app/modules/identification_flow/views/business_owners_view.dart';
import 'package:mozaic/app/modules/identification_flow/views/identification_address_view.dart';
import 'package:mozaic/app/modules/identification_flow/views/identification_name_view.dart';
import 'package:mozaic/app/modules/identification_flow/views/select_type_view.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/pyament_flow_controller.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

import '../../../services/storage_services/storage_services.dart';

class IdentificationController extends GetxController {
  RxInt currentPageIndex = 0.obs;
  RxDouble pageProgressValue = 0.0.obs;
  RxDouble paymentMethodProgressValue = 0.5.obs;

  final stateSearchController = TextEditingController().obs;
  RxBool isStateSearch = false.obs;
  RxList<States> searchStateData = <States>[].obs;
  RxList<States> stateAsCityData = <States>[].obs;
  RxList<CountriesModel> countriesModel = <CountriesModel>[].obs;

  RxBool isLoading = false.obs;
  RxBool isCardOrAccountNotAdded = false.obs;

  RxInt initialPage = 0.obs;
  final pageController = PageController(initialPage: 0).obs;
  final paymentFlowController = Get.put(PaymentFlowController());
  final sendMoneyController = Get.put(SendMoneyController());
  Rx<UserModel> user = UserModel().obs;
  final authServiceController = Get.find<AuthenticationService>();

  bool isPayout = true;
  bool isFirstPayout = false;
  RxList businessOwnersList = RxList.empty();
  RxList selectedOwnersList = RxList.empty();

  @override
  void onInit() {
    super.onInit();
    FireBaseAnalytics.logEvent(page: 'IdentificationAddressView');
    getCountry();
    List args = Get.arguments ?? [];
    final method = args.length > 2 ? Get.arguments[0] : 'PayoutMethod';
    isPayout = method == 'PayoutMethod';
    isFirstPayout = false;
    RxDouble val = (1 / 4).obs;
    pageProgressValue.value = val.value;

    if (method == 'firstPayout' && args.length >= 4) {
      initialPage.value = Get.arguments[1];
      selectedType.value = Get.arguments[2];
      selectedIcon.value = Get.arguments[3];
      isFirstPayout = true;
    } else {
      initialPage.value = args.length > 2 ? Get.arguments[2] : 0;
    }
    selectedCountryCode.value = 'US';
    selectedCountryCurrency.value = 'USD';
  }

  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
    pageController.value.jumpToPage(initialPage.value);
  }

  List pages = [
    // SelectCountryView(),
    SelectTypeView(),
    IdentificationAddressView(),
    IdentificationNameView(),
    // TaxInformationView(),
    BusinessOwnersView(),
    AdditionalVerificationView(),
    DepositMethodView(),
    AddBankAccountView(),
    AddCardView(),
  ];

  double increasePageProgressValue() {
    double val = selectedType.value == 'individual' ? (1 / 2.67) : (1 / 4);
    pageProgressValue.value = pageProgressValue.value + val;
    return pageProgressValue.value;
  }

  double decreasePageProgressValue() {
    double val = selectedType.value == 'individual' ? (1 / 2.67) : (1 / 4);
    pageProgressValue.value = pageProgressValue.value - val;
    return pageProgressValue.value;
  }

  getCountry() async {
    await loadCountriesFromAssets().then((value) {
      countriesModel.value = value;
    });
    countriesModel.forEach((element) {
      if (authServiceController.user.value.countryCode == element.iso2) {
        if (element.states != null && element.states!.isNotEmpty) {
          stateAsCityData.addAll(element.states!);
        }
      }
    });
  }

  RxString stripeError = ''.obs;

  ///GLOBAL KEY(FIELD STATE)
  final identificationNameKey = GlobalKey<FormState>();
  final identificationAddressKey = GlobalKey<FormState>();
  final addBankAccountKey = GlobalKey<FormState>();
  final addCardKey = GlobalKey<FormState>();
  final additionalVerificationKey = GlobalKey<FormState>();
  final addOwnerKey = GlobalKey<FormState>();

  ///COUNTRY SELECTION
  RxString selectedCountryCode = ''.obs;
  RxString selectedCountryCurrency = ''.obs;

  ///SELECT TYPE
  RxInt selectedTypeIndex = (-1).obs;

  RxString selectedIcon = ''.obs;
  RxString selectedType = ''.obs;

  ///DEPOSIT METHOD
  RxInt selectedDepositMethodIndex = (-1).obs;

  String stripeToken = '';

  final _apiServices = Get.find<ApiServices>();
  final authService = Get.find<AuthenticationService>();

  final storage = Get.put(StorageService());

  ///TextField Controller
  final firstNameController = TextEditingController().obs;
  final lastNameController = TextEditingController().obs;
  final dobController = TextEditingController().obs;
  final phoneNumberController = TextEditingController().obs;
  final businessNameController = TextEditingController().obs;
  final streetAddressController = TextEditingController().obs;
  final secondAddressController = TextEditingController().obs;
  final cityController = TextEditingController().obs;
  final stateController = TextEditingController().obs;
  final zipCodeController = TextEditingController().obs;
  final ssnNumberController = TextEditingController().obs;
  final businessTaxIdController = TextEditingController().obs;
  final fullSSNController = TextEditingController().obs;
  final cardNumberController = TextEditingController().obs;
  final expController = TextEditingController().obs;
  final cvvController = TextEditingController().obs;
  final accountNickNameController = TextEditingController().obs;
  final routingNumberController = TextEditingController().obs;
  final accountNumberController = TextEditingController().obs;
  final confirmAccountNumberController = TextEditingController().obs;

  final legalBusinessNameController = TextEditingController().obs;
  final employerIdentificationController = TextEditingController().obs;
  final businessWebsiteController = TextEditingController().obs;
  final emailController = TextEditingController().obs;
  final jobTitleController = TextEditingController().obs;
  final businessPhoneNoController = TextEditingController().obs;
  final businessStreetAddressController = TextEditingController().obs;
  final businessSecondAddressController = TextEditingController().obs;
  final businessCityController = TextEditingController().obs;
  final businessStateController = TextEditingController().obs;
  final businessZipCodeController = TextEditingController().obs;

  final ownerFirstNameController = TextEditingController().obs;
  final ownerLastNameController = TextEditingController().obs;
  final ownerEmailController = TextEditingController().obs;
  final ownerShareController = TextEditingController().obs;

  ///TextField FocusNode
  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode dobNode = FocusNode();
  FocusNode phoneNumberNode = FocusNode();
  FocusNode businessNameNode = FocusNode();
  FocusNode streetAddressNode = FocusNode();
  FocusNode secondAddressNode = FocusNode();
  FocusNode cityNode = FocusNode();
  FocusNode stateNode = FocusNode();
  FocusNode zipCodeNode = FocusNode();
  FocusNode ssnNumberNode = FocusNode();
  FocusNode cardNumberNode = FocusNode();
  FocusNode expNode = FocusNode();
  FocusNode cvvNode = FocusNode();
  FocusNode accountNickNameNode = FocusNode();
  FocusNode routingNumberNode = FocusNode();
  FocusNode accountNumberNode = FocusNode();
  FocusNode confirmAccountNumberNode = FocusNode();
  FocusNode fullSSNNode = FocusNode();

  FocusNode legalBusinessNameNode = FocusNode();
  FocusNode employerIdentificationNode = FocusNode();
  FocusNode businessWebsiteNode = FocusNode();
  FocusNode emailNode = FocusNode();
  FocusNode jobTitleNode = FocusNode();
  FocusNode businessPhoneNoNode = FocusNode();
  FocusNode businessStreetAddressNode = FocusNode();
  FocusNode businessSecondAddressNode = FocusNode();
  FocusNode businessCityNode = FocusNode();
  FocusNode businessStateNode = FocusNode();
  FocusNode businessZipCodeNode = FocusNode();

  FocusNode ownerFirstNameNode = FocusNode();
  FocusNode ownerLastNameNode = FocusNode();
  FocusNode ownerEmailNode = FocusNode();
  FocusNode ownerShareNode = FocusNode();

  RxBool isOwnerDataValid = true.obs;
  RxBool isTermsAccepted = false.obs;

  DateTime pickedDate = DateTime.now();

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

  Future<void> putTenant(Function(bool) callback) async {
    try {
      isLoading.value = true;
      DateTime dateTime =
          DateFormat('MM/dd/yyyy').parse(dobController.value.text.trim());
      String dateLocal =
          dateTime.toUtc().format("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'");

      Map<String, dynamic> data;

      if (selectedType.value == 'individual') {
        data = {
          'entity_type': 'individual',
          'individual_details': {
            'address': {
              'city': cityController.value.text.trim(),
              'line1': streetAddressController.value.text.trim(),
              'line2': secondAddressController.value.text.trim(),
              'state_region': stateController.value.text.trim(),
              'country_code': selectedCountryCode.value,
              'postal_code': zipCodeController.value.text.trim()
            },
            'federal_tax_id': selectedType.value == 'individual'
                ? ssnNumberController.value.text.trim()
                : businessTaxIdController.value.text.trim(),
            'phone': phoneNumberController.value.text.trim(),
            'dob': dateLocal,
            'first_name': firstNameController.value.text.trim(),
            // 'invite_token': null,
            'last_name': lastNameController.value.text.trim(),
          }
        };
      } else {
        data = {
          'entity_type': 'organization',
          'business_details': {
            'business_address': {
              'line1': businessStreetAddressController.value.text.trim(),
              'line2': businessSecondAddressController.value.text.trim(),
              'city': businessCityController.value.text.trim(),
              'postal_code': businessZipCodeController.value.text.trim(),
              'state_region': businessStateController.value.text.trim(),
              'country_code': selectedCountryCode.value
            },
            'business_persons': [...selectedOwnersList],
            'business_name': businessNameController.value.text.trim() == ''
                ? legalBusinessNameController.value.text.trim()
                : businessNameController.value.text.trim(),
            'business_legal_name':
                legalBusinessNameController.value.text.trim(),
            'business_ein': employerIdentificationController.value.text.trim(),
            'business_website': businessWebsiteController.value.text.trim(),
            'is_business_owners_provided': true,
            'business_phone_number':
                businessPhoneNoController.value.text.trim(),
          },
          'type': '[Tenants] Update Tenant'
        };
      }

      Log.d('Request payload ==== ${jsonEncode(data)}');

      final response =
          await _apiServices.put(endPoint: ApiEndpoints.tenants, reqData: data);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['id'] != null) {
            authService.user.value.setTenantId(data['id']);
            await authService.getTenant();
            await authService.getTaskList();
            await authService.updateTaskStatus(0);
            storage.writeString(key: StorageKey.tenantId, value: data['id']);
            storage.writeString(
                key: StorageKey.countryCode, value: selectedCountryCode.value);
            user.value.tenantId = await storage.readString(StorageKey.tenantId);
            user.value.countryCode =
                await storage.readString(StorageKey.countryCode);
            Log.d('tenantId ---- ${user.value.tenantId}');
            Log.d('countryCode ---- ${user.value.countryCode}');
            authService.isIdentified = true;
            Toast.successToast(message: 'Identified successfully!');
            callback(true);
          } else {
            Toast.errorToast(message: 'somethingWentWrong'.tr);
          }
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      isLoading.value = false;
    } on DioException catch (dioErr) {
      isLoading.value = false;
      callback(false);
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

  Future<void> generateDebitCardToken() async {
    isLoading.value = true;
    List<String> expData = expController.value.text.trim().split('/');

    CardDetails card = CardDetails();
    card = card.copyWith(number: cardNumberController.value.text.trim());
    card = card.copyWith(expirationYear: int.tryParse(expData.last));
    card = card.copyWith(expirationMonth: int.tryParse(expData.first));
    card = card.copyWith(cvc: cvvController.value.text.trim());
    await Stripe.instance.dangerouslyUpdateCardDetails(card);

    try {
      String selectedCountryCurrency = '';
      String selectedCountryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      countryCodes.forEach((element) {
        if (element['iso2_cc'] == selectedCountryCode) {
          selectedCountryCurrency = element['currency']['code'];
        }
      });
      Log.d('Selected Country at Preference ft --- $selectedCountryCurrency');
      CreateTokenParams custData = CreateTokenParams.card(
          params: CardTokenParams(
              name:
                  '${firstNameController.value.text.trim()} ${lastNameController.value.text.trim()}',
              currency: selectedCountryCurrency));
      final token = await Stripe.instance.createToken(custData);
      stripeToken = token.id;
      postPayoutMethod(true);
    } on StripeException catch (err) {
      stripeError = err.error.message!.obs;
      isLoading.value = false;
      isCardOrAccountNotAdded.value = true;
      Log.d('Data -*/-*/-*/ $err');
    } catch (err) {
      isLoading.value = false;
      isCardOrAccountNotAdded.value = true;
      Log.d('Data -*/-*/-*/ $err');
    }
  }

  void generateBankAccountToken() async {
    try {
      String selectedCountryCurrency = '';
      String selectedCountryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      countryCodes.forEach((element) {
        if (element['iso2_cc'] == selectedCountryCode) {
          selectedCountryCurrency = element['currency']['code'];
        }
      });
      isLoading.value = true;
      CreateTokenParams custData = CreateTokenParams.bankAccount(
        params: BankAccountTokenParams(
            currency: selectedCountryCurrency,
            accountNumber: accountNumberController.value.text.trim(),
            country: selectedCountryCode,
            routingNumber: routingNumberController.value.text.trim(),
            accountHolderName:
                '${firstNameController.value.text.trim()} ${lastNameController.value.text.trim()}',
            accountHolderType: selectedType.value == 'business'
                ? BankAccountHolderType.Company
                : BankAccountHolderType.Individual),
      );
      final token = await Stripe.instance.createToken(custData);
      stripeToken = token.id;
      Log.d('generateBankAccountToken() stripe token ==== ${token.id}');
      postPayoutMethod(false);
    } on StripeException catch (err) {
      stripeError.value = err.error.message!;
      isLoading.value = false;
      isCardOrAccountNotAdded.value = true;
      Log.d(err);
      rethrow;
    } catch (err) {
      isLoading.value = false;
      isCardOrAccountNotAdded.value = true;
      Log.d(err);
      rethrow;
    }
  }

  Object getPayoutMethodReqData(
    bool isForCard, {
    String selectedCountryCode = '',
    String selectedCountryCurrency = '',
  }) {
    Map<String, dynamic> reqData;
    if (isForCard) {
      reqData = {
        'default_for_currency': true,
        'tokenized_account': {'token': stripeToken},
        'user_id': authService.user.value.tenantId!
      };
    } else {
      reqData = {
        'bank_account': {
          'aba_routing_number': routingNumberController.value.text.trim(),
          'account_holder_name':
              '${firstNameController.value.text.trim()} ${lastNameController.value.text.trim()}',
          'account_holder_type':
              selectedType.value == 'business' ? 'company' : 'individual',
          'account_number': accountNumberController.value.text.trim(),
          'country': selectedCountryCode,
          'currency':
              selectedCountryCurrency, // will update as per user profile
          'routing_number': routingNumberController.value.text.trim(),
        },
        'default_for_currency': true,
        'tokenized_account': {'token': stripeToken},
        'user_id': authService.user.value.tenantId!
      };
    }
    Log.d('reqData ----- $reqData');
    return reqData;
  }

  Object getPaymentMethodReqData(
    bool isForCard, {
    String selectedCountryCode = '',
    String selectedCountryCurrency = '',
  }) {
    Map<String, dynamic> reqData;
    if (isForCard) {
      reqData = {
        'card_token': stripeToken,
        'default_for_currency': true,
      };
    } else {
      reqData = {
        'bank_account': {
          'aba_routing_number': routingNumberController.value.text.trim(),
          'account_holder_name':
              '${firstNameController.value.text.trim()} ${lastNameController.value.text.trim()}',
          'account_holder_type':
              selectedType.value == 'business' ? 'company' : 'individual',
          'account_number': accountNumberController.value.text.trim(),
          'country': selectedCountryCode,
          'currency': selectedCountryCurrency,
          'routing_number': routingNumberController.value.text.trim(),
        },
        'bank_account_token': stripeToken,
        'default_for_currency': true,
      };
    }
    Log.d('reqData ----- $reqData');
    return reqData;
  }

  Future<void> postPayoutMethod(bool isForCard) async {
    try {
      String selectedCountryCurrency = '';
      String selectedCountryCode =
          await storage.readString(StorageKey.countryCode) ?? '';
      countryCodes.forEach((element) {
        if (element['iso2_cc'] == selectedCountryCode) {
          selectedCountryCurrency = element['currency']['code'];
        }
      });
      Log.d('Country Code ----- $selectedCountryCode');
      Log.d('Country Currency ----- $selectedCountryCurrency');
      final response = await _apiServices.post(
        endPoint: isPayout
            ? ApiEndpoints.addPayoutMethods
            : ApiEndpoints.addPaymentMethods,
        reqData: isPayout
            ? getPayoutMethodReqData(
                isForCard,
                selectedCountryCode: selectedCountryCode,
                selectedCountryCurrency: selectedCountryCurrency,
              )
            : getPaymentMethodReqData(
                isForCard,
                selectedCountryCode: selectedCountryCode,
                selectedCountryCurrency: selectedCountryCurrency,
              ),
      );
      isCardOrAccountNotAdded.value = false;
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          if (data['Successful'] != null && data['Successful'] == true) {
            authService.updateTaskStatus(1);
            if (paymentFlowController.isFromPaymentsFlow.value ||
                sendMoneyController.isFromPaymentsFlow.value) {
              Get.back();
            } else {
              // c.getPayments().then((value) {
              //   isLoading.value = false;
              // });
            }
          }
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      isCardOrAccountNotAdded.value = true;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.e(data);
      } else {
        Toast.errorToast(message: 'thisAccountOrDebitCardCannotBeAdded'.tr);
      }
    }
  }

  void clearAddOwnerFields() {
    ownerFirstNameController.value.clear();
    ownerLastNameController.value.clear();
    ownerEmailController.value.clear();
    ownerShareController.value.clear();
  }

  void addRepresentative() {
    DateTime dateTime =
        DateFormat('MM/dd/yyyy').parse(dobController.value.text.trim());
    String dateLocal = dateTime.toUtc().format("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'");
    Map<String, dynamic> representative = {
      'first_name': firstNameController.value.text.trim(),
      'federal_tax_id': ssnNumberController.value.text.trim(), // last4ssn
      'last_name': lastNameController.value.text.trim(),
      'job_title': jobTitleController.value.text.trim(),
      'dob': dateLocal,
      'address': {
        'city': cityController.value.text.trim(),
        'line1': streetAddressController.value.text.trim(),
        'line2': secondAddressController.value.text.trim(),
        'state_region': stateController.value.text.trim(),
        'country_code': selectedCountryCode.value,
        'postal_code': zipCodeController.value.text.trim()
      },
      'phone': phoneNumberController.value.text.trim(),
      'email': emailController.value.text.trim(),
      'relationship_options': {
        'is_owner': true, //false,
        'is_representative': true,
        'is_executive': false,
        'is_director': false,
        'percent_ownership': ownerShareController.value.text.trim(),
      }
    };

    if (businessOwnersList.length > 0) {
      representative['relationship_options']['percent_ownership'] =
          businessOwnersList[0]['relationship_options']['percent_ownership'];
    }

    if (isRepresentativeExists()) {
      int index = businessOwnersList.indexWhere((owner) =>
          owner['relationship_options']['is_representative'] == true);
      businessOwnersList.replaceRange(index, 1, [representative]);

      index = -1;

      index = selectedOwnersList.indexWhere((owner) =>
          owner['relationship_options']['is_representative'] == true);
      if (index >= 0) {
        selectedOwnersList[index] = representative;
      }
    } else {
      businessOwnersList.add(representative);
    }
  }

  void addOwner({bool isForRepresentative = false, int index = 0}) {
    double totalOwnership = 0;
    for (var owner in selectedOwnersList) {
      totalOwnership += double.parse(
          owner['relationship_options']['percent_ownership'] ?? '0');
    }

    double newOwnerPercentage =
        double.parse(ownerShareController.value.text.trim());
    if (totalOwnership + newOwnerPercentage > 100) {
      Toast.errorToast(
          message: 'Total ownership percentage cannot exceed 100%.');
      clearAddOwnerFields();
      return;
    }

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
          'is_representative': false,
          'is_executive': false,
          'is_director': false,
          'percent_ownership': ownerShareController.value.text.trim(),
        }
      };
      selectedOwnersList.add(owner);
      businessOwnersList.add(owner);
    }
    selectedOwnersList.sort((a, b) {
      if (a['relationship_options']['is_representative'] &&
          !b['relationship_options']['is_representative']) return -1;
      if (!a['relationship_options']['is_representative'] &&
          b['relationship_options']['is_representative']) return 1;

      return 0;
    });
    clearAddOwnerFields();
  }

  void editOwner({required int index, bool isForRepresentative = false}) {
    // double totalOwnership = 0;
    // for (var owner in selectedOwnersList) {
    //   if (owner['email'] != selectedOwnersList[index]['email']) {
    //     totalOwnership += double.parse(
    //         owner['relationship_options']['percent_ownership'] ?? '0');
    //   }
    // }
    //
    // double newOwnerPercentage =
    //     double.parse(ownerShareController.value.text.trim());
    // clearAddOwnerFields();
    // if (totalOwnership + newOwnerPercentage > 100) {
    //   Toast.errorToast(
    //       message: 'Total ownership percentage cannot exceed 100%.');
    //   return;
    // }

    if (isForRepresentative) {
      Map<String, dynamic> owner = businessOwnersList[index];
      owner['relationship_options']['is_owner'] = true;

      int idx =
          selectedOwnersList.indexWhere((e) => e['email'] == owner['email']);
      if (idx != -1) {
        selectedOwnersList[idx] = owner;
      }
    } else {
      Map<String, dynamic> owner = {
        'first_name': ownerFirstNameController.value.text.trim(),
        'last_name': ownerLastNameController.value.text.trim(),
        'email': ownerEmailController.value.text.trim(),
        'relationship_options': {
          'is_owner': true,
          'is_representative': false,
          'is_executive': false,
          'is_director': false,
          'percent_ownership': ownerShareController.value.text.trim(),
        }
      };

      if (index < selectedOwnersList.length) {
        for (var i = 0; i < selectedOwnersList.length; i++) {
          if (selectedOwnersList[i]['email'] == owner['email']) {
            selectedOwnersList[i] = owner;
          }
        }
      }

      if (index < businessOwnersList.length) {
        for (var i = 0; i < businessOwnersList.length; i++) {
          if (businessOwnersList[i]['email'] == owner['email']) {
            businessOwnersList[i] = owner;
          }
        }
      }
    }
    selectedOwnersList.sort((a, b) {
      if (a['relationship_options']['is_representative'] &&
          !b['relationship_options']['is_representative']) return -1;
      if (!a['relationship_options']['is_representative'] &&
          b['relationship_options']['is_representative']) return 1;

      return 0;
    });
    clearAddOwnerFields();
  }

  void removeOwner(int index, bool is_Representative) {
    selectedOwnersList.removeAt(index);
    selectedOwnersList.refresh();
    if (is_Representative == false) {
      businessOwnersList.removeAt(index);
      businessOwnersList.refresh();
    }
  }

  bool isRepresentativeAdded() {
    bool isRepresentativeAdded = false;
    selectedOwnersList.forEach((owner) {
      if (owner['relationship_options']['is_representative'] == true) {
        // if (owner['relationship_options']['percent_ownership'] == '') {
        //   owner['relationship_options']['percent_ownership'] = '0';
        // }
        isRepresentativeAdded = true;
      }
    });
    Log.d('isRepresentativeAdded === $isRepresentativeAdded');
    return isRepresentativeAdded;
  }

  bool isRepresentativeExists({String email = ''}) {
    bool isRepresentativeExists = false;
    businessOwnersList.forEach((owner) {
      if (email.trim().isEmpty) {
        if (owner['relationship_options']['is_representative'] == true) {
          isRepresentativeExists = true;
        }
      } else {
        if (owner['email'] == email) {
          isRepresentativeExists = true;
        }
      }
    });
    Log.d('isRepresentativeExists === $isRepresentativeExists');
    return isRepresentativeExists;
  }

  double isPercentageValue(
      {String percentage = '', required bool isRepresentative, int? index}) {
    double isRepresentativePercentage = double.parse(percentage);

    if (isRepresentative == true && selectedOwnersList.length == 0) {
      return isRepresentativePercentage;
    } else {
      if (index != null && index < businessOwnersList.length) {
        isRepresentativePercentage -= double.parse(businessOwnersList[index]
                ['relationship_options']['percent_ownership']
            .toString());
      }
      businessOwnersList.forEach((owner) {
        if (owner['relationship_options']['percent_ownership'] != null &&
            owner['relationship_options']['percent_ownership']
                .toString()
                .isNotEmpty) {
          isRepresentativePercentage += double.parse(
              owner['relationship_options']['percent_ownership'].toString());
        }
      });
      return isRepresentativePercentage;
    }
  }
}
