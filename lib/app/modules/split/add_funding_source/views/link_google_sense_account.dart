import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/split/add_funding_source/controllers/link_google_sense_account_controller.dart';
import 'package:mozaic/app/modules/split/add_funding_source/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class LinkGoogleSenseAccountView extends StatefulWidget {
  const LinkGoogleSenseAccountView({super.key});

  @override
  State<LinkGoogleSenseAccountView> createState() => _LinkGoogleSenseAccountViewState();
}

class _LinkGoogleSenseAccountViewState extends State<LinkGoogleSenseAccountView> {
  final controller = Get.put(LinkGoogleSenseAccountController());
  CreateSplitController _createSplitCtr = Get.put(CreateSplitController());

  @override
  void initState() {
    FireBaseAnalytics.logEvent(page: 'LinkGoogleSenseAccountView');
    super.initState();
    controller.getFundingSource(_createSplitCtr.fundingSourceId.value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: CustomAppBar(
        isLeadingWidget: true,
        isMiddleWidget: false,
        isTrailingWidget: false,
        bottomSafeArea: false,
        padding: EdgeInsets.only(
          top: 10.0.h,
          left: 20.w,
          right: 20.w,
        ),
        leadingWidget: Row(
          children: [
            GestureDetector(
              onTap: () {
                Get.back();
              },
              child: SizedBox(
                height: 30.w,
                width: 30.w,
                child: Image.asset(
                  AppImages.back,
                  fit: BoxFit.fill,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 50.w),
              child: Text('addFundingSource'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          // Check if FundingSourceResponse is loaded
          if (controller.FundingSourceResponse.value.fundingSource == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.buttonColor,
              ),
            );
          }

          var receivingAccountInfo = controller.FundingSourceResponse.value.fundingSource?.receivingAccountInfo;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.h),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 26.h),
                  child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'mozaicVirtualAccountCreatedForYou'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 12.h, bottom: 12.h),
                          child: Divider(
                            height: 1.sp,
                          ),
                        ),
                        Text(
                          'mozaicVirtualAccountDetails'.tr,
                          textAlign: TextAlign.left,
                          style: interTextStyle.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        SizedBox(
                          height: 12.h,
                        ),
                        accountDetails(title: 'accountHolder'.tr, description: receivingAccountInfo?.accountHolderName ?? '-'),
                        accountDetails(title: 'accountNumber'.tr, description: receivingAccountInfo?.accountNumber ?? '-', showIcon: true),
                        accountDetails(title: 'achRouting'.tr, description: receivingAccountInfo?.routingNumber ?? '-', showIcon: true),
                        accountDetails(title: 'accountType'.tr, description: receivingAccountInfo?.accountType ?? '-'),
                        accountDetails(title: 'bankName'.tr, description: receivingAccountInfo?.bankName ?? '-', showIcon: true),
                        accountDetails(title: 'bankAddress'.tr, description: '-', showIcon: true),
                        SizedBox(
                          height: 24.h,
                        ),
                        Text(
                          'howToLinkGoogleAdsense'.tr,
                          textAlign: TextAlign.left,
                          style: interTextStyle.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        SizedBox(
                          height: 12.h,
                        ),
                        adsenseInformation(
                            title: '1', isRichText: true, launchAdSenseUrl: () => controller.LaunchUrl('https://www.google.com/adsense')),
                        adsenseInformation(title: '2', description: 'navigateToPayments'.tr),
                        adsenseInformation(title: '3', description: 'carefullyEnterMozaicBankDetails'.tr),
                        SizedBox(
                          height: 100.h,
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    color: AppColors.backgroundColor,
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: CustomButton(
                      elevation: 0.00,
                      buttonLabel: '',
                      borderSide: BorderSide.none,
                      backgroundColor: AppColors.buttonColor,
                      child: Center(
                        child: Text(
                          'saveAndContinue'.tr,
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
                      onPressed: () async {
                        // Get.toNamed(Routes.SPLIT_BUILDER_VIEW);
                        // Get.toNamed(Routes.OWNER_SPLIT_BUILDER_VIEW);
                        Get.until((route) => route.settings.name == Routes.EMPTY_SPLIT_BUILDER_VIEW);

                        // bankChargeNotice();
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  bankChargeNotice() {
    return Get.dialog(
      barrierDismissible: false,
      SimpleDialog(
        backgroundColor: Color(0xFF1d2336),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        children: [
          SizedBox(height: 20.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'bankChargeNotice'.tr,
                  style: interTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 20.0.sp,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'pleaseNoteSum'.tr,
              style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 20.0.h),
          Divider(
            color: Color(0xFF364670),
            thickness: 1.5,
          ),
          SizedBox(height: 10.0.h),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        border: Border.all(color: Color(0xFF99A0A7)),
                      ),
                      child: Center(
                        child: Text(
                          'cancel'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.secondaryTextColor,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16.0.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // c.authService.logout();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      decoration: BoxDecoration(
                        color: AppColors.buttonColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Center(
                        child: Text(
                          'continue'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
