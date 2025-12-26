import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' as io;
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/split/add_funding_source/modal/funding_source_model.dart';
import 'package:mozaic/app/modules/splits/views/split_detail_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class SplitDetailController extends GetxController {
  final _apiServices = Get.find<ApiServices>();
  int touchedPieChartIndex = -1.obs;
  RxInt assetsSourceCount = 2.obs;
  late String dropDownSelection;
  Rx<TextEditingController> simpleBackground = TextEditingController(text: ' ').obs;
  int selectedTransactionIndex = -1;
  final titleController = TextEditingController().obs;
  final descriptionController = TextEditingController().obs;
  RxBool isLoading = false.obs;
  RxBool isDataUploaded = false.obs;
  RxBool isImageChangeLoading = false.obs;
  RxBool isArchiveSplitLoading = false.obs;
  RxBool isLocalImage = false.obs;
  final authService = Get.find<AuthenticationService>();


  String bearerToken = '';

  Rx<FundingSourceModel> FundingSourceResponse = FundingSourceModel().obs;

  Future<void> getBearerToken() async {
    final storage = Get.find<StorageService>();
    bearerToken = await storage.readString(StorageKey.bearerToken) ?? '';
  }

  final List<AssetItem> selectedAssets = [
    AssetItem(
      title: 'Friday Nights at the Stillery',
      thumbnailUrl: AppImages.youtubeVideo1,
      description: 'Olivia Musics - video 1',
      views: '5.5M',
    ),
    AssetItem(
      title: 'Friday Nights at the Stillery P...',
      thumbnailUrl: AppImages.youtubeVideo1,
      description: 'Olivia Musics - video 1',
      views: '5.5M',
    ),
    AssetItem(
      title: 'Friday Nights at the Stillery',
      thumbnailUrl: AppImages.youtubeVideo1,
      description: 'Olivia Musics - video 1',
      views: '5.5M',
    ),
    AssetItem(
      title: 'Friday Nights at the Stillery P...',
      thumbnailUrl: AppImages.youtubeVideo1,
      description: 'Olivia Musics - video 1',
      views: '5.5M',
    ),
    AssetItem(
      title: 'Friday Nights at the Stillery',
      thumbnailUrl: AppImages.youtubeVideo1,
      description: 'Olivia Musics - video 1',
      views: '5.5M',
    ),
  ];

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

  // Rx<SimpleSplit> splitsDetailsData = SimpleSplit().obs;

  // Rx<DashboardSplitModel> splitsDetailsData = DashboardSplitModel().obs;
  RxString fromWhere = ''.obs;
  RxString contractId = ''.obs;

  RxBool isDataLoading = false.obs;
  RxString fundingSource = ''.obs;

  Rx<SimpleSplit> detailSplitModel = SimpleSplit().obs;
  Rx<CreateSplitListModel> detailSimpleSplitModel = CreateSplitListModel().obs;
  dynamic detailSplitDynamicModel = jsonEncode(CreateSplitListModel());
  RxBool isSplitDataLoading = false.obs;

  // @override
  // void onInit() async {
  //   super.onInit();
  //   isDataLoading.value = true;
  //   await getBearerToken();
  //   if (Get.arguments != null) {
  //     fromWhere.value = Get.arguments['fromWhere'] ?? '';
  //     contractId.value = Get.arguments['contractId'] ?? '';
  //     detailSplitModel.value = Get.arguments['splitData'] ?? SimpleSplit();
  //     titleController.value.text = detailSplitModel.value.title;
  //     descriptionController.value.text = detailSplitModel.value.description;
  //     await getSplitById(contractID: detailSplitModel.value.contractId);
  //   }
  //   print('incomes :: ${detailSplitModel.value.incomes}');
  //
  //   // if(fundingSource.value != null && fundingSource.value.isNotEmpty)
  //   if (detailSplitModel.value.incomes != null && detailSplitModel.value.incomes!.isNotEmpty) {
  //     await getFundingSource(fundingSourceId: detailSplitModel.value.incomes![0].fundingSourceId);
  //   }
  //
  //   await getSplitTransaction(contractId: detailSplitModel.value.contractId);
  //
  //   isDataLoading.value = false;
  // }

  void setSelectedTransactionIndex(int index) {
    selectedTransactionIndex = index;
  }

  List<PieChartSectionData> showingSections({SplitTierDescendent? splitTire}) {
    int index = 0;
    splitList.clear();
    splitNameList.clear();
    splitTire!.descendents!.forEach((element) {
      splitList['index${index}'] = (element.rate * 100);
      splitNameList['index${index++}'] = element.to!.knownName.isEmpty ? 'Person' : element.to!.knownName;
    });

    if(colorList.isEmpty || colorList.length < splitTire.descendents!.length) {
      generateColorsList(splitTire.descendents!.length);
    }
    final List<PieChartSectionData> showingSections = [];

    splitList.forEach((key, value) {
      showingSections.add(PieChartSectionData(
        color: colorList[int.parse(key.toString().split('x').last)],
        radius: 40,
        value: value,
        showTitle: touchedPieChartIndex == 0 ? true : false,
        title: touchedPieChartIndex == int.parse(key.toString().replaceAll('index', '')) ? '50%' : '',
        badgeWidget: touchedPieChartIndex == int.parse(key.toString().replaceAll('index', ''))
            ? Container(
                margin: const EdgeInsets.only(bottom: 40.0),
                height: 60,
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
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
                        child: Column(
                          children: [
                            Text('${splitNameList[key]}',
                                maxLines: 1,
                                style: interTextStyle.copyWith(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 14,
                                  color: AppColors.black,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w600,
                                )),
                            Text('${value.toStringAsFixed(2)}%',
                                style: interTextStyle.copyWith(
                                  fontSize: 14,
                                  color: AppColors.black,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w600,
                                )),
                          ],
                        )),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ));
    });

    return showingSections;
  }

  Map<String, double> splitList = {};
  Map<String, dynamic> splitNameList = {};

  // final colorList = [
  //   const Color(0xFF31EEF9),
  //   const Color(0xFFFBBC05),
  //   const Color(0xFF755CF3),
  //   const Color(0xFFA6EACA),
  //   const Color(0xFF1DBF73),
  //   const Color(0xFFDA35E9),
  //   const Color(0xFFf8f9b4),
  //   const Color(0xFFf66635),
  //   const Color(0xFF872626),
  //   const Color(0xFFf0d2d2),
  // ];

  var colorList = <Color>[].obs;

  void generateColorsList(int count) {
    if (count > 0) {
      List<Color> newColors = [];
      math.Random random = math.Random();
      while (newColors.length < count) {
        Color color = Color.fromRGBO(
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
          1.0,
        );
        if (!newColors.contains(color)) {
          newColors.add(color);
        }
      }
      colorList.value = newColors;
    }
  }

  Future<void> editSplit({
    required contractId,
    required title,
    required description,
  }) async {
    try {
      isSplitDataLoading.value = true;
      String img64 = '';
      if (isLocalImage.value == true) {
        final bytes = await io.File(img!.value.path).readAsBytesSync();
        img64 = base64Encode(bytes);
        // print('Byte image *--- $img64');
      }
      detailSplitModel.value = SimpleSplit(
        id: detailSplitModel.value.id,
        contractId: detailSplitModel.value.contractId,
        title: title,
        description: description,
        startDate: detailSplitModel.value.startDate,
        endDate: detailSplitModel.value.endDate,
        owner: detailSplitModel.value.owner,
        isActive: detailSplitModel.value.isActive,
        splitTiers: detailSplitModel.value.splitTiers,
        recoupables: detailSplitModel.value.recoupables,
        incomes: detailSplitModel.value.incomes,
        activatedAt: detailSplitModel.value.activatedAt,
        activatedBy: detailSplitModel.value.activatedBy,
        isArchived: detailSplitModel.value.isArchived,
        tags: detailSplitModel.value.tags,
        lastPaymentDate: detailSplitModel.value.lastPaymentDate,
        avatar: detailSplitModel.value.avatar,
        privateAvatarImage: detailSplitModel.value.privateAvatarImage,
        hasPrivateAvatarImage: detailSplitModel.value.hasPrivateAvatarImage,
        connectorType: detailSplitModel.value.connectorType,
        shortId: detailSplitModel.value.shortId,
        object: detailSplitModel.value.object,
        createdAt: detailSplitModel.value.createdAt,
      );
      detailSplitDynamicModel = {
        'expand': 'contact',
        'avatar_bytes': img64,
        'simple_split': detailSplitModel.value,
      };
      final response = await _apiServices.put(
        endPoint: '${ApiEndpoints.simpleSplit}/${contractId}',
        reqData: detailSplitDynamicModel,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          log('Data ---- ${jsonEncode(response.data)}');
          detailSplitModel.value = SimpleSplit.fromJson(response.data);
          log('Updated split detail data ------ ${jsonEncode(detailSplitModel.value)}');
          Get.back();
          Toast.successToast(message: 'Split Data Updated Successfully');
          isSplitDataLoading.value = false;
        } else {
          isSplitDataLoading.value = false;
        }
      }
    } on DioException catch (dioErr) {
      isDataUploaded.value = false;
      if (dioErr.response != null) {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      isSplitDataLoading.value = false;
    }
  }

  Future<void> updateSplitData({required splitId, required title, required description}) async {
    try {
      isLoading.value = true;
      final response = await _apiServices.put(endPoint: '${ApiEndpoints.simpleSplit}/${splitId}', reqData: {
        'simple_split': {'title': title, 'description': description}
      });
      isLoading.value = false;
      if (response != null) {
        if (response.statusCode == 200) {
          isLoading.value = false;
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    }
  }

  Future<bool> activateSplits({required String id}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.splitsStatus}/${id}/activate?group=Mozaic',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          log('Active split response ----- ${jsonEncode(response.data)}');
          LoadingOverlay.of().hide();
          Get.to(
            SplitDetailView(
              fromWhere: Routes.OWNER_SPLIT_BUILDER_VIEW,
              contractID: response.data['contract_id'],
            ),
          );
          // Get.offAllNamed(
          //   Routes.SPLIT_DETAIL_VIEW,
          //   arguments: {
          //     'fromWhere': Routes.OWNER_SPLIT_BUILDER_VIEW,
          //     'contractId': response.data['contract_id'],
          //   },
          // );
          Toast.successToast(message: 'Splits Activated.');
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      LoadingOverlay.of().hide();
      if (err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  Future<bool> deactivateSplits({required String contractId}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.splitsStatus}/${contractId}/deactivate',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          log('Deactivated data --------- ${jsonEncode(response.data)}');
          LoadingOverlay.of().hide();
          Toast.successToast(message: 'Splits Deactivated.'.tr);
          getSplitById(contractID: contractId);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      LoadingOverlay.of().hide();
      if (err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  Future<bool> archiveSplits({required String id}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.splitsStatus}/${id}/archive',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          LoadingOverlay.of().hide();
          Toast.successToast(message: 'Splits Archived.'.tr);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      LoadingOverlay.of().hide();
      if (err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  // Future<void> getSplitsDetails() async {
  //   try {
  //     isLoading.value = true;
  //     final response = await _apiServices.get(
  //       endPoint: '${ApiEndpoints.simpleSplit}/${splitsDetailsData.value.contractId}',
  //       header: authService.user.value.tenantId!,
  //     );
  //     if (response != null) {
  //       if (response.statusCode == 200) {
  //         var data = response.data['data'];
  //         isLoading.value = false;
  //         splitsDetailsData.value = SimpleSplit.fromJson(data);
  //         // splitsDetailModel.value = SplitsDetailModel.fromJson(data);
  //         Log.d('data Loading == ${response.data}');
  //       } else {
  //         Toast.errorToast(message: 'somethingWentWrong'.tr);
  //         isLoading.value = false;
  //       }
  //     }
  //   } on DioException catch (dioErr) {
  //     isLoading.value = false;
  //     if (dioErr.type == DioExceptionType.cancel) {
  //       return;
  //     }
  //     if (dioErr.response != null) {
  //       final data = dioErr.response!.data;
  //       Log.d('DATA - $data');
  //     } else {
  //       final data = dioErr.response!.data;
  //       Log.d('DATA - $data');
  //     }
  //     Log.e('dioErr.toString() ==== ${dioErr.toString()}');
  //   } catch (err) {
  //     isLoading.value = false;
  //     Log.e('dioErr.toString() ==== ${err.toString()}');
  //   }
  // }

  Rx<File>? img = File('').obs;

  Future<void> putImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    // final XFile? image = ;
    await picker.pickImage(source: source).then((image) async {
      if (image != null) {
        img ??= File(image.path).obs; // Initialize if null
        img!.value = File(image.path); // Safe to use !
        isLocalImage.value = true;

        Log.d('IMAGE : $img');
        Log.d('IS LOCAL IMAGE : ${isLocalImage.value}');
        update();
      } else {
        Log.d('No image selected.');
      }
    });
  }

  Future<void> uploadSplitImage({required String contractId}) async {
    try {
      isLoading.value = true;
      // isLoading.value = true;
      // final formData = dio.FormData.fromMap({
      //   'file': await dio.MultipartFile.fromFile(img!.value.path),
      // });

      final bytes = await io.File(img!.value.path).readAsBytesSync();

      String img64 = base64Encode(bytes);

      final response = await _apiServices.put(
        endPoint: '${ApiEndpoints.simpleSplit}/${contractId}/image/base64',
        reqData: {'base64_bytes': img64},
      ).then((value) {});
      if (response != null) {
        if (response.statusCode == 200) {
          isLoading.value = false;
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
          isLoading.value = false;
        }
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        isLoading.value = false;
      }
    } catch (error) {
      Toast.errorToast(message: 'Error while Uploading Image'.tr);
      isLoading.value = false;
      Log.e('Error while Uploading Image ---- $error');
    }
  }

  // void clearSplitInfo() {
  //   if (kDebugMode) {
  //     print('CLEAR SPLIT INFO -------');
  //   }
  //   titleController.value.text = splitsDetailsData.value.title ?? '';
  //   descriptionController.value.text = splitsDetailsData.value.description ?? '';
  //   isLocalImage.value = false;
  //   img!.value = File('');
  // }

  String getImageUrl({required String contractId}) {
    return 'https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${contractId}/image';
  }

  RxInt pageIndex = 1.obs;
  Rx<Transactions> splitPaymentList = Rx(Transactions());
  RxList<TransactionDetail> splitTransactionList = <TransactionDetail>[].obs;
  RxBool splitTransactionLoading = false.obs;

  Future<void> getSplitTransaction({String contractId = ''}) async {
    splitTransactionLoading.value = true;
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.transferPaymentData,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': pageIndex,
          'payment_source': 'contract',
          'payment_source_id': contractId,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data['data'];
          Transactions list = Transactions.fromJson(data);
          splitPaymentList.value = list;
          splitTransactionList.value = [...(splitPaymentList.value.transactions ?? [])];
          // log('Merged list --- ${jsonEncode(splitTransactionList)}');
          splitTransactionLoading.value = false;
        } else {
          splitTransactionLoading.value = false;
        }
      } else {
        splitTransactionLoading.value = false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
      splitTransactionLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('err.toString() ==== ${err.toString()}');
      splitTransactionLoading.value = false;
    } finally {
      splitTransactionLoading.value = false;
    }
  }

  Future<bool> getFundingSource({String fundingSourceId = ''}) async {
    isLoading.value = true;
    try {
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.fundingSource}/${fundingSourceId}',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          log('getFundingSource DATA :: ${data}');
          FundingSourceResponse.value = FundingSourceModel.fromJson(data);
          print('FundingSourceResponse :: ${FundingSourceResponse.value.fundingSource?.receivingAccountInfo?.accountNumber}');
        }
        isLoading.value = false;
        return true;
      } else {
        isLoading.value = false;
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      isLoading.value = false;
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('Error in getConnectedAccounts: ${err.toString()}');
      return false;
    }
  }

  Future<void> getSplitById({
    String contractID = '',
  }) async {
    try {
      isSplitDataLoading.value = true;
      log('Calling split get by id api');
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.getSplits}/${contractID.isNotEmpty ? contractID : contractId.value}',
        queryParameters: {
          'Expand': 'contact,portfolioitem',
          'group': 'Mozaic',
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          detailSplitModel.value = SimpleSplit();
          detailSplitModel.value = SimpleSplit.fromJson(data);
          detailSplitModel.refresh();
          log('Split get by id response ----- ${jsonEncode(detailSplitModel.value)}');
          isSplitDataLoading.value = false;
        } else {
          isSplitDataLoading.value = false;
        }
      } else {
        isSplitDataLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isSplitDataLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA ----- $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isSplitDataLoading.value = false;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }
}
