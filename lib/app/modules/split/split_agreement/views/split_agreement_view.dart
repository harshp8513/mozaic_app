import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/split/add_collaborators/contollers/add_collaborators_controller.dart';
import 'package:mozaic/app/modules/split/split_agreement/controller/split_agreement_controller.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class SplitAgreementView extends StatefulWidget {
  const SplitAgreementView({super.key});

  @override
  State<SplitAgreementView> createState() => _SplitAgreementViewState();
}

class _SplitAgreementViewState extends State<SplitAgreementView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SplitAgreementView');
  }

  final controller = Get.put(SplitAgreementController());
  final authService = Get.find<AuthenticationService>();
  final addCollaboratorsController = Get.find<AddCollaboratorsController>();

  CreateSplitController _createSplitCtr = Get.put(CreateSplitController());
  RxBool isLoading = false.obs;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        disposeKeyboard();
        controller.splitAssets();
      },
      child: SafeArea(
        child: Obx(
          () => Scaffold(
            body: controller.isAgreementViewLoading.value ? Center(child: CircularProgressIndicator(),) : Padding(
              padding: EdgeInsets.only(
                left: 24.w,
                right: 24.w,
                top: 14.h,
              ),
              child: Column(
                children: [
                  CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
                    padding: EdgeInsets.zero,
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
                      'splitsAgreement'.tr,
                      style: interTextStyle.copyWith(color: AppColors.textWhiteColor, fontSize: 20.sp, fontWeight: FontWeight.w600),
                    ),
                    trailingWidget: SizedBox(
                      height: 30.w,
                      width: 30.w,
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Row(
                    children: [
                      Text(
                        'splitEqually'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 18.0.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.whiteColor,
                        ),
                      ),
                      SizedBox(width: 8.0.w),
                      Switch(
                        value: controller.isEnable.value,
                        onChanged: (value) {
                          controller.isEnable.value = !controller.isEnable.value;
                          controller.splitEqually();
                        },
                        activeColor: AppColors.whiteColor,
                        activeTrackColor: AppColors.buttonColor,
                        inactiveTrackColor: Colors.transparent,
                        inactiveThumbColor: AppColors.secondaryTextColor,
                        trackOutlineColor: WidgetStatePropertyAll(AppColors.dividerColor),
                      ),
                      SizedBox(width: 8.0.w),
                      Spacer(),
                      RichText(
                        text: TextSpan(children: [
                          TextSpan(
                            text: '${(controller.leftAssets?.value ?? 0.00).toInt()}',
                            style: interTextStyle.copyWith(
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.whiteColor,
                            ),
                          ),
                          TextSpan(
                            text: '/100%',
                            style: interTextStyle.copyWith(
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                        ]),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.0.h),
                  Divider(color: AppColors.whiteColor.withOpacity(0.2)),
                  SizedBox(height: 14.0.h),
                  // Container(
                  //   padding: EdgeInsets.all(14.0),
                  //   decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: AppColors.disableButtonColor),
                  //   child: listTile(
                  //     leading: Container(
                  //       height: 45.0.h,
                  //       width: 45.0.w,
                  //       decoration: BoxDecoration(
                  //         shape: BoxShape.circle,
                  //       ),
                  //       clipBehavior: Clip.antiAlias,
                  //       child: networkImage(
                  //         imageUrl: '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${authService.user.value.accountId}?avatar-type=profile#',
                  //       ),
                  //     ),
                  //     title: Text(
                  //       '${authService.user.value.firstName} ${authService.user.value.lastName}',
                  //       style: interTextStyle.copyWith(
                  //         fontWeight: FontWeight.w600,
                  //         fontSize: 16.0.sp,
                  //         color: AppColors.whiteColor,
                  //       ),
                  //     ),
                  //     subTitle: Text(
                  //       authService.user.value.email ?? '',
                  //       style: interTextStyle.copyWith(
                  //         fontWeight: FontWeight.w500,
                  //         fontSize: 14.0.sp,
                  //         color: AppColors.secondaryTextColor,
                  //       ),
                  //     ),
                  //     trailing: Padding(
                  //         padding: EdgeInsets.only(left: 12.0.w),
                  //         child: SizedBox(
                  //           height: 45,
                  //           width: 110,
                  //           child: CustomTextFormField(
                  //             onChanged: (value) {
                  //               // if (index > 0) {
                  //               //   controller.assetNodes[index - 1].unfocus();
                  //               //   selectedUserForSplit['email'] = value;
                  //               // }
                  //               // selectedUserForSplit['rate'] = value;
                  //               // controller.splitAssets();
                  //             },
                  //             controller: controller.splitAmountControllers[0].value,
                  //             hintText: '0.00',
                  //             keyboardType: TextInputType.numberWithOptions(decimal: true),
                  //             onTap: () {
                  //               // controller.splitAmountControllers[index].value.text = '';
                  //             },
                  //             prefixIcon: Row(
                  //               mainAxisSize: MainAxisSize.min,
                  //               children: [
                  //                 const SizedBox(width: 10.0),
                  //                 Icon(
                  //                   Icons.percent_rounded,
                  //                   color: Colors.white,
                  //                   size: 18.0,
                  //                 ),
                  //                 SizedBox(
                  //                   height: 20.0,
                  //                   child: VerticalDivider(
                  //                     color: Color(0xFF364670),
                  //                     thickness: 2.0,
                  //                   ),
                  //                 ),
                  //               ],
                  //             ),
                  //             contentPadding: EdgeInsets.zero,
                  //             focusNode: controller.assetNodes[0],
                  //             inputFormatters: [
                  //               MaxCurrencyValueInputFormatter(
                  //                 maxValue: 100.00,
                  //                 mantissaLength: 2,
                  //               ),
                  //             ],
                  //           ),
                  //         )),
                  //     spaceLeadingTitle: 8.0,
                  //     spaceTitleSubTitle: 0.0,
                  //     spaceSubTitleThreeLine: 0.0,
                  //   ),
                  // ),
                  SizedBox(height: 14.0.h),
                  Expanded(
                    child: ListView.builder(
                      itemCount: addCollaboratorsController.splitAddedCollaboratorList.length,
                      itemBuilder: (context, index) {
                        final selectedUserForSplit = addCollaboratorsController.splitAddedCollaboratorList[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: index != addCollaboratorsController.splitAddedCollaboratorList.length - 1 ? 12.h : 0),
                          child: Container(
                            padding: EdgeInsets.all(14.0),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: AppColors.disableButtonColor),
                            child: listTile(
                              leading: Container(
                                height: 45.0.h,
                                width: 45.0.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: networkImage(
                                  imageUrl: selectedUserForSplit.to!.avatarUrl,
                                ),
                              ),
                              title: Text(
                                selectedUserForSplit.to!.knownName,
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16.0.sp,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                              subTitle: Text(
                                selectedUserForSplit.to!.email,
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14.0.sp,
                                  color: AppColors.secondaryTextColor,
                                ),
                              ),
                              trailing: Padding(
                                  padding: EdgeInsets.only(left: 12.0.w),
                                  child: SizedBox(
                                    height: 45,
                                    width: 110,
                                    child: CustomTextFormField(
                                      onChanged: (value) {
                                        if (index > 0) {
                                          controller.assetNodes[index - 1].unfocus();
                                          selectedUserForSplit.rate = double.parse(value);
                                        }
                                        selectedUserForSplit.rate = double.parse(value);
                                        controller.splitAssets();
                                      },
                                      controller: controller.splitAmountControllers[index].value,
                                      hintText: '0.00',
                                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                                      onTap: () {
                                        controller.splitAmountControllers[index].value.text = '';
                                        controller.splitAssets();
                                      },
                                      prefixIcon: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(width: 10.0),
                                          Icon(
                                            Icons.percent_rounded,
                                            color: Colors.white,
                                            size: 18.0,
                                          ),
                                          SizedBox(
                                            height: 20.0,
                                            child: VerticalDivider(
                                              color: Color(0xFF364670),
                                              thickness: 2.0,
                                            ),
                                          ),
                                        ],
                                      ),
                                      contentPadding: EdgeInsets.zero,
                                      focusNode: controller.assetNodes[index],
                                      inputFormatters: [
                                        MaxCurrencyValueInputFormatter(
                                          maxValue: 100.00,
                                          mantissaLength: 2,
                                        ),
                                      ],
                                    ),
                                  )),
                              spaceLeadingTitle: 8.0,
                              spaceTitleSubTitle: 0.0,
                              spaceSubTitleThreeLine: 0.0,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  CustomButton(
                    margin: EdgeInsets.only(top: 15.0),
                    child: Text(
                      'saveAndContinue'.tr,
                      style: interTextStyle.copyWith(
                        color: controller.isSplits.value ? AppColors.whiteColor : AppColors.disableFontColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0.sp,
                      ),
                    ),
                    buttonLabel: 'saveAndContinue'.tr,
                    borderRadius: 100.0,
                    isDisable: true,
                    borderSide: BorderSide(color: controller.isSplits.value ? AppColors.buttonColor : AppColors.disableButtonColor),
                    backgroundColor: controller.isSplits.value ? AppColors.buttonColor : AppColors.disableButtonColor,
                    onPressed: isLoading.value
                        ? () {}
                        : () async {
                            if (controller.isSplits.value) {
                              await controller.enableSplit();
                              // isLoading.value = true;
                              // Get.toNamed(Routes.ADD_RECOUPMENT_ASSETS_VIEW);
                              try {
                                await _createSplitCtr.updateSplit(currentScreen: 'Agreement');
                                // await _createSplitCtr.createSplit();
                              } finally {
                                isLoading.value = false;
                              }
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
