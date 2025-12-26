import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/transactionmodel.dart';

class SplitBuilderController extends GetxController {
  int touchedPieChartIndex = -1.obs;
  late String dropDownSelection;
  Rx<TextEditingController> simpleBackground =
      TextEditingController(text: ' ').obs;
  RxList<TransactionDetail> recentTransactionList = <TransactionDetail>[].obs;
  int selectedTransactionIndex = -1;
  final titleController = TextEditingController().obs;
  final descriptionController = TextEditingController().obs;
  RxInt assetsSourceCount = 2.obs;

  final List<Map<String, dynamic>> recoupmentData = [
    {
      'image': AppImages.defaultImage,
      'userName': 'Eleanor Pena',
      'part': '800\$',
      'designation': 'Vocals',
      'details': 'Recoupment of \$800 at a take of 25% until paid back.',
      'progressDetails': '50% payment progress',
      'recoupedTotalPercentage': 50.0,
    },
    {
      'image': AppImages.defaultImage,
      'userName': 'Joanna Doe',
      'part': '300\$',
      'designation': 'Lead Guitar',
      'details': 'Recoupment of \$800 at a take of 25% until paid back.',
      'progressDetails': '100% payment progress',
      'recoupedTotalPercentage': 100.0,
    },
    {
      'image': AppImages.defaultImage,
      'userName': 'Eleanor Pena',
      'part': '100\$',
      'designation': 'Lead Guitar',
      'details': 'Recoupment of \$800 at a take of 25% until paid back.',
      'progressDetails': '80% payment progress',
      'recoupedTotalPercentage': 80.0,
    },
  ];

  final List<Map<String, dynamic>> splitTransactions = [
    {
      'image': AppImages.defaultImage,
      'userName': 'James Akemiage',
      'email': 'jamesakem@gmail.com',
      'splitPart': '50%',
    },
    {
      'image': AppImages.defaultImage,
      'userName': 'James Akemiage',
      'email': 'jamesakem@gmail.com',
      'splitPart': '40%',
    },
    {
      'image': AppImages.defaultImage,
      'userName': 'James Akemiage',
      'email': 'jamesakem@gmail.com',
      'splitPart': '10%',
    },
  ];

  final splitAgreements = [
    {
      'imageUrl': '', // Add default profile image
      'name': 'You',
      'role': 'Vocals',
      'percentage': 50,
      'showCrown': true,
      'showProgressBar': false,
    },
    {
      'imageUrl': '',
      'name': 'Mary',
      'role': 'Vocals',
      'percentage': 40,
      'showCrown': false,
      'showProgressBar': false,
    },
    {
      'imageUrl': '',
      'name': 'John',
      'role': 'Vocals',
      'percentage': 10,
      'showCrown': false,
      'showProgressBar': false,
    },
  ].obs;

  @override
  void onInit() {
    super.onInit();
  }

  void setSelectedTransactionIndex(int index) {
    selectedTransactionIndex = index;
  }

  List<PieChartSectionData> showingSections() {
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
    'index0': 50.0,
    'index1': 40.0,
    'index2': 10.0,
  };

  final colorList = [
    const Color(0xFF31EEF9),
    const Color(0xFFFBBC05),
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
