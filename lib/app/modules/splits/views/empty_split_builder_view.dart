import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/split/add_funding_source/controllers/link_google_sense_account_controller.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class EmptySplitBuilderView extends StatefulWidget {
  const EmptySplitBuilderView({super.key});

  @override
  State<EmptySplitBuilderView> createState() => _EmptySplitBuilderViewState();
}

class _EmptySplitBuilderViewState extends State<EmptySplitBuilderView> {
  LinkGoogleSenseAccountController linkGoogleSenseAccountController = Get.put(LinkGoogleSenseAccountController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'EmptySplitBuilderView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Image.asset(
              AppImages.splitBuilderBackground,
            ),
          ),
          Column(
            children: [
              CustomAppBar(
                isLeadingWidget: true,
                isMiddleWidget: true,
                isTrailingWidget: true,
                padding: EdgeInsets.only(left: 20.w, right: 20.w),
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
                  'splitsBuilder'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailingWidget: Row(
                  children: [
                    SizedBox(
                      height: 24.h,
                      width: 24.w,
                    ),
                    // IconButton(
                    //   icon: SvgPicture.asset(
                    //     AppImages.trash,
                    //     height: 24.h,
                    //     width: 24.w,
                    //     colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                    //   ),
                    //   onPressed: () {},
                    // ),
                    SizedBox(width: 8.w),
                  ],
                ),
              ),
              Text(
                'tellAiWhatToSplit'.tr,
                style: interTextStyle.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 18.0.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              Image.asset(
                AppImages.icAI,
                width: 150.0.w,
                height: 150.0.h,
              ),
              Text(
                'tapToStart'.tr,
                style: interTextStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4.0),
              Image.asset(
                AppImages.icMic,
                color: Colors.white,
                height: 20.0,
                width: 16.0,
              ),
              SizedBox(height: 20.0),
              SizedBox(
                height: 40.0,
                child: ListView.builder(
                  itemCount: 2,
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  itemBuilder: (context, index) => Container(
                    padding: EdgeInsets.all(8.0),
                    margin: EdgeInsets.only(right: 10.0),
                    decoration: BoxDecoration(
                      color: Color(0xFF1D2335),
                      borderRadius: BorderRadius.circular(50.0),
                      border: Border.all(
                        color: Color(0xFF364670),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.videocam_outlined,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.0),
                        Text(
                          'createYoutubeSplit'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.0.sp,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 15.0),
              GestureDetector(
                onTap: () {
                  Get.toNamed(Routes.ADD_ASSET_SOURCE_VIEW);
                },
                child: SectionBox(
                  accentColor: Color(0xFFDDF88B),
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          listTile(
                            title: Text(
                              'whatToSplit'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 20.0.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subTitle: Text(
                              'includeYourAssets'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                            trailing: Container(
                              padding: EdgeInsets.all(8.0),
                              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey)),
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                              ),
                            ),
                            spaceLeadingTitle: 0,
                            spaceTitleSubTitle: 4.0,
                          ),
                          Obx(() => linkGoogleSenseAccountController.FundingSourceResponse.value.fundingSource != null ?
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 12.0),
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
                                              '${linkGoogleSenseAccountController.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'
                                                      .substring(0, 4) +
                                                  '*****' +
                                                  '${linkGoogleSenseAccountController.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountNumber}'
                                                      .substring(10, 14),
                                              style: interTextStyle.copyWith(
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                            subTitle: Text(
                                              '${linkGoogleSenseAccountController.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.accountHolderName} | ${linkGoogleSenseAccountController.FundingSourceResponse.value.fundingSource!.receivingAccountInfo!.bankName}',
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
                                ],
                              ) : const SizedBox(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.toNamed(Routes.ADD_COLLABORATORS_VIEW);
                },
                child: SectionBox(
                  accentColor: Color(0xFF82F4FB),
                  child: Stack(
                    children: [
                      listTile(
                        title: Text(
                          'howToSplitIt'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 20.0.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subTitle: Text(
                          'defineAutomateRevenue'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        trailing: Container(
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey)),
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                          ),
                        ),
                        spaceLeadingTitle: 0,
                        spaceTitleSubTitle: 4.0,
                      ),
                    ],
                  ),
                ),
              ),
              Spacer(),
              Container(
                width: kWidth,
                margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                padding: EdgeInsets.symmetric(
                  vertical: 12.0,
                ),
                decoration: BoxDecoration(
                  color: AppColors.disableButtonColor,
                  borderRadius: BorderRadius.circular(50.0),
                ),
                child: Center(
                  child: Text(
                    'publishSplit'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 18.0.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.disableFontColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
