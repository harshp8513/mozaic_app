import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class AddFundingSourceController extends GetxController {
  final searchController = TextEditingController().obs;
  final _apiServices = Get.find<ApiServices>();
  final storage = Get.find<StorageService>();

}
