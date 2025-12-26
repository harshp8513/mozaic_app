import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/split/add_collaborators/contollers/add_collaborators_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class RecoupableExpensesView extends StatefulWidget {
  const RecoupableExpensesView({
    super.key,
  });

  @override
  State<RecoupableExpensesView> createState() => _RecoupableExpensesViewState();
}

class _RecoupableExpensesViewState extends State<RecoupableExpensesView> {
  final addCollaboratorsController = Get.find<AddCollaboratorsController>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'RecoupableExpensesView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        height: kHeight,
        width: kWidth,
        child: Column(
          children: [
            CustomAppBar(
                isLeadingWidget: true,
                isMiddleWidget: true,
                isTrailingWidget: true,
                padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h, top: 10.h),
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
                  'recoupableExpenses'.tr,
                  style: interTextStyle.copyWith(
                    color: AppColors.textWhiteColor,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailingWidget: SizedBox(height: 30.w, width: 30.w)),
            Spacer(),
            Container(
              margin: EdgeInsets.only(left: 20, right: 20),
              child: Column(
                children: [
                  Image.asset(
                    AppImages.recoupableExpenses,
                    height: 160,
                    width: 160,
                  ),
                  SizedBox(height: 32.0.h),
                  Text(
                    'recoupableExpensesNote'.tr,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 16.0.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  SizedBox(height: 20.0.h),
                  Container(
                    padding: EdgeInsets.all(16.0.h),
                    decoration: BoxDecoration(
                      color: AppColors.buttonColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(
                          text: 'example'.tr,
                          style: interTextStyle.copyWith(
                            color: AppColors.lightPurpleColor,
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                            text: 'recoupableEarningNote'.tr,
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 16.0.sp,
                              color: AppColors.secondaryTextColor,
                            )),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.all(20.0.h),
              child: Column(
                children: [
                  CustomButton(
                    child: Text(
                      'addARecoupable'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0.sp,
                      ),
                    ),
                    buttonLabel: 'addARecoupable'.tr,
                    borderRadius: 100.0,
                    borderSide: BorderSide(color: AppColors.buttonColor),
                    onPressed: () {
                      Get.toNamed(
                        Routes.ADD_RECOUPMENT_ASSETS_VIEW,
                        arguments: addCollaboratorsController.splitAddedRecoupableList.isNotEmpty
                            ? {
                                'recoupable': addCollaboratorsController.splitAddedRecoupableList,
                              }
                            : null,
                      );
                      // Get.toNamed(Routes.SPLIT_AGREEMENT_VIEW);
                      // Get.toNamed('/split-agreement-view');
                    },
                  ),
                  SizedBox(height: 12.0.h),
                  CustomButton(
                    child: Text(
                      'SkipIDontHaveAny'.tr,
                      style: interTextStyle.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0.sp,
                      ),
                    ),
                    buttonLabel: 'SkipIDontHaveAny'.tr,
                    borderRadius: 100.0,
                    backgroundColor: Colors.transparent,
                    borderSide: BorderSide(color: AppColors.whiteColor),
                    onPressed: () {
                      Get.toNamed(
                        Routes.SPLIT_AGREEMENT_VIEW,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
