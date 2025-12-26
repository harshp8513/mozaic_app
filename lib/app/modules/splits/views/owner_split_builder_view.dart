import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/split_detail_controller.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:permission_handler/permission_handler.dart';

class OwnerSplitBuilderView extends StatefulWidget {
  final SimpleSplit? splitList;
  final bool isFromSelectSplit;

  OwnerSplitBuilderView({
    Key? key,
    this.splitList,
    this.isFromSelectSplit = false,
  }) : super(key: key);

  @override
  State<OwnerSplitBuilderView> createState() => _OwnerSplitBuilderViewState();
}

class _OwnerSplitBuilderViewState extends State<OwnerSplitBuilderView> {
  SplitDetailController _c = Get.put(SplitDetailController());
  Timer? tooltipTimer;
  final authService = Get.find<AuthenticationService>();
  final storage = Get.find<StorageService>();
  CreateSplitController createSplitCtr = Get.put(CreateSplitController());

  @override
  void initState() {
    super.initState();
    _c.getBearerToken();
    _c.detailSplitModel.value = widget.splitList ?? SimpleSplit();
    createSplitCtr.isFromSelectSplit.value = widget.isFromSelectSplit;
    _c.titleController.value.text = _c.detailSplitModel.value.title;
    _c.descriptionController.value.text = _c.detailSplitModel.value.description;
    FireBaseAnalytics.logEvent(page: 'OwnerSplitBuilderView');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _c.getSplitById(contractID: widget.splitList!.contractId);
      if (_c.detailSplitModel.value.incomes != null && _c.detailSplitModel.value.incomes!.isNotEmpty) {
        await _c.getFundingSource(fundingSourceId: _c.detailSplitModel.value.incomes![0].fundingSourceId);
      }
      await _c.getSplitTransaction(contractId: _c.detailSplitModel.value.contractId);
    });
  }

  void _showSplitInformationSheet({required String contractId}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) => GestureDetector(
        onTap: () {
          disposeKeyboard();
        },
        child: Obx(
          () => SplitInformationSheet(
            isLoading: _c.isDataUploaded.value,
            isLocalImage: _c.isLocalImage.value,
            bearerToken: _c.bearerToken,
            imageUrl: _c.isLocalImage.value ? _c.img!.value : _c.getImageUrl(contractId: _c.detailSplitModel.value.contractId),
            // titleController: _c.titleController.value,
            // descriptionController: _c.descriptionController.value,
            controllerTitle: _c.titleController.value,
            controllerDes: _c.descriptionController.value,
            onSave: (title, desc) async {
              if (title.isEmpty || desc.isEmpty) {
                return;
              }
              _c.isDataUploaded.value = true;

              await _c.editSplit(title: title, description: desc, contractId: _c.detailSplitModel.value.contractId).then((value) {
                _c.isDataUploaded.value = false;
                _c.isLocalImage.value = false;
                _c.isDataUploaded.value = false;
                _c.update();
              });
              // if (title.isEmpty || desc.isEmpty) {
              //   return;
              // }
              // _c.isDataUploaded.value = true;
              // await _c.updateSplitData(title: title, description: desc, splitId: _c.splitsDetailsData.value.contractId).then((value) async {
              //   Log.d('DATA TITLE CLASS -- ${_c.splitsDetailsData.value.title}');
              //   Log.d('DATA DESCRIPTION CLASS -- ${_c.splitsDetailsData.value.description}');
              //   Log.d('LOCAL IMAGE -- ${_c.isLocalImage.value}');
              //
              //   if (_c.isLocalImage.value == true) {
              //     Log.d('IMAGE UPDATE API CALLED');
              //     await _c.uploadSplitImage(contractId: contractId).then((value) {
              //       Navigator.pop(context);
              //       Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
              //       _c.isLocalImage.value = false;
              //       _c.isDataUploaded.value = false;
              //     }).onError((error, stacktrace) {
              //       Navigator.pop(context);
              //       Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
              //       _c.isDataUploaded.value = false;
              //     });
              //   } else {
              //     Navigator.pop(context);
              //     Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
              //     _c.isDataUploaded.value = false;
              //   }
              // }).onError((error, stacktrace) {
              //   Navigator.pop(context);
              //   _c.isDataUploaded.value = false;
              // });
              // _c.update();
            },
            onImageUpload: () {
              // Handle image upload
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return SimpleDialog(
                    children: [
                      Center(
                        child: Text(
                          'whereToChoose'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 15.0.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          imgSelectionOption(
                            optionIcon: Icons.camera_alt_rounded,
                            optionText: 'camera'.tr,
                            onTap: () async {
                              var status = await Permission.camera.status;
                              if (status.isDenied) {
                                Get.back();
                                await Permission.camera.request();
                                var status = await Permission.camera.status;
                                if (status.isGranted) {
                                  _c.putImage(ImageSource.camera);
                                }
                              } else if (status.isPermanentlyDenied) {
                                Get.back();
                              } else {
                                Get.back();
                                _c.putImage(ImageSource.camera);
                              }
                            },
                          ),
                          imgSelectionOption(
                            optionIcon: Icons.image_rounded,
                            optionText: 'photos'.tr,
                            onTap: () async {
                              Map<Permission, PermissionStatus> status = await [Permission.photos, Permission.storage].request();

                              if (status[Permission.photos]?.isDenied ?? false || status[Permission.storage]!.isDenied) {
                                Get.back();

                                if (status[Permission.photos]!.isGranted || status[Permission.storage]!.isGranted) {
                                  _c.putImage(ImageSource.gallery);
                                }
                              } else if (status[Permission.photos]?.isPermanentlyDenied ?? false || status[Permission.storage]!.isPermanentlyDenied) {
                                Get.back();
                              } else {
                                Get.back();
                                _c.putImage(ImageSource.gallery);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
            onCloseSheet: () {
              disposeKeyboard();
              Get.back();
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: Color(0xFF1D2335),
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (createSplitCtr.isFromSelectSplit.value) {
                Get.back();
              } else {
                Get.until((route) => route.settings.name == Routes.BOTTOM_NAV_BAR);
              }
            },
          ),
          title: Text(
            'splitsDetails'.tr,
            style: interTextStyle.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: Color(0xFF1D2335),
          elevation: 0,
          actions: [
            IconButton(
              icon: SvgPicture.asset(
                AppImages.trash,
                width: 24.w,
                height: 24.h,
                color: Color(0xFFFFFFFF),
              ),
              onPressed: () {},
            ),
            SizedBox(width: 8.w),
          ],
        ),
        body: SafeArea(
          child: Obx(
            () {
              log('OBX rebuilt - Loading state: ${_c.isSplitDataLoading.value}');
              return _c.isSplitDataLoading.value
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : _c.detailSplitModel.value.splitTiers == null
                      ? Center(child: Text('Data not available'))
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SplitDetailHeader(
                                title: _c.detailSplitModel.value.title,
                                createdDate:
                                    '${'createdOn'.tr} ${_c.detailSplitModel.value.createdAt != null ? DateFormat('dd MMM, yyyy').format(_c.detailSplitModel.value.createdAt!) : ''}',
                                imageUrl: 'https://api.dev.mozaic.io${ApiEndpoints.simpleSplit}/${_c.detailSplitModel.value.contractId}/image',
                                isActive: _c.detailSplitModel.value.isActive,
                                creatorImageUrl: '',
                                // Add creator's image URL here
                                editClick: () {
                                  _showSplitInformationSheet(contractId: _c.detailSplitModel.value.contractId);
                                },
                                showEdit: true,
                              ),
                              SizedBox(height: 20.h),
                              Container(
                                margin: EdgeInsets.symmetric(horizontal: 20.w),
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Color(0xFF2A334C),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: Color(0xFF82F4FB),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info,
                                      color: Color(0xFF82F4FB),
                                      size: 24.w,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        'payoutDescription'.tr,
                                        style: interTextStyle.copyWith(
                                          fontSize: 14.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20.h),
                              separatorLine(),
                              Obx(
                                () => splitDetailsOption(
                                  optionTitle: 'whatToSplit'.tr,
                                  optionToggleColor: Color(0xFFDDF88B),
                                  triggerIcon: createSplitCtr.isHowToSplitExpanded.value ? Icons.remove_rounded : Icons.add,
                                  onTap: () {
                                    createSplitCtr.isHowToSplitExpanded.value = !createSplitCtr.isHowToSplitExpanded.value;
                                  },
                                  editTap: () async {
                                    createSplitCtr.createSplitDynamicModel = jsonEncode(_c.detailSplitModel.value);
                                    storage.writeString(key: StorageKey.createSplitData, value: createSplitCtr.createSplitDynamicModel);
                                    String data = await storage.readString(StorageKey.createSplitData) ?? '';
                                    createSplitCtr.isEditMode.value = true;
                                    log('Stored data ----- ${data}');
                                    Get.toNamed(Routes.ADD_ASSET_SOURCE_VIEW, arguments: {
                                      'income': _c.detailSplitModel.value.incomes!.isNotEmpty ? _c.detailSplitModel.value.incomes![0] : null,
                                      'splitData': _c.detailSplitModel.value,
                                    })!
                                        .then((value) async {
                                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                                        if (createSplitCtr.isReturnAfterEdit.value) {
                                          await _c.getSplitById(contractID: widget.splitList!.contractId);
                                          createSplitCtr.isReturnAfterEdit.value = false;
                                        }
                                      });
                                    });
                                  },
                                  child: createSplitCtr.isHowToSplitExpanded.value
                                      ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            _c.detailSplitModel.value.incomes != null && _c.detailSplitModel.value.incomes!.isNotEmpty
                                                ? Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      // listTile(
                                                      //   leading: Container(
                                                      //     height: 42.h,
                                                      //     width: 42.h,
                                                      //     clipBehavior: Clip.antiAlias,
                                                      //     decoration: BoxDecoration(
                                                      //       color: Color(0xFF6154FD).withOpacity(0.2),
                                                      //       shape: BoxShape.circle,
                                                      //     ),
                                                      //     child: networkImage(
                                                      //         imageUrl:
                                                      //         'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'),
                                                      //   ),
                                                      //   title: Text(
                                                      //     _c.detailSplitModel.value.incomes![0].portfolioItems![0].parentPortfolioItemIds![0].title,
                                                      //     style: interTextStyle.copyWith(
                                                      //       fontSize: 18.sp,
                                                      //       fontWeight: FontWeight.w600,
                                                      //       color: Colors.white,
                                                      //     ),
                                                      //   ),
                                                      //   subTitle: Row(
                                                      //     children: [
                                                      //       Image.asset(
                                                      //         AppImages.icYoutube,
                                                      //         height: 18.0.h,
                                                      //       ),
                                                      //       SizedBox(width: 5.0),
                                                      //       Text(
                                                      //         'Youtube',
                                                      //         style: interTextStyle.copyWith(
                                                      //           fontSize: 14.sp,
                                                      //           color: Colors.white.withOpacity(0.7),
                                                      //         ),
                                                      //       ),
                                                      //     ],
                                                      //   ),
                                                      //   spaceTitleSubTitle: 0,
                                                      //   spaceLeadingTitle: 8.0,
                                                      // ),
                                                      // SizedBox(height: 10.0),
                                                      Text(
                                                        '${'addAssetsSource'.tr} (${_c.detailSplitModel.value.incomes![0].portfolioItems!.length})',
                                                        style: interTextStyle.copyWith(
                                                          fontSize: 18.0.sp,
                                                          fontWeight: FontWeight.w600,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      SizedBox(height: 8.0),
                                                      YoutubeChannelCard(
                                                        isVisibleSeeAll: false,
                                                        userDisplay: false,
                                                        videoThumbnails: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].thumbnailUrl),
                                                        videoTitles: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].title),
                                                        videoDurations: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].durationMilliseconds.toString().toMinutesAndSeconds()),
                                                        onTap: () {},
                                                      ),
                                                    ],
                                                  )
                                                : const SizedBox(),
                                            SizedBox(height: 20.0),
                                            _c.FundingSourceResponse.value.fundingSource != null
                                                ? Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        'fundingSource'.tr,
                                                        style: interTextStyle.copyWith(
                                                          fontSize: 18.sp,
                                                          fontWeight: FontWeight.w600,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      SizedBox(height: 8.0),
                                                      Container(
                                                        decoration: BoxDecoration(
                                                          color: Color(0xFF171725),
                                                          borderRadius: BorderRadius.circular(16.r),
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            Container(
                                                              padding: EdgeInsets.all(16.w),
                                                              decoration: BoxDecoration(
                                                                color: Color(0xFF2A334C),
                                                                borderRadius: BorderRadius.only(
                                                                  topLeft: Radius.circular(12.0),
                                                                  topRight: Radius.circular(12.0),
                                                                ),
                                                              ),
                                                              child: listTile(
                                                                leading: Container(
                                                                  height: 42.h,
                                                                  width: 42.h,
                                                                  clipBehavior: Clip.antiAlias,
                                                                  decoration: BoxDecoration(
                                                                    color: Color(0xFF6154FD).withOpacity(0.2),
                                                                    shape: BoxShape.circle,
                                                                  ),
                                                                  child: networkImage(imageUrl: AppImages.profileDefault),
                                                                ),
                                                                title: Text(
                                                                  '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'.substring(0, 4) + '*****' + '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'.substring(10, 14),
                                                                  style: interTextStyle.copyWith(
                                                                    fontSize: 18.sp,
                                                                    fontWeight: FontWeight.w600,
                                                                    color: Colors.white,
                                                                  ),
                                                                ),
                                                                subTitle: Text(
                                                                  '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountHolderName} | ${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.bankName}',
                                                                  style: interTextStyle.copyWith(
                                                                    fontSize: 14.sp,
                                                                    color: Colors.white.withOpacity(0.7),
                                                                  ),
                                                                ),
                                                                spaceTitleSubTitle: 0,
                                                                spaceLeadingTitle: 8.0,
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                    'splitFundingFromGoogleAdsense'.tr,
                                                                    style: interTextStyle.copyWith(
                                                                      fontSize: 15.sp,
                                                                      color: Colors.white.withOpacity(0.6),
                                                                    ),
                                                                  ),
                                                                  SizedBox(width: 8.w),
                                                                  Image.asset(
                                                                    AppImages.google_adsense_logo,
                                                                    width: 24.w,
                                                                    height: 24.w,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      SizedBox(height: 16.0),
                                                    ],
                                                  )
                                                : const SizedBox(),
                                          ],
                                        )
                                      : Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            _c.FundingSourceResponse.value.fundingSource != null
                                                ? Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        'Funding Source',
                                                        style: interTextStyle.copyWith(
                                                          fontSize: 18.sp,
                                                          fontWeight: FontWeight.w600,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      SizedBox(height: 8.0),
                                                      Container(
                                                        decoration: BoxDecoration(
                                                          color: Color(0xFF171725),
                                                          borderRadius: BorderRadius.circular(16.r),
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            Container(
                                                              padding: EdgeInsets.all(16.w),
                                                              decoration: BoxDecoration(
                                                                color: Color(0xFF2A334C),
                                                                borderRadius: BorderRadius.only(
                                                                  topLeft: Radius.circular(12.0),
                                                                  topRight: Radius.circular(12.0),
                                                                ),
                                                              ),
                                                              child: listTile(
                                                                leading: Container(
                                                                  height: 42.h,
                                                                  width: 42.h,
                                                                  clipBehavior: Clip.antiAlias,
                                                                  decoration: BoxDecoration(
                                                                    color: Color(0xFF6154FD).withOpacity(0.2),
                                                                    shape: BoxShape.circle,
                                                                  ),
                                                                  child: networkImage(imageUrl: AppImages.profileDefault),
                                                                ),
                                                                title: Text(
                                                                  // '314*****33',
                                                                  '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'.substring(0, 4) + '*****' + '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'.substring(10, 14),
                                                                  style: interTextStyle.copyWith(
                                                                    fontSize: 18.sp,
                                                                    fontWeight: FontWeight.w600,
                                                                    color: Colors.white,
                                                                  ),
                                                                ),
                                                                subTitle: Text(
                                                                  '${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountHolderName} | ${_c.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.bankName}',
                                                                  style: interTextStyle.copyWith(
                                                                    fontSize: 14.sp,
                                                                    color: Colors.white.withOpacity(0.7),
                                                                  ),
                                                                ),
                                                                spaceTitleSubTitle: 0,
                                                                spaceLeadingTitle: 8.0,
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                                                              child: Row(
                                                                children: [
                                                                  Text(
                                                                    'splitFundingFromGoogleAdsense'.tr,
                                                                    style: interTextStyle.copyWith(
                                                                      fontSize: 15.sp,
                                                                      color: Colors.white.withOpacity(0.6),
                                                                    ),
                                                                  ),
                                                                  SizedBox(width: 8.w),
                                                                  Image.asset(
                                                                    AppImages.google_adsense_logo,
                                                                    width: 24.w,
                                                                    height: 24.w,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      SizedBox(height: 16.0),
                                                    ],
                                                  )
                                                : const SizedBox(),
                                          ],
                                        ),
                                ),
                              ),
                              SizedBox(height: 15.0),
                              Obx(
                                () => splitDetailsOption(
                                  optionTitle: 'howToSplit'.tr,
                                  optionToggleColor: Color(0xFF82F4FB),
                                  triggerIcon: createSplitCtr.isWhatToSplitExpanded.value ? Icons.remove_rounded : Icons.add,
                                  onTap: () {
                                    createSplitCtr.isWhatToSplitExpanded.value = !createSplitCtr.isWhatToSplitExpanded.value;
                                  },
                                  editTap: () async {
                                    createSplitCtr.createSplitDynamicModel = jsonEncode(_c.detailSplitModel.value);
                                    storage.writeString(key: StorageKey.createSplitData, value: createSplitCtr.createSplitDynamicModel);
                                    String data = await storage.readString(StorageKey.createSplitData) ?? '';
                                    createSplitCtr.isEditMode.value = true;
                                    log('Stored data ----- ${data}');
                                    Get.toNamed(
                                      Routes.ADD_COLLABORATORS_VIEW,
                                      arguments: {
                                        'splitData': _c.detailSplitModel.value,
                                        'collaborators': _c.detailSplitModel.value.splitTiers!.isEmpty
                                            ? null
                                            : _c.detailSplitModel.value.splitTiers![0].descendents!.isEmpty
                                                ? null
                                                : _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents ?? null,
                                        'recoupable': _c.detailSplitModel.value.recoupables,
                                      },
                                    )!
                                        .then((value) async {
                                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                                        if (createSplitCtr.isReturnAfterEdit.value) {
                                          await _c.getSplitById(contractID: widget.splitList!.contractId);
                                          createSplitCtr.isReturnAfterEdit.value = false;
                                        }
                                      });
                                    });
                                  },
                                  child: createSplitCtr.isWhatToSplitExpanded.value
                                      ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            if (_c.detailSplitModel.value.splitTiers!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.isNotEmpty)
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${'splitAgreements'.tr} (${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length})',
                                                    style: interTextStyle.copyWith(
                                                      fontSize: 18.0.sp,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(height: 8.0),
                                                  Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFF2A334C),
                                                      borderRadius: BorderRadius.circular(12.r),
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        SizedBox(height: 24.0),
                                                        AspectRatio(
                                                          aspectRatio: 1.5,
                                                          child: PieChart(
                                                            PieChartData(
                                                                centerSpaceRadius: 60, // Donut effect
                                                                sectionsSpace: 0,
                                                                pieTouchData: PieTouchData(
                                                                  enabled: true,
                                                                  touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                                                    setState(() {
                                                                      if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                                                                        tooltipTimer?.cancel();

                                                                        // Start a timer to reset the touchedIndex after 2 seconds
                                                                        tooltipTimer = Timer(const Duration(seconds: 2), () {
                                                                          _c.touchedPieChartIndex = -1;
                                                                          _c.update();
                                                                        });
                                                                        return;
                                                                      }
                                                                      _c.touchedPieChartIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;

                                                                      tooltipTimer?.cancel();

                                                                      tooltipTimer = Timer(const Duration(seconds: 2), () {
                                                                        _c.touchedPieChartIndex = -1;
                                                                        _c.update();
                                                                      });
                                                                    });
                                                                  },
                                                                ),
                                                                sections: _c.showingSections(splitTire: _c.detailSplitModel.value.splitTiers![0].descendents![0])),
                                                          ),
                                                        ),
                                                        SizedBox(height: 16.h),
                                                        Divider(
                                                          color: Color(0xFF364670),
                                                          thickness: 1,
                                                        ),
                                                        SizedBox(height: 12.h),
                                                        RichText(
                                                          textAlign: TextAlign.center,
                                                          text: TextSpan(
                                                            style: interTextStyle.copyWith(
                                                              fontSize: 14.sp,
                                                              color: Colors.white.withOpacity(0.7),
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                            children: [
                                                              TextSpan(text: 'recoupmentOf'.tr),
                                                              TextSpan(
                                                                text: '\$3000 ',
                                                                style: TextStyle(
                                                                  fontWeight: FontWeight.w600,
                                                                  color: Colors.white,
                                                                ),
                                                              ),
                                                              TextSpan(
                                                                text: 'deductedSplitAgreementDescription'.tr,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        SizedBox(height: 20.h),
                                                        if (_c.detailSplitModel.value.splitTiers!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.isNotEmpty)
                                                          ListView.separated(
                                                            itemCount: _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length,
                                                            shrinkWrap: true,
                                                            physics: const NeverScrollableScrollPhysics(),
                                                            separatorBuilder: (context, index) => Padding(
                                                              padding: const EdgeInsets.symmetric(vertical: 12.0),
                                                              child: Divider(color: Color(0xFF364670)),
                                                            ),
                                                            itemBuilder: (context, index) {
                                                              return listTile(
                                                                leading: Container(
                                                                  decoration: BoxDecoration(
                                                                    shape: BoxShape.circle,
                                                                    border: Border.all(
                                                                      color: _c.colorList[index],
                                                                      width: 3
                                                                    )
                                                                  ),
                                                                  child: Container(
                                                                    height: 45.0.h,
                                                                    width: 45.0.w,
                                                                    decoration: BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                    ),
                                                                    clipBehavior: Clip.antiAlias,
                                                                    child: Container(
                                                                      height: 45.0.h,
                                                                      width: 45.0.w,
                                                                      child: networkImage(
                                                                        imageUrl: '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.userAccountId}?avatar-type=profile#',
                                                                        boxFit: BoxFit.cover,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                title: Text(
                                                                  _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.knownName ?? 'NaN',
                                                                  maxLines: 1,
                                                                  style: interTextStyle.copyWith(
                                                                    color: Colors.white,
                                                                    fontWeight: FontWeight.w600,
                                                                    fontSize: 16.0.sp,
                                                                    overflow: TextOverflow.ellipsis,
                                                                  ),
                                                                ),
                                                                subTitle: Text(
                                                                  _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.role ?? 'NaN',
                                                                  maxLines: 1,
                                                                  overflow: TextOverflow.ellipsis,
                                                                  style: interTextStyle.copyWith(
                                                                    color: AppColors.secondaryTextColor,
                                                                    fontWeight: FontWeight.w500,
                                                                    fontSize: 14.0.sp,
                                                                  ),
                                                                ),
                                                                trailing: Padding(
                                                                  padding: const EdgeInsets.only(left: 10.0),
                                                                  child: Text(
                                                                    '${(_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].rate * 100).toStringAsFixed(2)}%',
                                                                    maxLines: 1,
                                                                    overflow: TextOverflow.ellipsis,
                                                                    style: interTextStyle.copyWith(
                                                                      color: AppColors.whiteColor,
                                                                      fontWeight: FontWeight.w600,
                                                                      fontSize: 16.0.sp,
                                                                    ),
                                                                  ),
                                                                ),
                                                                spaceLeadingTitle: 8.0,
                                                                spaceTitleSubTitle: 4.0,
                                                              );
                                                            },
                                                          ),
                                                        SizedBox(height: 24.h),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 24.h),
                                                ],
                                              ),
                                            if (_c.detailSplitModel.value.recoupables!.isNotEmpty)
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${'recoupment'.tr} (${_c.detailSplitModel.value.recoupables!.length})',
                                                    style: interTextStyle.copyWith(
                                                      fontSize: 18.0.sp,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(height: 10.0),
                                                  Container(
                                                    padding: EdgeInsets.all(16.0),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFF2A334C),
                                                      borderRadius: BorderRadius.circular(12.r),
                                                    ),
                                                    child: ListView.separated(
                                                      itemCount: _c.detailSplitModel.value.recoupables!.length,
                                                      shrinkWrap: true,
                                                      physics: const NeverScrollableScrollPhysics(),
                                                      separatorBuilder: (context, index) => Padding(
                                                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                                                        child: Divider(color: Color(0xFF364670)),
                                                      ),
                                                      itemBuilder: (context, index) => Column(
                                                        children: [
                                                          listTile(
                                                            leading: Container(
                                                              height: 45.0.h,
                                                              width: 45.0.w,
                                                              decoration: BoxDecoration(
                                                                shape: BoxShape.circle,
                                                              ),
                                                              clipBehavior: Clip.antiAlias,
                                                              child: networkImage(
                                                                imageUrl: '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${_c.detailSplitModel.value.recoupables![index].to!.userAccountId}?avatar-type=profile#',
                                                                // imageUrl: _c.detailSplitModel.value.recoupables![0].to!['avatar_url'] ??
                                                                //     'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                                                                boxFit: BoxFit.cover,
                                                              ),
                                                            ),
                                                            title: Text(
                                                              _c.detailSplitModel.value.recoupables![index].to!.knownName ?? '',
                                                              maxLines: 1,
                                                              style: interTextStyle.copyWith(
                                                                color: Colors.white,
                                                                fontWeight: FontWeight.w600,
                                                                fontSize: 16.0.sp,
                                                                overflow: TextOverflow.ellipsis,
                                                              ),
                                                            ),
                                                            subTitle: Text(
                                                              _c.detailSplitModel.value.recoupables![index].to!.role ?? '',
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                              style: interTextStyle.copyWith(
                                                                color: AppColors.secondaryTextColor,
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 14.0.sp,
                                                              ),
                                                            ),
                                                            trailing: Padding(
                                                              padding: const EdgeInsets.only(left: 10.0),
                                                              child: Text(
                                                                '\$${_c.detailSplitModel.value.recoupables![index].amount}',
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: interTextStyle.copyWith(
                                                                  color: AppColors.whiteColor,
                                                                  fontWeight: FontWeight.w600,
                                                                  fontSize: 16.0.sp,
                                                                ),
                                                              ),
                                                            ),
                                                            spaceLeadingTitle: 8.0,
                                                            spaceTitleSubTitle: 4.0,
                                                          ),
                                                          SizedBox(height: 8.0),
                                                          Container(
                                                            padding: EdgeInsets.all(8.0),
                                                            decoration: BoxDecoration(
                                                              color: Colors.white.withOpacity(0.05),
                                                              borderRadius: BorderRadius.circular(8.0),
                                                            ),
                                                            child: Text(
                                                              '${'recoupmentOf'.tr} \$${_c.detailSplitModel.value.recoupables![index].amount} ${'at a take of'.tr} \$${_c.detailSplitModel.value.recoupables![index].maximumTake}% ${'untilPayBack'.tr}',
                                                              style: interTextStyle.copyWith(
                                                                color: AppColors.whiteColor,
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 14.0.sp,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height: 24.h),
                                                ],
                                              ),
                                          ],
                                        )
                                      : _c.detailSplitModel.value.splitTiers!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.isNotEmpty
                                          ? Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${'collaborators'.tr} (${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length})',
                                                  style: interTextStyle.copyWith(
                                                    fontSize: 18.0.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                SizedBox(height: 8.0),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFF171725),
                                                    borderRadius: BorderRadius.circular(16.r),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets.all(16.w),
                                                        decoration: BoxDecoration(
                                                          color: Color(0xFF2A334C),
                                                          borderRadius: BorderRadius.only(
                                                            topLeft: Radius.circular(12.0),
                                                            topRight: Radius.circular(12.0),
                                                          ),
                                                        ),
                                                        child: Container(
                                                          clipBehavior: Clip.antiAlias,
                                                          decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(8.0.w),
                                                          ),
                                                          child: Padding(
                                                            padding: const EdgeInsets.only(left: 10.0),
                                                            child:Row(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              children: [
                                                                if (_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length > 0)
                                                                  for (int i = 0; i < (_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length > 5 ? 5 : _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length); i++)
                                                                    Container(
                                                                      child: Align(
                                                                        widthFactor: 0.75,
                                                                        child: Container(
                                                                          height: 40.0,
                                                                          width: 40.0,
                                                                          decoration: BoxDecoration(
                                                                            shape: BoxShape.circle,
                                                                            border: Border.all(
                                                                              color: Color(0xFF2A334C),
                                                                              width: 2.0,
                                                                            ),
                                                                          ),
                                                                          child: networkImage(
                                                                            borderRadius: BorderRadius.circular(50),
                                                                            imageUrl: '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![i].to!.userAccountId}?avatar-type=profile#',
                                                                            // imageUrl: _c.detailSplitModel.value.splitTiers![0].descendents[0].descendents[i].to.userAccountId,
                                                                            boxFit: BoxFit.cover,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                if (_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length > 5)
                                                                  Row(
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    children: [
                                                                      Container(
                                                                        child: Align(
                                                                          widthFactor: 0.60,
                                                                          child: CircleAvatar(
                                                                            radius: 22.0.w,
                                                                            backgroundColor: Colors.black,
                                                                            child: CircleAvatar(
                                                                              backgroundColor: Colors.white,
                                                                              radius: 20.0.w,
                                                                              child: Center(
                                                                                child: Text(
                                                                                  '${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length - 5}+',
                                                                                  style: interTextStyle.copyWith(
                                                                                    fontSize: 14.sp,
                                                                                    fontWeight: FontWeight.w600,
                                                                                    height: 0.5,
                                                                                    color: const Color(0xFF171725),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      )
                                                                    ],
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                        child: RichText(
                                                          textAlign: TextAlign.start,
                                                          text: TextSpan(
                                                            style: interTextStyle.copyWith(
                                                              fontSize: 14.sp,
                                                              color: Colors.white.withOpacity(0.7),
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                            children: [
                                                              TextSpan(text: 'recoupmentOf'.tr),
                                                              TextSpan(
                                                                text: '\$3000 ',
                                                                style: TextStyle(
                                                                  fontWeight: FontWeight.w600,
                                                                  color: Colors.white,
                                                                ),
                                                              ),
                                                              TextSpan(
                                                                text: 'from'.tr + ' ${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.length} ' + 'collaborators'.tr,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 16.0),
                                              ],
                                            )
                                          : const SizedBox(),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                                  child: CustomButton(
                                    buttonLabel: '',
                                    borderSide: BorderSide.none,
                                    backgroundColor: AppColors.buttonColor,
                                    child: Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(left: 40.w, right: 40.w),
                                        child: Text(
                                          'publishSplit'.tr,
                                          maxLines: 1,
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                          style: interTextStyle.copyWith(
                                            fontSize: 18.0.sp,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textWhiteColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    onPressed: () {
                                      _c.activateSplits(id: _c.detailSplitModel.value.contractId);
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        );
            },
          ),
        ),
      ),
    );
  }
}
