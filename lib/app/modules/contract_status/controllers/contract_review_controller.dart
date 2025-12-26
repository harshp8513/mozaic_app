import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';

class ContractReviewController extends GetxController {
  RxInt tabBarIndex = 0.obs;
  RxInt maxXAxisCount = 4.obs;
  late double sliderValue = 24.0;
  final _apiServices = Get.find<ApiServices>();
  RxBool isContractLoading = false.obs;

  final startDateController = TextEditingController().obs;
  final endDateController = TextEditingController().obs;
  RxString selectedStartDate = ''.obs;
  RxString selectedEndDate = ''.obs;
  RxBool isPending = false.obs;
  RxInt selectedContractIndex = 0.obs;

  late SimpleContractHelper contract;

  void displayNoContractFound() {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.buttonColor,
        content: Text(
          'noContractFound'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Future<void> getContract(String contractId) async {
    try {
      isContractLoading.value = true;
      final response = await _apiServices.get(
          endPoint: '${ApiEndpoints.getContractsAPI}/$contractId');
      if (response != null) {
        if (response.statusCode == 200) {
          if (response.data[''] != null) {
            displayNoContractFound();
            Get.back();
          } else {
            var data = response.data; // Uncomment and remove below static response once API working well.
            contract = SimpleContractHelper.fromSimpleContract(
                Contract.fromJson(data));
            isPending.value = contract.isActive.isFalse;
            isContractLoading.value = false;
          }
        } else {
          displayNoContractFound();
          Get.back();
          isContractLoading.value = false;
        }
      } else {
        displayNoContractFound();
        Get.back();
        isContractLoading.value = false;
      }
    } on DioException catch (dioErr) {
      displayNoContractFound();
      Get.back();
      isContractLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      displayNoContractFound();
      Get.back();
      isContractLoading.value = false;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }

  void setIsPending(bool pending) {
    isPending.value = pending;
  }

  void setSelectedContractIndex(int index) {
    selectedContractIndex.value = index;
  }

  Future<void> onTabBarChanged(int value) async {
    tabBarIndex.value = value;
    if (value == 0) {
      maxXAxisCount.value = 4;
    } else if (value == 1) {
      maxXAxisCount.value = 7;
    } else if (value == 2) {
      maxXAxisCount.value = 24;
    }
  }

  final colorList = [
    const Color(0xFFFBBC05),
    const Color(0xFF31EEF9),
    const Color(0xFF755CF3),
    const Color(0xFFA6EACA),
    const Color(0xFF1DBF73),
    const Color(0xFFDA35E9),
    const Color(0xFFf8f9b4),
    const Color(0xFFf66635),
    const Color(0xFF872626),
    const Color(0xFFf0d2d2),
  ];
}
