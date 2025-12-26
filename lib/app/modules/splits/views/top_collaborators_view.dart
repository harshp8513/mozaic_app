import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/splits/controllers/top_collaborators_controller.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/shimmer/contact_view_shimmer.dart';

class TopCollaboratorsView extends StatefulWidget {
  const TopCollaboratorsView({super.key});

  @override
  State<TopCollaboratorsView> createState() => _TopCollaboratorsViewState();
}

class _TopCollaboratorsViewState extends State<TopCollaboratorsView> {
  late final TopCollaboratorsController _c;

  @override
  void initState() {
    super.initState();
    _c = Get.put(TopCollaboratorsController());
    FireBaseAnalytics.logEvent(page: 'TopCollaboratorsView');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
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
                        'topCollaborators'.tr,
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
                    SizedBox(height: 20.0.h),
                    Obx(
                      () => searchField(
                        controller: _c.collaboratorsSearchController.value,
                        onChanged: (value) {
                          setState(() {
                            _c.searchList(value);
                          });
                        },
                      ),
                    ),
                    SizedBox(height: 24.0.h),
                    Obx(() => _c.isCollaboratorsLoading.value == false
                        ? Expanded(
                            child: Obx(
                              () => (_c.isSearchActive.value && _c.searchedCollaboratorList.length > 0) || (_c.isSearchActive.value == false && _c.collaboratorList.length > 0)
                                  ? ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: _c.isSearchActive.value ? _c.searchedCollaboratorList.length : _c.collaboratorList.length,
                                      itemBuilder: (context, index) {
                                        var item = _c.isSearchActive.value ? _c.searchedCollaboratorList[index] : _c.collaboratorList[index];
                                        return Container(
                                          padding: EdgeInsets.all(16.0),
                                          margin: EdgeInsets.only(bottom: 8.0),
                                          decoration: BoxDecoration(
                                            color: AppColors.disableButtonColor,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              style: BorderStyle.solid,
                                              color: AppColors.dividerColor,
                                              width: 1.0.w, // assuming you're using flutter_screenutil
                                            ),
                                          ),
                                          child: listTile(
                                            spaceTitleSubTitle: 0.0,
                                            spaceSubTitleThreeLine: 0.0,
                                            title: Text(item.knownName!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: interTextStyle.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 16.0.sp,
                                                  color: AppColors.whiteColor,
                                                )),
                                            subTitle: Text(item.emailAddresses![0].address.toString(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: interTextStyle.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 14.0.sp,
                                                  color: AppColors.secondaryTextColor,
                                                )),
                                            leading: ClipRRect(
                                              borderRadius: BorderRadius.circular(100),
                                              child: Image.network(
                                                item.avatarUrl!,
                                                width: 40.0.w,
                                                height: 40.0.h,
                                                // fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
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
                          )
                        : Expanded(child: ContactViewShimmer())),
                  ],
                ),
              ),
            ),
          ],
        ),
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
}
