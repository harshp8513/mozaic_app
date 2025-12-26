import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/split/add_collaborators/contollers/add_collaborators_controller.dart';
import 'package:mozaic/app/modules/split/add_recoupment/widget/common_widget.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class AddCollaboratorsView extends StatefulWidget {
  const AddCollaboratorsView({super.key});

  @override
  State<AddCollaboratorsView> createState() => _AddCollaboratorsViewState();
}

class _AddCollaboratorsViewState extends State<AddCollaboratorsView> {
  AddCollaboratorsController controller = Get.put(AddCollaboratorsController());
  final storage = Get.find<StorageService>();
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AddCollaboratorsView');
    controller.contactPagingController.addPageRequestListener((pageKey) {
      if (controller.isSearchActive.isFalse) controller.getContacts(pageKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              padding: EdgeInsets.only(
                top: Platform.isAndroid ? 10.0 : 10.0,
                right: 20.w,
                left: 20.w,
              ),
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
                'addCollaborators'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              trailingWidget: const SizedBox(
                height: 30.0,
                width: 30.0,
              ),
              bottomSafeArea: false,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    searchField(
                      controller: controller.collaboratorsSearchController.value,
                      onChanged: (value) {
                        controller.searchList(value);
                      },
                    ),
                    Obx(() => controller.splitAddedCollaboratorList.length > 0 ? _buildTopCollaborators() : SizedBox()),
                    SizedBox(height: 20.0),
                    Obx(
                      () => controller.searchString.isNotEmpty
                          ? Container()
                          : Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 20.0.h),
                                  Text(
                                    'topCollaborators'.tr,
                                    style: interTextStyle.copyWith(
                                      color: AppColors.whiteColor,
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    SizedBox(height: 16.0),
                    Obx(
                      () => controller.isLoading.value
                          ? const Expanded(
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : controller.searchedCollaboratorList.length > 0 || controller.searchString.isEmpty
                              ? Expanded(
                                  child: PagedListView<int, Users>(
                                    pagingController: controller.contactPagingController,
                                    physics: const BouncingScrollPhysics(),
                                    builderDelegate: PagedChildBuilderDelegate<Users>(
                                      itemBuilder: (context, user, index) {
                                        final isUserAlreadyAdded = controller.splitAddedCollaboratorList.any(
                                          (item) => item.to!.userAccountId == user.userId && item.isAdded == true,
                                        );
                                        return collaboratorsTile(
                                          profileImage: user.avatarUrl ?? AppImages.profileCollaborator,
                                          name: user.displayName ?? '',
                                          email: user.emailAddresses?[0].address ?? '',
                                          isAdded: isUserAlreadyAdded,
                                          // isAdded: controller.searchedCollaboratorList.any((collab) => collab['id'] == user.id && collab['isAdded'] == true),
                                          onAdd: () async {
                                            // if (user.isAdded == null || user.isAdded == false) {
                                            //   controller.splitAddedUserList.add(user);
                                            //   controller.splitAddedCollaboratorList.add(
                                            //     TentacledDescendent(
                                            //       entity: 'flat-rate',
                                            //       rate: 0.0,
                                            //       description: '-',
                                            //       isAdded: true,
                                            //       from: ActivatedBy(
                                            //         userAccountId: await storage.readString(StorageKey.accountId) ?? '',
                                            //         role: 'Creator',
                                            //       ),
                                            //       to: ActivatedBy(
                                            //         userAccountId: user.userId,
                                            //         avatarUrl: user.avatarUrl ?? '',
                                            //         email: user.emailAddresses![0].address ?? 'NaN',
                                            //         knownName: user.knownName ?? 'NaN',
                                            //         role: 'Collaborator',
                                            //       ),
                                            //     ),
                                            //   );
                                            //   user.isAdded = true;
                                            //   setState(() {});
                                            //   log('Added collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                            //   log('Added user ----- ${jsonEncode(controller.splitAddedUserList)}');
                                            // }
                                            bool isAlreadyAdded = controller.splitAddedCollaboratorList.any(
                                              (item) => item.to!.userAccountId == user.userId,
                                            );

                                            if (!isAlreadyAdded) {
                                              controller.splitAddedCollaboratorList.add(
                                                TentacledDescendent(
                                                  entity: 'flat-rate',
                                                  rate: 0.0,
                                                  description: '-',
                                                  isAdded: true,
                                                  from: ActivatedBy(
                                                    userAccountId: await storage.readString(StorageKey.accountId) ?? '',
                                                    role: 'Creator',
                                                  ),
                                                  to: ActivatedBy(
                                                    userAccountId: user.userId,
                                                    avatarUrl: user.avatarUrl ?? '',
                                                    email: user.emailAddresses![0].address ?? 'NaN',
                                                    knownName: user.knownName ?? 'NaN',
                                                    role: 'Collaborator',
                                                  ),
                                                ),
                                              );
                                              setState(() {});
                                              log('Added collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                            }
                                            // controller.toggleSelected(index);
                                          },
                                          onRemove: () {
                                            // if (user.isAdded == true) {
                                            //   final elementsToRemove = <TentacledDescendent>[];
                                            //   for (var element in controller.splitAddedCollaboratorList) {
                                            //     if (user.userId == element.to!.userAccountId) {
                                            //       user.isAdded = false;
                                            //       controller.splitAddedUserList.remove(user);
                                            //       elementsToRemove.add(element);
                                            //     }
                                            //   }
                                            //   controller.splitAddedCollaboratorList.removeWhere((element) => elementsToRemove.contains(element));
                                            //   setState(() {});
                                            //   log('After remove collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                            //   log('After remove user ----- ${jsonEncode(controller.splitAddedUserList)}');
                                            // }
                                            for (var element in controller.splitAddedCollaboratorList) {
                                              if (element.to!.userAccountId == user.userId) {
                                                element.isAdded = false;
                                              }
                                            }
                                            controller.splitAddedCollaboratorList.removeWhere(
                                              (element) => element.to!.userAccountId == user.userId,
                                            );
                                            setState(() {});
                                            log('After remove collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                            // controller.toggleSelected(index);
                                          },
                                        );
                                      },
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
                                )
                              : controller.isDisplayInvite.value
                                  ? collaboratorsInviteTile(email: controller.searchString.value, onInvite: () {})
                                  : Center(
                                      child: Text(
                                        'collaboratorsNotFound'.tr,
                                        textAlign: TextAlign.center,
                                        style: interTextStyle.copyWith(
                                          fontSize: 16.0.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                    ),
                    SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Obx(() => CustomButton(
                    isDisable: true,
                    borderSide:
                        BorderSide(color: controller.splitAddedCollaboratorList.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor),
                    backgroundColor: controller.splitAddedCollaboratorList.length > 0 ? AppColors.buttonColor : AppColors.disableButtonColor,
                    height: 48.h,
                    onPressed: () async {
                      String accountID = await storage.readString(StorageKey.accountId) ?? '';
                      if (!controller.splitAddedCollaboratorList.any((element) => element.to!.userAccountId == accountID)) {
                        controller.splitAddedCollaboratorList.insert(0,
                          TentacledDescendent(
                            entity: 'flat-rate',
                            rate: 0.0,
                            description: '-',
                            isAdded: true,
                            from: ActivatedBy(
                              userAccountId: await storage.readString(StorageKey.accountId) ?? '',
                              role: 'Creator',
                            ),
                            to: ActivatedBy(
                              userAccountId: await storage.readString(StorageKey.accountId) ?? '',
                              avatarUrl:
                              '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${authService.user.value.accountId}?avatar-type=profile#',
                              email: authService.user.value.email ?? 'NaN',
                              knownName: '${authService.user.value.firstName} ${authService.user.value.lastName}',
                              role: 'Collaborator',
                            ),
                          ),
                        );
                      }
                      log('Added collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                      if (controller.splitAddedCollaboratorList.isNotEmpty) {
                        Get.toNamed('/recoupable-expenses-view');
                      }
                    },
                    buttonLabel: '',
                    child: Text(
                      controller.splitAddedCollaboratorList.isEmpty ? 'save'.tr :  'save'.tr + '(${controller.splitAddedCollaboratorList.length})',
                      style: interTextStyle.copyWith(
                        color: controller.splitAddedCollaboratorList.length > 0 ? AppColors.whiteColor : AppColors.disableFontColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0.sp,
                      ),
                    ),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCollaborators() {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'alreadyBeenAdded'.tr,
            style: interTextStyle.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 90.0.h,
            child: Obx(
              () => ListView.builder(
                itemCount: controller.splitAddedCollaboratorList.length,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(right: 20.0),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(50.0),
                            child: networkImage(
                              imageUrl: controller.splitAddedCollaboratorList[index].to!.avatarUrl ?? '',
                              height: 56.0,
                              width: 56.0,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                // if (controller.splitAddedUserList[index].isAdded == true) {
                                //   final elementsToRemove = <TentacledDescendent>[];
                                //   final userToRemove = controller.splitAddedUserList[index];
                                //   userToRemove.isAdded = false;
                                //   for (var element in controller.splitAddedCollaboratorList) {
                                //     if (userToRemove.userId == element.to!.userAccountId) {
                                //       elementsToRemove.add(element);
                                //     }
                                //   }
                                //   controller.splitAddedUserList.remove(userToRemove);
                                //   controller.splitAddedCollaboratorList.removeWhere((element) => elementsToRemove.contains(element));
                                //   setState(() {});
                                //   log('After remove collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                //   log('After remove user ----- ${jsonEncode(controller.splitAddedUserList)}');
                                // }
                                if (controller.splitAddedCollaboratorList[index].isAdded == true) {
                                  final collaboratorToRemove = controller.splitAddedCollaboratorList[index];
                                  collaboratorToRemove.isAdded = false;
                                  controller.splitAddedCollaboratorList.removeAt(index);
                                  setState(() {});
                                  log('After remove collab ----- ${jsonEncode(controller.splitAddedCollaboratorList)}');
                                }
                                // controller.removeAddedCollab(index);
                              },
                              child: Container(
                                height: 20.0,
                                width: 20.0,
                                decoration: BoxDecoration(
                                  color: Color(0xFF2A334C),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Color(0xFF1D2335),
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 14.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.0),
                      SizedBox(
                        width: 60.0.w,
                        child: Text(
                          controller.splitAddedCollaboratorList[index].to!.knownName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                            fontSize: 15.0.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(color: AppColors.whiteColor.withOpacity(0.2)),
        ],
      ),
    );
  }

  Widget searchField({
    required void Function(String) onChanged,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      cursorColor: Colors.white,
      keyboardType: TextInputType.text,
      style: interTextStyle.copyWith(
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0),
        ),
        hintText: 'search'.tr,
        hintStyle: interTextStyle.copyWith(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.w500,
          color: Color(0xFF747C91),
        ),
        prefixIcon: const Icon(CupertinoIcons.search),
        prefixIconColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.focused) ? Colors.white : Colors.grey),
        contentPadding: EdgeInsets.fromLTRB(6.0.w, 8.0.h, 6.0.w, 8.0.h),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0.w),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF364670)),
          borderRadius: BorderRadius.circular(8.0.w),
        ),
      ),
      onChanged: onChanged,
    );
  }

  Widget collaboratorsInviteTile({
    required String email,
    required void Function() onInvite,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        color: AppColors.disableButtonColor,
      ),
      padding: EdgeInsets.all(16.0),
      child: listTile(
        leading: Container(
          alignment: Alignment.center,
          height: 40.0.h,
          width: 40.0.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50.0),
            gradient: LinearGradient(
              colors: [
                Color(0xFF9025FC),
                Color(0xFF42E9FF),
              ],
              stops: [0.0, 1.0],
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
            ),
          ),
          child: Text(
            controller.searchString.value[0].toUpperCase(),
            style: interTextStyle.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.whiteColor,
            ),
          ),
        ),
        title: Text(
          email,
          style: interTextStyle.copyWith(color: AppColors.whiteColor, fontSize: 14.0.sp, fontWeight: FontWeight.w600),
        ),
        trailing: GestureDetector(
          onTap: onInvite,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50.0),
              border: Border.all(color: AppColors.whiteColor, width: 1.0),
            ),
            child: Center(
              child: Text(
                'invite'.tr,
                style: interTextStyle.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 14.0.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        spaceLeadingTitle: 8.0,
        spaceTitleSubTitle: 0.0,
        spaceSubTitleThreeLine: 0.0,
      ),
    );
  }
}
