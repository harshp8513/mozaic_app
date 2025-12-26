import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/add_funding_source/add_funding_source_Controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

class AddFundingSourceView extends StatefulWidget {
  const AddFundingSourceView({super.key});

  @override
  State<AddFundingSourceView> createState() => _AddFundingSourceViewState();
}

class _AddFundingSourceViewState extends State<AddFundingSourceView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddFundingSourceView');
  }
    final controller = Get.put(AddFundingSourceController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Expanded(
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
                      'addFundingSource'.tr,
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
                    'whereDoYouWantToReceivePayment'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 20.0.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.0.h),
                  Text(
                    'mozaicVirtualAccountCreatedDescription'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.secondaryTextColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(
                    height: 16.0.h,
                  ),
                  Row(children: [
                    Expanded(
                        child: Divider(
                          color: AppColors.dividerColor,
                        )),
                    SizedBox(
                      width: 6.0.w,
                    ),
                    Text(
                      'virtualAccount'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.secondaryTextColor,
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(
                      width: 6.0.w,
                    ),
                    Expanded(
                        child: Divider(
                          color: AppColors.dividerColor,
                        )),
                  ]),
                  SizedBox(
                    height: 16.0.h,
                  ),
                  InkWell(
                    onTap: (){
                      Get.toNamed(Routes.LINK_GOOGLE_SENSE_ACCOUNT_VIEW);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.disableButtonColor,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: listTile(
                          leading: Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(color: AppColors.filterSheetColor, borderRadius: BorderRadius.circular(50.0), border: Border.all(color: AppColors.dividerColor)),
                            child: Image.asset(
                              AppImages.bankPng,
                              height: 24.0.h,
                              width: 24.0.w,
                            ),
                          ),
                          title: Text(
                            ' 4566 **** **** 897',
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subTitle: Text(
                            'Youtube - Olivia Nathalie | Mozaic Virtual',
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          spaceTitleSubTitle: 4.0,
                          spaceLeadingTitle: 12.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: CustomButton(
                height: 48.h,
                buttonLabel: '',
                borderSide: BorderSide.none,
                backgroundColor: AppColors.buttonColor,
                child: Center(
                  child: Text(
                    'done'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                ),
                onPressed: () {
                  // openMailComposer(GlobalConstant.contactUsEmailId);
                },
              ),
            ),
            SizedBox(
              height: 20.0.h,
            )
          ],
        ),
      ),
    );
  }
}

