import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';

class InvitationViewController extends GetxController {
  final formKey = GlobalKey<FormState>().obs;
  final analytics = FirebaseAnalyticsService.instance;

  final nameController = TextEditingController().obs;
  final emailController = TextEditingController().obs;

  RxString name = ''.obs;
  RxString email = ''.obs;

  RxBool isNameFieldFocused = false.obs;
  RxBool isEmailFieldFocused = false.obs;
  final _apiServices = Get.find<ApiServices>();

  ///TextField FocusNode
  FocusNode nameNode = FocusNode();
  FocusNode emailNode = FocusNode();

  Future<void> inviteUser({
    required String name,
    required String email,
  }) async {
    try {
      LoadingOverlay.of().show();
      var reqData = {
        'known_name': name,
        'email': email,
        'email_message':
            'Hi ${name}\n\nYou have been invited to ${email} on mozaic!\n\nSign up below to start getting paid!'
      };

      Log.d('req --- ${jsonEncode(reqData)}');

      final response = await _apiServices.post(
        endPoint: ApiEndpoints.postCreateUserContacts,
        reqData: reqData,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          LoadingOverlay.of().hide();
          Get.back();
          Toast.successToast(message: '$name added successfully!');
          nameController.value.clear();
          emailController.value.clear();

          Log.d('response :: ${response.data}');
        }
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } catch (err) {
      Log.d(err);
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      // if(err.toString() == 'DioException [bad response]: Contact already exist'){
      //   Toast.errorToast(message: 'contactAlreadyExist'.tr);
      // }else{
      //   Toast.errorToast(message: 'somethingWentWrong'.tr);
      // }
    }
  }
}
