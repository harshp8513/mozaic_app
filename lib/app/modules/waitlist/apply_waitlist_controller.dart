import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/waitlist/waitlist_view.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';

class ApplyWaitlistController extends GetxController {
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> channelHandleController =
      TextEditingController().obs;
  Rx<TextEditingController> companyNameController = TextEditingController().obs;
  Rx<TextEditingController> primarySocialController =
      TextEditingController().obs;
  Rx<TextEditingController> simpleBackground =
      TextEditingController(text: ' ').obs; // Set default value

  FocusNode emailNode = FocusNode();
  FocusNode channelNode = FocusNode();
  FocusNode companyNameNode = FocusNode();

  RxBool isLoading = false.obs;

  final waitListFormKey = GlobalKey<FormState>().obs;
  final _apiServices = Get.find<ApiServices>();

  final authService = Get.find<AuthenticationService>();

  RxBool isCreator = true.obs;

  late String creatorTypeSelection;
  late String companyTypeSelection;

  Rx<TextEditingController> creatorTypeController = TextEditingController().obs;
  Rx<TextEditingController> companyTypeController = TextEditingController().obs;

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
    'flag_emoji': ':us:'
  }).obs;

  @override
  void onInit() {
    super.onInit();
    update();
  }

  void applyWaitList() async {
    try {
      isLoading.value = true;

      var reqData = {
        'lifecycle': 'payerWaitlist',
        'first_name': '',
        'last_name': '',
        'transaction_volume': '',
        'country': country.value.displayNameNoCountryCode.split(' (')[0],
        "user_type": isCreator == true ? "creator" : "business",
      };

      if (isCreator == true) {
        reqData['social_media_primary'] = creatorTypeSelection;
        reqData['social_media_handle'] = channelHandleController.value.text;
      } else {
        reqData['company_type'] = companyTypeSelection;
        reqData['company'] = companyNameController.value.text;
      }

      Log.d('reqData :: ${reqData}');
      isLoading.value = false;

      final response = await _apiServices.post(
          endPoint: ApiEndpoints.waitlist, reqData: reqData);
      isLoading.value = false;
      Log.d(
          'applyWaitList :: response :: ${response!.data}  ${response!.statusCode}');
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Get.offAll(WaitlistView());
        }
      }
    } on dio.DioException catch (dioErr) {
      isLoading.value = false;
      Log.d('applyWaitList :: dioErr :: ${dioErr.response}');
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Toast.errorToast(
          message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    }
  }
}
