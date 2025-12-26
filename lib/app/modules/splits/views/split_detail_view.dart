import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/splits/controllers/split_detail_controller.dart';
import 'package:mozaic/app/modules/splits/views/owner_split_builder_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/shimmer/payment_view_shimmer.dart';
import 'package:mozaic/flavors/build_config.dart';
import 'package:permission_handler/permission_handler.dart';

class SplitDetailView extends StatefulWidget {
  final String fromWhere;
  final String contractID;

  SplitDetailView({
    Key? key,
    this.fromWhere = '',
    this.contractID = '',
  }) : super(key: key);

  @override
  State<SplitDetailView> createState() => _SplitDetailViewState();
}

class _SplitDetailViewState extends State<SplitDetailView> with SingleTickerProviderStateMixin {
  SplitDetailController _c = Get.put(SplitDetailController());
  Timer? tooltipTimer;
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    super.initState();
    _c.isDataLoading.value = true;
    _c.getBearerToken();
    FireBaseAnalytics.logEvent(page: 'SplitDetailView');
    _c.fromWhere.value = widget.fromWhere;
    _c.contractId.value = _c.detailSplitModel.value.contractId ?? '';
    _c.titleController.value.text = _c.detailSplitModel.value.title;
    _c.descriptionController.value.text = _c.detailSplitModel.value.description;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _c.getSplitById(contractID: widget.contractID);
      if (_c.detailSplitModel.value.incomes != null && _c.detailSplitModel.value.incomes!.isNotEmpty) {
        await _c.getFundingSource(fundingSourceId: _c.detailSplitModel.value.incomes![0].fundingSourceId);
      }
      await _c.getSplitTransaction(contractId: _c.detailSplitModel.value.contractId);
    });

    _c.isDataLoading.value = false;
  }

  String checkTransactionType(TransactionDetail transactionDetail) {
    return authService.user.value.tenantId == null || authService.user.value.tenantId!.isEmpty
        ? '+'
        : transactionDetail.to!.userId == null && transactionDetail.from!.userId == authService.user.value.tenantId!
            ? '-'
            : transactionDetail.to!.userId == authService.user.value.tenantId!
                ? '+'
                : '-';
  }

  String getTransactionProfile(TransactionDetail transactionDetail) {
    String status = checkTransactionType(transactionDetail);
    if (status == '-') {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.to!.userAccountId!}'
          '?avatar-type=profile#';
    } else {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.from!.userAccountId!}'
          '?avatar-type=profile#';
    }
  }

  void _showActionBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => SplitActionBottomSheet(
        onSplitInformation: () {
          // _c.clearSplitInfo();
          _showSplitInformationSheet();
        },
        onSplitConfiguration: () {
          Get.to(
            () => OwnerSplitBuilderView(
              isFromSelectSplit: true,
              splitList: _c.detailSplitModel.value,
            ),
          );
          // showModalBottomSheet(
          //   context: context,
          //   backgroundColor: Colors.transparent,
          //   isScrollControlled: true,
          //   builder: (context) => SelectedAssetsBottomSheet(
          //     selectedAssets: _c.selectedAssets,
          //     onManageAsset: () {
          //       // Handle manage asset action
          //       Navigator.pop(context);
          //     },
          //   ),
          // );
        },
        onArchiveSplit: () async {
          alertDialog(
            title: 'archiveSplit'.tr,
            subTitle: 'doYouWantToArchiveThisSplit'.tr,
            onConfirm: () async {
              Get.back();
              await _c.archiveSplits(id: _c.detailSplitModel.value.contractId ?? '').then((value) {});
              // await _c.archiveSplits(id: _c.detailSplitModel.value.id ?? '').then((value) {});
            },
          );
        },
        onDeactivateSplit: () async {
          alertDialog(
            title: 'deactivateSplit'.tr,
            subTitle: 'doYouWantToDeactivateThisSplit'.tr,
            onConfirm: () async {
              Get.back();
              await _c.deactivateSplits(contractId: _c.detailSplitModel.value.contractId).then((value) {});
            },
          );
        },
      ),
    );
  }

  void _showSplitInformationSheet() {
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
            imageUrl: _c.isLocalImage.value
                ? _c.img!.value
                : _c.detailSplitModel.value.avatar!.isEmpty
                    ? AppImages.splitDefaultImage
                    : _c.detailSplitModel.value.avatar![0].medium,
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

              // await _c.updateSplitData(title: title, description: desc, contractId: _c.splitsDetailsData.value.contractId).then((value) async {
              //   Navigator.pop(context);
              //   _c.isLocalImage.value = false;
              //   _c.isDataUploaded.value = false;
              //   _c.splitsDetailsData.value = _c.splitResponseModel!;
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
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) => DeleteConfirmationDialog(
        onConfirm: () {
          // Handle delete action
        },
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
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (_c.fromWhere.value == Routes.COLLABS_VIEW) {
                _c.fromWhere.value = '';
                Get.back();
              } else if (_c.fromWhere.value == Routes.OWNER_SPLIT_BUILDER_VIEW) {
                _c.fromWhere.value = '';
                Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
              } else {
                _c.fromWhere.value = '';
                Get.back();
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
          backgroundColor: AppColors.surfaceBackground,
          elevation: 0,
          actions: [
            Obx(
              () => _c.isDataLoading.value
                  ? const SizedBox()
                  : IconButton(
                      icon: Icon(Icons.more_horiz, color: Colors.white),
                      onPressed: _showActionBottomSheet,
                    ),
            ),
            SizedBox(width: 8.w),
          ],
        ),
        body: SafeArea(
          child: Obx(
            () => _c.isDataLoading.value || _c.isSplitDataLoading.value
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        splitBalanceBox(
                          onTap: () {
                            // Get.to(() => TrackEarningsView());
                          },
                          title: 'yourEarnings'.tr,
                          subTitle: 'yourEarnings'.tr,
                          splitBalance: 0.00,
                          yourEarnings: 0.00,
                          btnTitle: 'trackEarnings'.tr,
                        ),
                        SizedBox(height: 20.h),
                        Obx(
                          () => SplitDetailHeader(
                            bearerToken: _c.bearerToken,
                            title: _c.detailSplitModel.value.title.isEmpty ? 'simpleTest'.tr : _c.detailSplitModel.value.title,
                            createdDate: _c.detailSplitModel.value.startDate == null ? 'Created on'.tr : '${'Created on'.tr} ${DateFormat('yMMMMd').format(_c.detailSplitModel.value.startDate!)}',
                            imageUrl: _c.getImageUrl(contractId: _c.detailSplitModel.value.contractId),
                            isActive: _c.detailSplitModel.value.isActive ?? false,
                            activatedAt: _c.detailSplitModel.value.startDate,
                            creatorImageUrl: '',
                          ),
                        ),
                        SizedBox(height: 20.h),
                        separatorLine(),

                        // Assets Source Section
                        _c.detailSplitModel.value.incomes != null ? _c.detailSplitModel.value.incomes![0].portfolioItems!.isNotEmpty
                            ? Column(
                                children: [
                                  SectionHeader(
                                    title: 'assetsSource'.tr + '(${_c.detailSplitModel.value.incomes![0].portfolioItems!.length})',
                                    buttonTitle: 'seeAll'.tr,
                                    showEdit: false,
                                    onTap: () {
                                      showModalBottomSheet(
                                        context: context,
                                        backgroundColor: Colors.transparent,
                                        isScrollControlled: true,
                                        builder: (context) => SelectedAssetsBottomSheet(
                                          selectedAssets: _c.detailSplitModel.value.incomes![0].portfolioItems!,
                                          onManageAsset: () {
                                            // Handle manage asset action
                                            Navigator.pop(context);
                                          },
                                        ),
                                      );
                                    },
                                    onEditTap: () {},
                                  ),
                                  SizedBox(height: 12.h),
                                  Container(
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                    ),
                                    child: YoutubeChannelCard(
                                      isVisibleSeeAll: false,
                                      channelName: _c.detailSplitModel.value.incomes![0].portfolioItems![0].parentPortfolioItemIds![0].title,
                                      profileImage: '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${_c.detailSplitModel.value.incomes![0].portfolioItems![0].accountId}?avatar-type=profile',
                                      videoThumbnails: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].thumbnailUrl),
                                      videoTitles: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].title),
                                      videoDurations: List.generate(_c.detailSplitModel.value.incomes![0].portfolioItems!.length, (index) => _c.detailSplitModel.value.incomes![0].portfolioItems![index].durationMilliseconds.toString().toMinutesAndSeconds()),
                                      onTap: () {
                                        // Handle tap event
                                      },
                                      bottomSpaceOfChannelName: true,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                ],
                              )
                            : const SizedBox() : const SizedBox(),

                        // Funding Source Section
                        // SectionHeader(
                        //   title: 'fundingSource'.tr,
                        //   buttonTitle: 'seeAll'.tr,
                        //   showEditTitle: true,
                        //   showEdit: false,
                        // ),
                        // SizedBox(height: 12.h),
                        // Container(
                        //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                        //   decoration: BoxDecoration(
                        //     color: Color(0xFF171725),
                        //     borderRadius: BorderRadius.circular(16.r),
                        //     border: Border.all(
                        //       color: Colors.white.withOpacity(0.1),
                        //       width: 1,
                        //     ),
                        //   ),
                        //   child: Column(
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     children: [
                        //       Container(
                        //         padding: EdgeInsets.all(16.w),
                        //         decoration: BoxDecoration(
                        //           color: Color(0xFF2A334C),
                        //           borderRadius: BorderRadius.only(
                        //             topLeft: Radius.circular(12.0),
                        //             topRight: Radius.circular(12.0),
                        //           ),
                        //           border: Border.all(
                        //             color: Colors.white.withOpacity(0.05),
                        //             width: 1,
                        //           ),
                        //         ),
                        //         child: Row(
                        //           children: [
                        //             Container(
                        //               height: 42.h,
                        //               width: 42.h,
                        //               clipBehavior: Clip.antiAlias,
                        //               decoration: BoxDecoration(
                        //                 color: Color(0xFF6154FD).withOpacity(0.2),
                        //                 shape: BoxShape.circle,
                        //               ),
                        //               child: networkImage(imageUrl: AppImages.profileDefault),
                        //             ),
                        //             SizedBox(width: 12.w),
                        //             Column(
                        //               crossAxisAlignment: CrossAxisAlignment.start,
                        //               children: [
                        //                 Text(
                        //                   '314*****33',
                        //                   style: interTextStyle.copyWith(
                        //                     fontSize: 18.sp,
                        //                     fontWeight: FontWeight.w600,
                        //                     color: Colors.white,
                        //                   ),
                        //                 ),
                        //                 Text(
                        //                   'Oliver Nathalie | Mosaic Virtual',
                        //                   style: interTextStyle.copyWith(
                        //                     fontSize: 14.sp,
                        //                     color: Colors.white.withOpacity(0.7),
                        //                   ),
                        //                 ),
                        //               ],
                        //             ),
                        //           ],
                        //         ),
                        //       ),
                        //       Padding(
                        //         padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        //         child: Row(
                        //           children: [
                        //             Text(
                        //               'Split Funding from Google Adsense',
                        //               style: interTextStyle.copyWith(
                        //                 fontSize: 14.sp,
                        //                 color: Colors.white.withOpacity(0.6),
                        //               ),
                        //             ),
                        //             SizedBox(width: 8.w),
                        //             Image.asset(
                        //               AppImages.google_adsense_logo,
                        //               width: 20.w,
                        //               height: 20.w,
                        //             ),
                        //           ],
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        // SizedBox(height: 24.h),

                        // Split Agreement Section
                        if (_c.detailSplitModel.value.splitTiers != null && _c.detailSplitModel.value.splitTiers!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents!.isNotEmpty && _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(
                                title: 'splitAgreements'.tr,
                                onTap: () {
                                  // Get.toNamed(Routes.SPLIT_AGREEMENTS_VIEW);
                                },
                                showEdit: false,
                                buttonTitle: ''.tr,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(vertical: 16.0.h),
                                margin: EdgeInsets.symmetric(horizontal: 20.w),
                                decoration: BoxDecoration(
                                  color: Color(0xFF2A334C),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Container(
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
                                              sections: _c.showingSections(
                                                splitTire: _c.detailSplitModel.value.splitTiers![0].descendents![0],
                                              )),
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      Divider(
                                        color: Color(0xFF364670),
                                        thickness: 1,
                                      ),
                                      // SizedBox(height: 12.h),
                                      // RichText(
                                      //   textAlign: TextAlign.center,
                                      //   text: TextSpan(
                                      //     style: interTextStyle.copyWith(
                                      //       fontSize: 14.sp,
                                      //       color: Colors.white.withOpacity(0.7),
                                      //       fontWeight: FontWeight.w500,
                                      //     ),
                                      //     children: [
                                      //       TextSpan(text: 'Recoupment of '),
                                      //       TextSpan(
                                      //         text: '\$3000',
                                      //         style: TextStyle(
                                      //           fontWeight: FontWeight.w600,
                                      //           color: Colors.white,
                                      //         ),
                                      //       ),
                                      //       TextSpan(
                                      //         text: ' will be deducted before applying the split agreement',
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                      SizedBox(height: 20.h),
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
                                                child: networkImage(
                                                  imageUrl: '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${_c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.userAccountId}?avatar-type=profile#',
                                                  boxFit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            title: Text(
                                              _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.knownName,
                                              maxLines: 1,
                                              style: interTextStyle.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 16.0.sp,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            subTitle: Text(
                                              _c.detailSplitModel.value.splitTiers![0].descendents![0].descendents![index].to!.role,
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
                              ),
                            ],
                          ),

                        // Split Agreement Section
                        // SectionHeader(
                        //   title: 'splitAgreements'.tr,
                        //   onTap: () {
                        //     Get.toNamed(Routes.SPLIT_AGREEMENTS_VIEW);
                        //   },
                        //   showEdit: false,
                        //   buttonTitle: 'viewDetails'.tr,
                        // ),
                        // SizedBox(height: 12.h),
                        // Container(
                        //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                        //   child: Row(
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     mainAxisAlignment: MainAxisAlignment.start,
                        //     // spacing: 8.w,
                        //     children: _c.splitAgreements
                        //         .map(
                        //           (data) => SplitProfileTile(
                        //             imageUrl: data['imageUrl'],
                        //             name: data['name'],
                        //             percentage: data['percentage'],
                        //             showCrown: data['showCrown'],
                        //           ),
                        //         )
                        //         .toList(),
                        //   ),
                        // ),
                        // SizedBox(height: 24.h),

                        // Recoupment Section
                        if (_c.detailSplitModel.value.recoupables != null && _c.detailSplitModel.value.recoupables!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 24.0),
                              SectionHeader(
                                title: 'recoupment'.tr,
                                onTap: () {
                                  // Get.to(() => SplitRecoupmentView());
                                },
                                showEdit: false,
                                buttonTitle: ''.tr,
                              ),
                              ListView.builder(
                                itemCount: _c.detailSplitModel.value.recoupables!.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return Container(
                                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                                    margin: EdgeInsets.only(bottom: 10.0, right: 20.0, left: 20.0),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF2A334C),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                              boxFit: BoxFit.cover,
                                            ),
                                          ),
                                          title: Text(
                                            _c.detailSplitModel.value.recoupables![index].to!.knownName,
                                            maxLines: 1,
                                            style: interTextStyle.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16.0.sp,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          subTitle: Text(
                                            _c.detailSplitModel.value.recoupables![index].to!.role,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: interTextStyle.copyWith(
                                              color: AppColors.secondaryTextColor,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14.0.sp,
                                            ),
                                          ),
                                          trailing: Padding(
                                            padding: EdgeInsets.only(left: 16.0),
                                            child: Text(
                                              '\$${_c.detailSplitModel.value.recoupables![index].amount}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: interTextStyle.copyWith(
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 18.0.sp,
                                              ),
                                            ),
                                          ),
                                          spaceLeadingTitle: 8.0,
                                          spaceTitleSubTitle: 4.0,
                                        ),
                                        SizedBox(height: 8.h),
                                        Divider(
                                          color: Colors.white.withOpacity(0.1),
                                          thickness: 1,
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          'Recoupment of \$${_c.detailSplitModel.value.recoupables![index].amount} at a take of % until paid back.',
                                          maxLines: 2,
                                          textAlign: TextAlign.start,
                                          style: interTextStyle.copyWith(
                                            fontSize: 14.0.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10.0),
                                          child: LinearProgressIndicator(
                                            value: _c.detailSplitModel.value.recoupables![index].amount / 100,
                                            backgroundColor: const Color(0xFF343949).withOpacity(1),
                                            valueColor: _c.detailSplitModel.value.recoupables![index].amount / 100 < 1.0 ? AlwaysStoppedAnimation<Color>(const Color(0xFFFFCA63).withOpacity(1)) : AlwaysStoppedAnimation<Color>(const Color(0xFF42CA7B).withOpacity(1)),
                                            minHeight: 8,
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Text(
                                          'paymentProgress'.tr,
                                          maxLines: 1,
                                          style: interTextStyle.copyWith(
                                            fontSize: 14.0.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              // Container(
                              //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                              //   child: Container(
                              //     child: Column(
                              //       children: _c.recoupmentData
                              //           .map((data) =>
                              //       recoupmentBox(
                              //         image: data['image'],
                              //         userName: data['userName'],
                              //         part: data['part'],
                              //         designation: data['designation'],
                              //         details: data['details'],
                              //         onTap: () {},
                              //         showProgress: true,
                              //         progressDetails: data['progressDetails'],
                              //         recoupedTotalPercentage: data['recoupedTotalPercentage'],
                              //       )
                              //       )
                              //           .toList(),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),

                        // Transaction view
                        Container(
                          color: Colors.transparent,
                          child: Padding(
                            padding: EdgeInsets.only(left: 20.w, right: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'recentTransactions'.tr,
                                  style: interTextStyle.copyWith(
                                    fontSize: 18.0.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                _c.splitTransactionList.length > 3
                                    ? TextButton(
                                        onPressed: () {
                                          Get.toNamed('/transaction-history-view');
                                        },
                                        child: Text(
                                          'seeAll'.tr,
                                          style: interTextStyle.copyWith(
                                            fontSize: 16.0.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFC3B8FA),
                                            decoration: TextDecoration.underline,
                                            decorationColor: Color(0xFFC3B8FA),
                                            height: 1.0,
                                          ),
                                        ),
                                      )
                                    : SizedBox(
                                        height: 50.0.h,
                                      ),
                              ],
                            ),
                          ),
                        ),
                        Obx(
                          () => _c.splitTransactionLoading.value
                              ? SizedBox(
                                  height: 300.0.h,
                                  child: PaymentViewShimmer(),
                                )
                              : Padding(
                                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 10.h),
                                  child: _c.splitTransactionList.isEmpty
                                      ? SizedBox(
                                          height: 100.h,
                                          child: Center(
                                            child: Text(
                                              'noTransactionFound'.tr,
                                              style: interTextStyle.copyWith(
                                                color: Colors.white,
                                                fontSize: 16.0.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ))
                                      : // Projects / Splits / Simple Contract
                                      Container(
                                          color: Colors.transparent,
                                          child: ListView.builder(
                                            itemCount: _c.splitTransactionList.length > 3 ? 3 : _c.splitTransactionList.length,
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              TransactionDetail userTransaction = _c.splitTransactionList[index];
                                              return transactionBox(
                                                image: getTransactionProfile(userTransaction),
                                                userName: userTransaction.direction == 'transfer'
                                                    ? 'balanceTransfer'.tr
                                                    : userTransaction.direction == 'payout' && userTransaction.status == 'PayoutFailed'
                                                        ? getCardNumForTransaction(userTransaction)
                                                        : userTransaction.object == 'payment-transfer'
                                                            ? getCardNumForTransaction(userTransaction)
                                                            : getUserNameForTransaction(userTransaction),
                                                transactionType: checkTransactionType(userTransaction),
                                                quantity: userTransaction.amount!.formattedQuantity!,
                                                transactionDate: userTransaction.transactionDate!,
                                                status: userTransaction.paymentDisplayStatus!,
                                                memo: userTransaction.memo ?? '',
                                                isTransferred: userTransaction.direction == 'transfer'
                                                    ? true
                                                    : userTransaction.direction == 'payout' && userTransaction.status == 'PayoutFailed'
                                                        ? true
                                                        : userTransaction.object == 'payment-transfer'
                                                            ? true
                                                            : false,
                                                onTap: () {
                                                  _c.setSelectedTransactionIndex(index);
                                                  Get.toNamed(
                                                    Routes.TRANSACTION_DETAIL_VIEW,
                                                    arguments: [userTransaction],
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                        )),
                        ),

                        // Publish Splits BTN
                        // Center(
                        //   child: Container(
                        //     margin: EdgeInsets.symmetric(horizontal: 20.w),
                        //     child: CustomButton(
                        //       buttonLabel: '',
                        //       borderSide: BorderSide.none,
                        //       backgroundColor: AppColors.buttonColor,
                        //       child: Center(
                        //         child:Text(
                        //             'publishSplit'.tr,
                        //             maxLines: 1,
                        //             textAlign: TextAlign.center,
                        //             overflow: TextOverflow.ellipsis,
                        //             style: interTextStyle.copyWith(
                        //               fontSize: 16.0.sp,
                        //               fontWeight: FontWeight.w700,
                        //               color: AppColors.textWhiteColor,
                        //             ),
                        //         ),
                        //       ),
                        //       onPressed: () async {
                        //         Get.toNamed(Routes.OWNER_SPLIT_BUILDER_VIEW);
                        //       },
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(height: 20.h),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  String getCardNumForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    String paymentMethod = '';

    paymentMethod = transactionDetail.paymentProcessingDetail!.paymentMethod! == 'bank_account' ? 'bankAccount'.tr : transactionDetail.paymentProcessingDetail!.paymentMethod!;
    userName = paymentMethod + ' ****' + transactionDetail.paymentProcessingDetail!.last4Digits!;

    return userName;
  }

  String getUserNameForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    if (_c.authService.user.value.tenantId == null || _c.authService.user.value.tenantId!.isEmpty) {
      userName = transactionDetail.from!.name!;
    } else if (transactionDetail.to!.userId == null && transactionDetail.from!.userId == _c.authService.user.value.tenantId!) {
      userName = transactionDetail.to!.name!;
    } else if (transactionDetail.to!.userId == _c.authService.user.value.tenantId!) {
      userName = transactionDetail.from!.name!;
    } else {
      userName = transactionDetail.to!.name!;
    }
    return userName;
  }
}
