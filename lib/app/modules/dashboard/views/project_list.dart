import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/shimmer/project_list_view_shimmer.dart';

class ProjectListView extends StatefulWidget {
  const ProjectListView({super.key});

  @override
  State<ProjectListView> createState() => _ProjectListViewState();
}

class _ProjectListViewState extends State<ProjectListView> {
  final _c = Get.put(DashboardController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ProjectListView');
    // _c.projectListController.addPageRequestListener((pageKey) {
    //   _c.getContracts(pageKey);
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 0.0.w),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                isLeadingWidget: true,
                isMiddleWidget: true,
                isTrailingWidget: true,
                padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    bottom: Platform.isAndroid ? 20.0 : 0),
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
                  'projects'.tr,
                  style: interTextStyle.copyWith(
                      fontSize: 20.sp, fontWeight: FontWeight.w600),
                ),
                trailingWidget: SizedBox(
                  height: 30.w,
                  width: 30.w,
                ),
              ),
              SizedBox(height: 20.h),
              Expanded(
                  child: RefreshIndicator(
                onRefresh: () async {
                  _c.contractListHelper = RxList.empty();
                  _c.projectListController.refresh();
                },
                child: PagedListView(
                  pagingController: _c.projectListController,
                  physics: BouncingScrollPhysics(),
                  builderDelegate:
                      PagedChildBuilderDelegate<SimpleContractHelper>(
                    firstPageProgressIndicatorBuilder: (context) =>
                        SizedBox(
                      height: 50.0,
                      width: 50.0,
                      child: const ProjectListViewShimmer(),
                    ),
                    firstPageErrorIndicatorBuilder: (context) => Center(
                      child: Text(
                        'somethingWentWrongTryAgain'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    newPageProgressIndicatorBuilder: (context) =>
                        Center(child: CircularProgressIndicator()),
                    itemBuilder: (context, item, index) {
                      return splitsCard(
                        imageUrl: item.imageUrl,
                        title: item.title!,
                        isActive: item.isActive.value,
                        index: index,
                      );
                    },
                  ),
                ),
              ))
            ],
          ),
        ),
      ),
    );
  }
}
