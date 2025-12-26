import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/split/add_funding_source/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/splits_builder_controller/splits_builder_controller.dart';
import 'package:mozaic/app/modules/split/splits_builder/views/add_assets_source/select_assets/widget/select_assets_tabs.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class SelectAssetsView extends StatefulWidget {
  const SelectAssetsView({super.key});

  @override
  State<SelectAssetsView> createState() => _SelectAssetsViewState();
}

class _SelectAssetsViewState extends State<SelectAssetsView> with SingleTickerProviderStateMixin {
  final splitBuilderController = Get.put(SplitsBuilderController());

  @override
  void initState() {
    super.initState();
    // splitBuilderController.getPortfolioItems();
    FireBaseAnalytics.logEvent(page: 'SelectAssetsView');
    splitBuilderController.tabController = TabController(length: splitBuilderController.tabList.length, vsync: this);
    splitBuilderController.selectedDateFilter.value = splitBuilderController.dateFilter[0];
    splitBuilderController.selectedCountFilter.value = splitBuilderController.countFilter[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'selectPortfolioItems'.tr,
          style: TextStyle(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(
            CupertinoIcons.arrow_left,
          ),
        ),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: NestedScrollView(
              headerSliverBuilder: (context, bool) {
                return <Widget>[
                  SliverAppBar(
                    titleSpacing: 0,
                    automaticallyImplyLeading: false,
                    toolbarHeight: 140.h,
                    flexibleSpace: FlexibleSpaceBar(collapseMode: CollapseMode.parallax),
                    floating: false,
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Padding(
                        //   padding: EdgeInsets.symmetric(vertical: 12),
                        //   child: listTile(
                        //     title: Text(
                        //       'Not Olivia Musics?',
                        //       style: interTextStyle.copyWith(
                        //           fontWeight: FontWeight.w500,
                        //           fontSize: 16.0.sp,
                        //           color: AppColors.whiteColor),
                        //     ),
                        //     subTitle: Text(
                        //       'Switch Channels',
                        //       style: interTextStyle.copyWith(
                        //         fontWeight: FontWeight.w600,
                        //         fontSize: 14.0.sp,
                        //         color: AppColors.lightPurpleColor,
                        //       ),
                        //     ),
                        //     trailing: ClipRRect(
                        //       borderRadius: BorderRadius.circular(50.0),
                        //       child: networkImage(
                        //         imageUrl:
                        //             'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                        //         height: 40.0.h,
                        //         width: 40.0.w,
                        //       ),
                        //     ),
                        //     spaceLeadingTitle: 0,
                        //     spaceTitleSubTitle: 4.0,
                        //   ),
                        // ),
                        // Divider(
                        //   color: AppColors.whiteColor.withOpacity(0.05),
                        //   thickness: 2,
                        // ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: listTile(
                            title: Text(
                              'yourVideos'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.whiteColor,
                              ),
                            ),
                            subTitle: Text(
                              'selectTheAssets'.tr,
                              style: interTextStyle.copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 16.sp,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                            trailing: Obx(
                              () => Container(
                                height: 40.h,
                                width: 40.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  color: AppColors.buttonColor,
                                  gradient: RadialGradient(
                                    colors: [AppColors.whiteColor, AppColors.buttonColor],
                                    center: Alignment.topLeft,
                                    stops: <double>[0.01, 1.0],
                                    radius: 0.8,
                                    focal: Alignment.topLeft,
                                  ),
                                ),
                                child: Text(
                                  splitBuilderController.selectedId.length.toString(),
                                  style: interTextStyle.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            spaceLeadingTitle: 0,
                            spaceTitleSubTitle: 4.0,
                          ),
                        ),
                        SizedBox(height: 10.0),
                        listTile(
                          title: CustomTextFormField(
                            controller: splitBuilderController.searchController.value,
                            labelText: 'search'.tr,
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              size: 20,
                            ),
                            contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
                            errorBorder: errorBorder,
                            focusedErrorBorder: focusedErrorBorder,
                            onChanged: (value) {
                              splitBuilderController.filterPortfolioItems();
                            },
                          ),
                          trailing: Padding(
                            padding: EdgeInsets.only(left: 16.0.w),
                            child: GestureDetector(
                              onTap: () {
                                filterBottomSheet();
                              },
                              child: ImageIcon(
                                AssetImage(AppImages.filterPng),
                                size: 20.h,
                              ),
                            ),
                          ),
                          spaceTitleSubTitle: 0,
                          spaceLeadingTitle: 0,
                        ),
                      ],
                    ),
                  ),
                ];
              },
              body: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TabBar(
                        controller: splitBuilderController.tabController,
                        tabs: splitBuilderController.tabList,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.0.sp,
                          color: AppColors.secondaryTextColor,
                        ),
                        labelPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        tabAlignment: TabAlignment.start,
                        isScrollable: true,
                        labelColor: AppColors.whiteColor,
                        indicatorColor: AppColors.buttonColor,
                        dividerColor: AppColors.dividerColor,
                      ),
                      Obx(() => Expanded(
                            child: TabBarView(
                              controller: splitBuilderController.tabController,
                              children: [
                                allTab(splitBuilderController),
                                videosTab(splitBuilderController),
                                shortsTab(splitBuilderController),
                                liveStreamsTab(splitBuilderController),
                              ],
                            ),
                          )),
                      SizedBox(height: 70.0.h),
                    ],
                  ),
                  Obx(() => Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 20.0),
                          color: AppColors.surfaceBackground,
                          child: CustomButton(
                            onPressed: () {
                              // fundingSourceBottomSheet();
                              // Get.toNamed(Routes.ADD_FUNDING_SOURCE_VIEW);
                              if (splitBuilderController.selectedId.length > 0) {

                                splitBuilderController.updateSplit().then((value) {
                                  // Get.toNamed(Routes.ADD_FUNDING_SOURCE_VIEW);
                                  // Get.toNamed(Routes.LINK_GOOGLE_SENSE_ACCOUNT_VIEW);
                                });
                              }
                            },
                            buttonLabel: '',
                            // borderSide: const BorderSide(width: 0),
                            borderSide: BorderSide(
                                color: splitBuilderController.selectedId.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor),
                            backgroundColor: splitBuilderController.selectedId.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor,
                            elevation: 0,
                            child: Text(
                              'saveAndContinue'.tr,
                              style: interTextStyle.copyWith(
                                color: splitBuilderController.selectedId.length > 0 ? AppColors.whiteColor : AppColors.disableFontColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16.0.sp,
                              ),
                            ),
                          ),
                        ),
                      )),
                ],
              ),
            ),
          ),

          // Add loading overlay for initial loading
          Obx(() => splitBuilderController.isLoading.value
              ? Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.buttonColor,
                    ),
                  ),
                )
              : SizedBox.shrink()),
        ],
      ),
    );
  }

  fundingSourceBottomSheet() {
    return Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: GestureDetector(
          onTap: () => disposeKeyboard(),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            decoration: BoxDecoration(
              color: Color(0xFF1D2335),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.0.h),
                  Center(
                    child: Container(
                      height: 5.0.h,
                      width: 40.0.w,
                      decoration: BoxDecoration(
                        color: Color(0xFFD0D5DD).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'addFundingSource'.tr,
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 20.0.sp,
                          color: AppColors.whiteColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.back();
                        },
                        child: Icon(
                          Icons.close_rounded,
                          size: 24.0,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.0.h),
                  Text(
                    'whereDoYouWantToReceivePayment'.tr,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 18.0.sp,
                      color: AppColors.whiteColor,
                    ),
                  ),
                  SizedBox(height: 8.0.h),
                  Text(
                    'mozaicVirtualAccountCreatedForYou'.tr,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 16.0.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Container(
                    padding: EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFF364670)),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: listTile(
                        leading: Container(),
                        title: Text(
                          'youtube'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.0.sp,
                          ),
                        ),
                        trailing: Icon(Icons.keyboard_arrow_down_rounded),
                        spaceTitleSubTitle: 0,
                        spaceLeadingTitle: 10.0),
                  ),
                  SizedBox(height: 16.0.h),
                  Row(
                    children: [
                      Expanded(child: Divider()),
                      SizedBox(width: 6.0.w),
                      Text(
                        'virtualAccount'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                      SizedBox(width: 6.0.w),
                      Expanded(child: Divider()),
                    ],
                  ),
                  SizedBox(height: 16.0.h),
                  Column(
                    children: [
                      addCustomButton(
                          title: 'createVirtualAccount'.tr,
                          onTap: () {
                            Get.back();
                            Get.toNamed('/link-google-sense-account-view');
                          }),
                      SizedBox(height: 16.0.h),
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: CustomButton(
                            buttonLabel: '',
                            borderSide: BorderSide.none,
                            backgroundColor: AppColors.buttonColor,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.only(left: 40.w, right: 40.w),
                                child: Text(
                                  'proceed'.tr,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: interTextStyle.copyWith(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textWhiteColor,
                                  ),
                                ),
                              ),
                            ),
                            onPressed: () async {}),
                      ),
                      SizedBox(height: 16.0.h),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  filterBottomSheet() {
    return Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: SizedBox(
                  width: 40.0,
                  child: Divider(
                    thickness: 3,
                    color: AppColors.greyDividerColor,
                  ),
                ),
              ),
              SizedBox(height: 16.0.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'filter'.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 26.sp,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Icon(CupertinoIcons.clear),
                  ),
                ],
              ),
              SizedBox(height: 24.0.h),
              Text(
                'uploadDate'.tr,
                style: interTextStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 18.sp,
                  color: AppColors.whiteColor,
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'mostRecent'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  SizedBox(
                    height: 24.0,
                    width: 24.0,
                    child: Obx(
                      () => Radio(
                        value: splitBuilderController.dateFilter[0],
                        groupValue: splitBuilderController.selectedDateFilter.value,
                        onChanged: (value) {
                          setState(() {
                            splitBuilderController.selectedDateFilter.value = value!;
                          });
                        },
                        activeColor: AppColors.whiteColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'leastRecent'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  SizedBox(
                    height: 24.0,
                    width: 24.0,
                    child: Obx(
                      () => Radio(
                        value: splitBuilderController.dateFilter[1],
                        groupValue: splitBuilderController.selectedDateFilter.value,
                        onChanged: (value) {
                          setState(() {
                            splitBuilderController.selectedDateFilter.value = value!;
                          });
                        },
                        activeColor: AppColors.whiteColor,
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: 16.h),

              //2nd Filter by view count
              // Divider(),
              // SizedBox(height: 16.h),
              // Text(
              //   'View Count',
              //   style: interTextStyle.copyWith(
              //     fontWeight: FontWeight.w600,
              //     fontSize: 18.sp,
              //     color: AppColors.whiteColor,
              //   ),
              // ),
              // SizedBox(height: 14.h),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     Text(
              //       'Most Recent',
              //       style: interTextStyle.copyWith(
              //         fontSize: 16.sp,
              //         fontWeight: FontWeight.w500,
              //         color: AppColors.secondaryTextColor,
              //       ),
              //     ),
              //     SizedBox(
              //       height: 24.0,
              //       width: 24.0,
              //       child: Obx(
              //         () => Radio(
              //           value: splitBuilderController.countFilter[0],
              //           groupValue:
              //               splitBuilderController.selectedCountFilter.value,
              //           onChanged: (value) {
              //             setState(() {
              //               splitBuilderController.selectedCountFilter.value =
              //                   value!;
              //             });
              //           },
              //           activeColor: AppColors.whiteColor,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              // SizedBox(height: 14.h),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     Text(
              //       'Least Recent',
              //       style: interTextStyle.copyWith(
              //         fontSize: 16.sp,
              //         fontWeight: FontWeight.w500,
              //         color: AppColors.secondaryTextColor,
              //       ),
              //     ),
              //     SizedBox(
              //       height: 24.0,
              //       width: 24.0,
              //       child: Obx(
              //         () => Radio(
              //           value: splitBuilderController.countFilter[1],
              //           groupValue:
              //               splitBuilderController.selectedCountFilter.value,
              //           onChanged: (value) {
              //             setState(() {
              //               splitBuilderController.selectedCountFilter.value =
              //                   value!;
              //             });
              //           },
              //           activeColor: AppColors.whiteColor,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              // SizedBox(height: 14.h),
              Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      splitBuilderController.updateRecentVideos();
                      Get.back();
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 48.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'applyFilter'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  GestureDetector(
                    onTap: () {
                      splitBuilderController.selectedDateFilter.value = splitBuilderController.dateFilter[0];
                      splitBuilderController.selectedCountFilter.value = splitBuilderController.countFilter[0];
                      Get.back();
                      splitBuilderController.resetFilter();
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 48.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.whiteColor),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'resetFilter'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
