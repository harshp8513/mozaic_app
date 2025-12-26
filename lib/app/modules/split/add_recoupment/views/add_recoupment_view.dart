import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/split/add_recoupment/controllers/add_recoupments_controller.dart';
import 'package:mozaic/app/modules/split/add_recoupment/widget/common_widget.dart';
import 'package:mozaic/app/modules/splits/controllers/create_split_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

class AddRecoupmentAssetsView extends StatefulWidget {
  const AddRecoupmentAssetsView({super.key});

  @override
  State<AddRecoupmentAssetsView> createState() => _AddRecoupmentAssetsViewState();
}

class _AddRecoupmentAssetsViewState extends State<AddRecoupmentAssetsView> {
  final controller = Get.put(AddRecoupmentsController());
  final storage = Get.find<StorageService>();

  CreateSplitController _createSplitCtr = Get.put(CreateSplitController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddRecoupmentAssetsView');
    controller.contactPagingController.addPageRequestListener((pageKey) {
      controller.getContacts(pageKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Obx(
            () => Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
                    bottomSafeArea: false,
                    padding: EdgeInsets.only(
                      top: 10.0.h,
                      // left: 20.w,
                      // right: 20.w,
                      bottom: Platform.isAndroid ? 15.0.h : 0.h,
                    ),
                    // leadingWidget: SizedBox(height: 30.w,
                    //   width: 30.w,),
                    leadingWidget: GestureDetector(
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
                    middleWidget: Text(
                      'recoupableExpenses'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailingWidget: SizedBox(
                      height: 30.w,
                      width: 30.w,
                    ),
                  ),
                  SizedBox(
                    height: 20.0.h,
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) => index == controller.selectedRecoupableList.length
                          // index == controller.recoupmentList.length
                          ? addRecoupableButton(
                              onAdd: () {
                                controller.addRecoupment();
                              },
                            )
                          : recoupmentCard(
                              index,
                              onRemove: () {
                                controller.deleteRecoupment(index);
                              },
                              onExpansionChanged: (bool value) {
                                controller.selectedRecoupableList[index].isOpen = value;
                              },
                              isExpanded: controller.selectedRecoupableList[index].isOpen,
                            ),
                      itemCount: controller.selectedRecoupableList.length + 1,
                    ),
                  ),
                  SizedBox(
                    height: 10.0.h,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: CustomButton(
                        elevation: 0.00,
                        buttonLabel: '',
                        borderSide: BorderSide(color: controller.selectedRecoupableList.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor),
                        backgroundColor: controller.selectedRecoupableList.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor,
                        child: Center(
                          child: Text(
                            'saveAndContinue'.tr,
                            style: interTextStyle.copyWith(
                              color: controller.selectedRecoupableList.length > 0 ? AppColors.whiteColor : AppColors.disableFontColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 18.0.sp,
                            ),
                          ),
                        ),
                        onPressed: () async {
                          if(controller.selectedRecoupableList.length > 0){
                          // print('recoupment ----- ${jsonEncode(controller.recoupmentDetails)}');
                          await controller.createRecoupable();

                          ///_createSplitCtr.printContractDetails();
                          // await _createSplitCtr.createSplit();
                          await _createSplitCtr.updateSplit(currentScreen: 'Recoupment');
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget recoupmentCard(int index, {required onRemove, required ValueChanged<bool> onExpansionChanged, required bool isExpanded}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      color: AppColors.disableButtonColor,
      child: Theme(
        data: ThemeData(
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: ExpansionTile(
          onExpansionChanged: onExpansionChanged,
          initiallyExpanded: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onRemove,
                child: SvgPicture.asset(
                  AppImages.deleteBusinessOwnersSvg,
                  width: 20.0.w,
                  height: 20.0.h,
                ),
              ),
              SizedBox(width: 16.0.w),
              Container(
                padding: EdgeInsets.all(4.0),
                decoration: BoxDecoration(color: AppColors.iconBackground, borderRadius: BorderRadius.circular(50.0)),
                child: Icon(
                  color: AppColors.whiteColor,
                  weight: 4.0.w,
                  isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  size: 24.0,
                ),
              )
            ],
          ),
          children: [
            Container(
              padding: EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Color(0xFF353D55),
                borderRadius: BorderRadius.circular(8),
              ),
              margin: EdgeInsets.all(12.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'selectFromCollaborators'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  InkWell(
                    onTap: () {
                      showCollaboratorsBottomSheet(index);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Obx(() {
                      // final collab = controller.recoupmentDetails[index].selectedCollaborator.value;
                      if (controller.selectedRecoupableList[index].to!.userAccountId.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.disableButtonColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.dividerColor, width: 1.w),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'select'.tr,
                                style: interTextStyle.copyWith(color: AppColors.whiteColor, fontSize: 16.sp, fontWeight: FontWeight.w500),
                              ),
                              SvgPicture.asset(AppImages.dropdown, width: 16.w),
                            ],
                          ),
                        );
                      } else {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.disableButtonColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.dividerColor, width: 1.w),
                          ),
                          child: listTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: networkImage(
                                imageUrl: controller.selectedRecoupableList[index].to!.avatarUrl,
                                height: 40,
                                width: 40,
                              ),
                            ),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.selectedRecoupableList[index].to!.knownName,
                                  style: interTextStyle.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  controller.selectedRecoupableList[index].to!.email,
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFFCED4E8),
                                  ),
                                ),
                              ],
                            ),
                            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 18.sp, color: AppColors.whiteColor),
                            spaceTitleSubTitle: 0,
                            spaceLeadingTitle: 10,
                          ),
                        );
                      }

                      // pull out strongly-typed fields
                      // final imageUrl = (collab['profileImage'] ?? AppImages.profileCollaborator).toString();
                      // final name = collab['name']?.toString() ?? '';
                      // final email = collab['email']?.toString() ?? '';


                    }),
                  ),
                  SizedBox(height: 12.0.h),
                  // controller.selectedCollaboratorList.length != 0
                  //     ? Obx(
                  //         () => Container(
                  //           constraints: BoxConstraints(
                  //             maxHeight: 200.h, // Add a maximum height constraint
                  //           ),
                  //           child: ListView.builder(
                  //             shrinkWrap: true, // Add shrinkWrap
                  //             physics: AlwaysScrollableScrollPhysics(),
                  //             itemCount: controller.selectedCollaboratorList.length,
                  //             itemBuilder: (context, index) => collaboratorsList(
                  //                 name: controller.selectedCollaboratorList[index].name,
                  //                 email: controller.selectedCollaboratorList[index].email,
                  //                 profileImage: controller.selectedCollaboratorList[index].imageUrl,
                  //                 onClose: () {
                  //                   controller.removeCollaborator(controller.selectedCollaboratorList[index]);
                  //                 }),
                  //           ),
                  //         ),
                  //       )
                  //     : SizedBox(height: 0.0),
                  SizedBox(
                    height: 12.0.h,
                  ),
                  Text(
                    'maximumAmount'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      SizedBox(
                        width: kWidth * 0.5,
                        child: CustomTextFormField(
                          controller: controller.selectedRecoupableList[index].amountController,
                          onTap: () {
                            controller.selectedRecoupableList[index].amountController.clear();
                            controller.selectedRecoupableList[index].amount = 0.0;
                            log('Recoupable amount at change --- ${jsonEncode(controller.selectedRecoupableList)}');
                            // controller.recoupmentDetails[index].amountController.text = '';
                          },
                          onChanged: (value) {
                            controller.selectedRecoupableList[index].amount = double.parse(value);
                            log('Recoupable amount at change --- ${jsonEncode(controller.selectedRecoupableList)}');
                            // final cursorPos = controller.recoupmentDetails[index].amountController.selection;
                            // controller.updateRecoupmentAmount(index, value);
                            // controller.recoupmentDetails[index].amountController.selection = cursorPos;
                          },
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            MaxCurrencyValueInputFormatter(
                              maxValue: 100000.00,
                              mantissaLength: 2,
                            ),
                          ],
                          boxConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                          prefixIcon: Container(
                            width: 40.w,
                            child: Padding(
                              padding: EdgeInsets.only(left: 12.w, top: 12.w, bottom: 12.w),
                              child: Row(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.center, children: [
                                Text('\$', style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.whiteColor)),
                                SizedBox(
                                  width: 8.w,
                                ),
                                Container(
                                  width: 1.w,
                                  height: 20,
                                  color: AppColors.dividerColor,
                                )
                              ]),
                            ),
                          ),
                          fillColor: AppColors.disableButtonColor,
                          filled: true,
                          hintText: '00.00',
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          textStyle: interTextStyle.copyWith(color: AppColors.whiteColor, fontSize: 16.sp),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'atTakeOf'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'percentage'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      SizedBox(
                        width: kWidth * 0.5,
                        child: CustomTextFormField(
                          controller: controller.selectedRecoupableList[index].percentageController,
                          onTap: () {
                            controller.selectedRecoupableList[index].percentageController.clear();
                            controller.selectedRecoupableList[index].maximumTake = 0.0;
                            log('Recoupable percentage at change --- ${jsonEncode(controller.selectedRecoupableList)}');
                            // controller.recoupmentDetails[index].percentageController.text = '';
                          },
                          onChanged: (value) {
                            controller.selectedRecoupableList[index].maximumTake = double.parse(value);
                            log('Recoupable percentage at change --- ${jsonEncode(controller.selectedRecoupableList)}');
                            // final cursorPos = controller.recoupmentDetails[index].percentageController.selection;
                            // controller.updateRecoupmentPercentage(index, value);
                            // controller.recoupmentDetails[index].percentageController.selection = cursorPos;
                          },
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            MaxCurrencyValueInputFormatter(
                              maxValue: 100.00,
                              mantissaLength: 2,
                            ),
                          ],
                          boxConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                          prefixIcon: Container(
                            width: 40.w,
                            child: Padding(
                              padding: EdgeInsets.only(left: 12.w, top: 12.w, bottom: 12.w),
                              child: Row(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.center, children: [
                                Text('%', style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.whiteColor)),
                                SizedBox(
                                  width: 8.w,
                                ),
                                Container(
                                  width: 1.w,
                                  height: 20,
                                  color: AppColors.dividerColor,
                                )
                              ]),
                            ),
                          ),
                          fillColor: AppColors.disableButtonColor,
                          filled: true,
                          hintText: '00.00',
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                          textStyle: interTextStyle.copyWith(color: AppColors.whiteColor, fontSize: 16.sp),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'tillPaidBack'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(height: 4.h),
                  Text(
                    'descriptions'.tr,
                    style: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CustomTextFormField(
                    controller: controller.selectedRecoupableList[index].descriptionController,
                    onTap: () {
                      // controller.recoupmentDetails[index].descriptionController.text = '';
                    },
                    onChanged: (value) {
                      controller.selectedRecoupableList[index].description = value;
                      log('Recoupable description at change --- ${jsonEncode(controller.selectedRecoupableList)}');
                      // controller.updateRecoupmentDescription(index, controller.recoupmentDetails[index].descriptionController.value.text);
                    },
                    maxLines: 4,
                    fillColor: AppColors.disableButtonColor,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.dividerColor, width: 1.w),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    errorStyle: errorTextStyle.copyWith(fontSize: 16.sp),
                    textStyle: interTextStyle.copyWith(color: AppColors.whiteColor, fontSize: 16.sp),
                    keyboardType: TextInputType.text,
                    hintText: 'disHere'.tr,
                    hintStyle: interTextStyle.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.all(12.w),
                  ),
                ],
              ),
            ),
          ],
          title: Text(
            'recoupment'.tr + ' ${index + 1}',
            style: interTextStyle.copyWith(
              fontSize: 18.0.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppColors.disableButtonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      ),
    );
  }

  Widget addRecoupableButton({required onAdd}) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: onAdd,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: AppColors.whiteColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
          ),
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(
            'addRecoupable'.tr,
            style: interTextStyle.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
            ),
          ),
        )
      ],
    );
  }

  void showCollaboratorsBottomSheet(selectedCollabIndex) {
    Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: const Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: GestureDetector(
            onTap: () => disposeKeyboard(),
            child: Container(
              height: Get.height * 0.88,
              decoration: const BoxDecoration(
                color: Color(0xFF1D2335),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 16.0.h),
                  Container(
                    height: 5.0.h,
                    width: 40.0.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0D5DD).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'selectFromCollaborators'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.0.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Icon(Icons.close_rounded, size: 24.0, color: AppColors.whiteColor),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: 20.w, right: 20.w),
                      child: PagedListView<int, Users>(
                        pagingController: controller.contactPagingController,
                        physics: const BouncingScrollPhysics(),
                        builderDelegate: PagedChildBuilderDelegate<Users>(
                          itemBuilder: (context, user, index) => collaboratorsTile(
                            showAdd: false,
                            profileImage: user.avatarUrl ?? AppImages.profileCollaborator,
                            name: user.displayName ?? '',
                            email: user.emailAddresses?[0].address ?? '',
                            isAdded: controller.searchedCollaboratorList.any((collab) => collab['id'] == user.id && collab['isAdded'] == true),
                            onSelect: () async {
                              controller.selectedRecoupableList[selectedCollabIndex] = Recoupable(
                                entity: 'recoupable',
                                amount: controller.selectedRecoupableList[selectedCollabIndex].amount,
                                // amount: double.parse(controller.amountController.value.text.isEmpty ? '0.0' : controller.amountController.value.text),
                                balance: 0.0,
                                maximumTake: controller.selectedRecoupableList[selectedCollabIndex].maximumTake,
                                takeMethod: 'AsRate',
                                description: controller.selectedRecoupableList[selectedCollabIndex].description,
                                from: ActivatedBy(
                                  userAccountId: await storage.readString(StorageKey.accountId) ?? '',
                                  role: 'Creator',
                                ),
                                to: ActivatedBy(
                                  userAccountId: user.userId,
                                  role: 'Artist',
                                  avatarUrl: user.avatarUrl ?? '',
                                  email: user.emailAddresses![0].address ?? 'NaN',
                                  knownName: user.knownName ?? 'NaN',
                                ),
                                descriptionController: controller.selectedRecoupableList[selectedCollabIndex].descriptionController,
                                amountController: controller.selectedRecoupableList[selectedCollabIndex].amountController,
                                percentageController: controller.selectedRecoupableList[selectedCollabIndex].percentageController,
                              );
                              log('Recoupable data ----- ${jsonEncode(controller.selectedRecoupableList)}');
                              // controller.toggleSelected(selectedCollabIndex, index);
                              Get.back();
                            },
                            onAdd: () {},
                            onRemove: () {},
                          ),
                          firstPageErrorIndicatorBuilder: (context) => Center(
                            child: Text(
                              'errorLoadingContacts'.tr,
                              style: interTextStyle.copyWith(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          noItemsFoundIndicatorBuilder: (context) => Center(
                            child: Text(
                              'noContactsFound'.tr,
                              style: interTextStyle.copyWith(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget collaboratorsList({required name, required email, required profileImage, required onClose}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: listTile(
              spaceTitleSubTitle: 0.0,
              spaceSubTitleThreeLine: 0.0,
              title: Text(name,
                  style: interTextStyle.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.0.sp,
                    color: AppColors.whiteColor,
                  )),
              subTitle: Text(email,
                  style: interTextStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.0.sp,
                    color: AppColors.secondaryTextColor,
                  )),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Image.network(
                  'https://i.pravatar.cc/150?img=1',
                  width: 40.0.w,
                  height: 40.0.h,
                  // fit: BoxFit.cover,
                ),
              ),
              trailing: IconButton(
                icon: Icon(
                  Icons.close,
                  color: AppColors.iconCloseColor,
                ),
                onPressed: onClose,
              )),
        ),
        Divider(
          color: AppColors.whiteColor.withOpacity(0.1),
        ),
      ],
    );
  }
}
