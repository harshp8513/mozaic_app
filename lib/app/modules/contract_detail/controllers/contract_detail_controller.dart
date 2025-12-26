import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';

class ContractDetailController extends GetxController {
  RxInt tabBarIndex = 0.obs;
  int touchedPieChartIndex = -1.obs;
  double sliderValue = 24.0;
  final _apiServices = Get.find<ApiServices>();
  RxBool isContractLoading = false.obs;
  RxBool isContractEarningsLoading = false.obs;

  RxBool isPending = false.obs;
  RxInt selectedContractIndex = 0.obs;
  SimpleContractHelper? contract;
  RxList<TransactionDetail> transactionData = <TransactionDetail>[].obs;
  RxBool isTansactionList = false.obs;

  String contractEarning = '';
  String myEarning = '';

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
            var data = response
                .data; // Uncomment and remove below static response once API working well.
            contract = SimpleContractHelper.fromSimpleContract(
                Contract.fromJson(data));

            isPending.value = contract!.isActive.isFalse;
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

  Future<void> getEarnings(String contractId) async {
    try {
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.getEarnings.replaceFirst('!@id', contractId));
      if (response != null) {
        if (response.statusCode == 200) {
          if (response.data[''] != null) {
            isContractLoading.value = false;
          } else {
            Log.d(
                'getEarnings contract_earning Details ::: - ${response.data['contract_earning']['localized_formatted_quantity']}');
            Log.d(
                'getEarnings user_earning Details ::: - ${response.data['user_earning']['localized_formatted_quantity']}');
            contractEarning = response.data['contract_earning']
                ['localized_formatted_quantity'];
            myEarning =
                response.data['user_earning']['localized_formatted_quantity'];
            isContractEarningsLoading.value = true;
          }
        } else {
          isContractEarningsLoading.value = true;
          Log.e('getEarnings ::: failed ====');
        }
      } else {
        isContractEarningsLoading.value = true;
        Log.e('getEarnings ::: null ====');
      }
    } on DioException catch (dioErr) {
      Log.e('getEarnings ::: DioException ==== ${dioErr}');
      isContractEarningsLoading.value = true;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('getEarnings ::: DATA - $data');
      } else {}
      Log.e('getEarnings ::: dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isContractEarningsLoading.value = true;
      Log.e('getEarnings ::: err.toString() ==== ${err.toString()}');
    }
  }

  Future<void> getTransactionList(String contractId) async {
    Log.e('getTransactionList :::  ${contractId}');
    try {
      final response = await _apiServices.get(
          endPoint:
              ApiEndpoints.getTransactions.replaceFirst('!@id', contractId));
      if (response != null) {
        if (response.statusCode == 200) {
          if (response.data[''] != null) {
          } else {
            Transactions data = Transactions.fromJson(response.data['data']);
            transactionData.value = data.transactions!;
            isTansactionList.value = true;
            Log.d('contract Details ::: - $response');
          }
        } else {
          isTansactionList.value = true;
          Log.e('getTransactionList ::: failed ====');
        }
      } else {
        isTansactionList.value = true;
        Log.e('getTransactionList ::: null ====');
      }
    } on DioException catch (dioErr) {
      Log.e('getTransactionList ::: DioException ==== ${dioErr}');
      isTansactionList.value = true;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('getTransactionList ::: DATA - $data');
      } else {}
      Log.e(
          'getTransactionList ::: dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isTansactionList.value = true;
      Log.e('getTransactionList ::: err.toString() ==== ${err.toString()}');
    }
  }

  void setIsPending(bool pending) {
    isPending.value = pending;
  }

  void setSelectedContractIndex(int index) {
    selectedContractIndex.value = index;
  }


  void getPieChartData() {
    splitList.clear();
    int index = 0;
    for (var i in contract!.incomes!) {
      for (var d in i.descendents!) {
        if (d.entity == 'flat-rate') {
          splitList['index$index'] = d.rate ?? 0.0;
          index++;
        }
      }
    }
  }

  List<PieChartSectionData> showingSections() {
    if (contract != null &&
        contract!.incomes != null &&
        contract!.incomes!.isNotEmpty) {
      getPieChartData();
    } else {
      Log.d('No data available in contract or incomes.');
    }
    final List<PieChartSectionData> showingSections = [];
    splitList.forEach((key, value) {
      showingSections.add(PieChartSectionData(
        color: colorList[int.parse(key.toString().split('x').last)],
        radius: 40,
        value: value,
        showTitle: touchedPieChartIndex == 0 ? true : false,
        title: touchedPieChartIndex ==
                int.parse(key.toString().replaceAll('index', ''))
            ? '50%'
            : '',
        badgeWidget: touchedPieChartIndex ==
                int.parse(key.toString().replaceAll('index', ''))
            ? Container(
                margin: const EdgeInsets.only(bottom: 40.0),
                height: 53,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: 0,
                      child: Transform.rotate(
                        angle: 90 * (3.14159265359 / 40),
                        child: Container(
                          color: Colors.white,
                          child: const SizedBox(
                            width: 15,
                            height: 15,
                          ),
                        ),
                      ),
                    ),
                    Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.only(
                            left: 15, right: 15, top: 10, bottom: 10),
                        child: Text('${value}%',
                            style: interTextStyle.copyWith(
                              fontSize: 14,
                              color: AppColors.black,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w600,
                            ))),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ));
    });

    return showingSections;
  }

  final splitList = {
    'index0': 30.0,
    'index1': 50.0,
    'index2': 20.0,
  };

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
