import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckWaitlistStatusController extends GetxController {
  final formKey = GlobalKey<FormState>().obs;
  final emailController = TextEditingController().obs;

  void checkStatus() {
    if (formKey.value.currentState!.validate()) {}
  }
}
