import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/requestcontactmodel.dart';
import 'package:mozaic/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:mozaic/app/modules/network/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/network/widgets/network_tab_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/shimmer/important_updates_view_shimmer.dart';

class ImportantUpdatesView extends StatefulWidget {
  const ImportantUpdatesView({super.key});

  @override
  State<ImportantUpdatesView> createState() => _ImportantUpdatesViewState();
}

class _ImportantUpdatesViewState extends State<ImportantUpdatesView> {
  final _c = Get.put(DashboardController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ImportantUpdateView');
    _c.impUpdatesController.addPageRequestListener((pageKey) {
      _c.getRequestContact(pageKey, isFromDetail: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                isLeadingWidget: true,
                isMiddleWidget: true,
                isTrailingWidget: true,
                padding: EdgeInsets.only(
                    left: 0,
                    right: 0,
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
                  'Important Updates',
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
                  _c.impUpdatesController.refresh();
                },
                child: PagedListView(
                  pagingController: _c.impUpdatesController,
                  builderDelegate:
                      PagedChildBuilderDelegate<UserRequestData>(
                    firstPageProgressIndicatorBuilder: (context) =>
                        SizedBox(
                      height: 50.0,
                      width: 50.0,
                      child: const ImportantUpdatesViewShimmer(),
                    ),
                    noItemsFoundIndicatorBuilder: (context) => Center(
                      child: Text(
                        'invitationNotFound'.tr,
                        textAlign: TextAlign.center,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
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
                    itemBuilder: (context, item, index) => invitesView(
                      avatar: item.avatarUrl ?? '',
                      name: _c.getInviterName(item.invitingContact),
                      emailAddress: 'byJoiningTheNetworkYouAreAllowing'.tr,
                      isAccepted: item.isAccepted ?? false,
                      isForImpUpdate: true,
                      acceptOnTap: () async {
                        _c
                            .acceptContact(
                          id: item.id!,
                          index: index,
                        )
                            .then((success) {
                          if (success) {
                            _c.getRequestContact(1);
                            _c.impUpdatesController.refresh();
                          }
                        });
                      },
                      declineOnTap: () {
                        invitationDeclineDialog(
                          cancelTap: () {
                            Get.back();
                          },
                          yesTap: () {
                            Get.back();
                            _c
                                .declineContact(
                              id: item.id!,
                              index: index,
                            )
                                .then((success) {
                              if (success) {
                                _c.getRequestContact(1);
                                _c.impUpdatesController.refresh();
                              }
                            });
                          },
                        );
                      },
                    ),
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
