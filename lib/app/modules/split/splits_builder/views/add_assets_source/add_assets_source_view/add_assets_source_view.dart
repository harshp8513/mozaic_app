import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/add_assets_source/add_assets_source_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class AddAssetsSourceView extends StatefulWidget {
  const AddAssetsSourceView({super.key});

  @override
  State<AddAssetsSourceView> createState() => _AddAssetsSourceViewState();
}

class _AddAssetsSourceViewState extends State<AddAssetsSourceView> {
  final controller = Get.put(AddAssetsSourceController());

  @override
  void initState() {
    FireBaseAnalytics.logEvent(page: 'AddAssetsSourceView');
    controller.getConnectedAccounts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              padding: EdgeInsets.only(top: Platform.isAndroid ? 10.0 : 10.0),
              leadingWidget: GestureDetector(
                onTap: () => Get.back(),
                child: SizedBox(
                  height: 30.w,
                  width: 30.w,
                  child: Image.asset(
                    AppImages.back,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              middleWidget: Text(
                'selectItemToSplit'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailingWidget: const SizedBox(
                height: 30.0,
                width: 30.0,
              ),
              bottomSafeArea: false,
            ),
            SizedBox(height: 20.0),
            Text(
              'revenueFromProductsContent'.tr,
              style: interTextStyle.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12.0),
            Text(
              'chooseWhereYourAssetComesFrom'.tr,
              style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryTextColor,
              ),
            ),
            SizedBox(height: 22.0),
            Text(
              'selectAnOptionBelow'.tr,
              style: interTextStyle.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12.0),
            asset(
              icon: AppImages.icYoutube,
              title: 'youtube'.tr,
              subTitle: 'addShortsVideosAndLivestreams'.tr,
              isComingSoon: false,
              onTap: () {
                Get.toNamed('/integrate-funding-source-view');
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(
                color: Color(0xFFFFFFFF).withOpacity(0.5),
              ),
            ),
            asset(
              icon: AppImages.icShopify,
              title: 'shopify'.tr,
              subTitle: 'addShortsVideosAndLivestreams'.tr,
              isComingSoon: true,
              onTap: () {},
            ),
            SizedBox(height: 20.0),
            Text(
              'connectedAccounts'.tr,
              style: interTextStyle.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.whiteColor,
              ),
            ),
            SizedBox(height: 20.0),
            Obx(
              () {
                if (controller.isLoading.value) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.0),
                      child: CircularProgressIndicator(
                        color: AppColors.buttonColor,
                      ),
                    ),
                  );
                } else if (controller.connectedAccounts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.0),
                      child: Text(
                        'noConnectedAccountsFound'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 16.sp,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                    ),
                  );
                } else {
                  return ListView.builder(
                    itemCount: controller.connectedAccounts.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.only(top: 10.0, bottom: 20.0),
                    itemBuilder: (context, index) {
                      final account = controller.connectedAccounts[index];
                      return GestureDetector(
                        onTap: () {
                          // Navigate to account details or perform action
                          // Get.toNamed('/account-details', arguments: account);
                          Get.toNamed(
                            Routes.SELECT_ASSETS_VIEW,
                            arguments: [
                              false,
                              account.channelId,
                            ],
                          );
                        },
                        child: listTile(
                          leading: SizedBox(
                            height: 60.0.h,
                            width: 60.0.w,
                            child: Stack(
                              children: [
                                Container(
                                  height: 50.0.h,
                                  width: 50.0.w,
                                  decoration: BoxDecoration(shape: BoxShape.circle),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(50.0),
                                    child: networkImage(
                                      imageUrl: account.primaryImageUrl ??
                                          'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                                      height: 24.0.h,
                                      width: 24.0.w,
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 5.0, vertical: 4.0),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6.0),
                                      color: Colors.black,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.5),
                                          spreadRadius: 0.5,
                                          blurRadius: 7.0,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Image.asset(
                                      account.provider.toLowerCase() == 'youtube'
                                          ? AppImages.icYoutube
                                          : AppImages.icYoutube, // Replace with appropriate icon based on provider
                                      height: 24.0.h,
                                      width: 24.0.w,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          title: Text(
                            account.title,
                            style: interTextStyle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.whiteColor,
                            ),
                          ),
                          subTitle: Text(
                            account.provider,
                            style: interTextStyle.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () {
                              // Navigate to account details or perform action
                              // Get.toNamed('/account-details', arguments: account);
                              Get.toNamed(
                                Routes.SELECT_ASSETS_VIEW,
                                arguments: [
                                  false,
                                  account.channelId,
                                ],
                              );
                            },
                            icon: Icon(
                              size: 20.0,
                              CupertinoIcons.chevron_right,
                              color: AppColors.whiteColor,
                            ),
                          ),
                          spaceTitleSubTitle: 4.0,
                          spaceLeadingTitle: 12.0,
                        ),
                      );
                    },
                  );
                }
              },
            ),
            /////
            SizedBox(
              height: 24.0.h,
            ),
            Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    // gradient: LinearGradient(colors: [
                    //   Colors.transparent,
                    //   AppColors.graphBarColor.withOpacity(0.5),
                    //   AppColors.darkPurpleColor.withOpacity(0.5),
                    // ],
                    //   begin: Alignment.center,
                    //   transform: GradientRotation(0.8),
                    //
                    // ),
                    border: Border.all(color: AppColors.dividerColor),
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: listTile(
                    spaceTitleSubTitle: 6.0,
                    spaceSubTitleThreeLine: 4.0,
                    spaceLeadingTitle: 0.0,
                    title: Text(
                      'offTheTop'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.whiteColor,
                      ),
                    ),
                    subTitle: Text(
                      maxLines: 2,
                      'UseMozaicVirtualAccount'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.secondaryTextColor,
                      ),
                    ),
                    trailing: Container(
                      margin: EdgeInsets.only(left: 20.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.greyOutline),
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Center(
                          child: Icon(size: 20.0, CupertinoIcons.chevron_right),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Image.asset(
                      AppImages.splitBuilderOptionBackground,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Add a transparent overlay to capture taps
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.0),
                      onTap: () {
                        print('Off The Top button tapped');
                        controller.updateSplit();
                      },
                      splashColor: Colors.white.withOpacity(0.1),
                      highlightColor: Colors.transparent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  asset({
    required String icon,
    required String title,
    required String subTitle,
    required bool isComingSoon,
    required void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: listTile(
        leading: Opacity(
          opacity: isComingSoon ? 0.5 : 1,
          child: Container(
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Color(0xFF2A334C).withOpacity(isComingSoon ? 0.4 : 1.0),
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: Image.asset(
              icon,
              height: 30.0.h,
              width: 30.0.w,
            ),
          ),
        ),
        title: Row(
          mainAxisAlignment: isComingSoon ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
          children: [
            Text(
              title,
              style: interTextStyle.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.whiteColor.withOpacity(isComingSoon ? 0.4 : 1.0),
              ),
            ),
            isComingSoon
                ? Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 2.0,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFFFFCA63).withOpacity(isComingSoon ? 0.4 : 1.0),
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Text(
                      'comingSoon'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.black.withOpacity(isComingSoon ? 0.4 : 1.0),
                      ),
                    ),
                  )
                : const SizedBox()
          ],
        ),
        subTitle: Text(
          subTitle,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.secondaryTextColor.withOpacity(isComingSoon ? 0.4 : 1.0),
          ),
        ),
        trailing: isComingSoon
            ? const SizedBox()
            : Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 20.0,
              ),
        spaceLeadingTitle: 12.0,
        spaceTitleSubTitle: 4.0,
      ),
    );
  }
}
