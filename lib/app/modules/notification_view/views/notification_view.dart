import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/shimmer/notification_view_shimmer.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_images.dart';
import '../../../data/global_constant.dart';
import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../../models/notificationsmodel.dart';
import '../../../widgets/custom_network_image_widget.dart';
import '../controllers/notification_view_controller.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> with SingleTickerProviderStateMixin {
  final controller = Get.put(NotificationViewController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'NotificationView');
    controller.pagingController.addPageRequestListener((pageKey) {
      controller.getNotifications(pageKey);
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        // if (controller.filterIndex.value == 2) {
        controller.loadMoreFilteredItems();
        // }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          SafeArea(
            child: Obx(
              () => Column(
                children: [
                  CustomAppBar(
                    isLeadingWidget: true,
                    isMiddleWidget: true,
                    isTrailingWidget: true,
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
                      'notifications'.tr,
                      style: interTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                    ),
                    trailingWidget: Theme(
                      data: Theme.of(context).copyWith(
                        highlightColor: Colors.transparent,
                        splashColor: Colors.transparent,
                      ),
                      child: PopupMenuButton<int>(
                        initialValue: controller.filterIndex.value,
                        constraints: BoxConstraints.expand(width: 150.w, height: 120.h),
                        offset: Offset(0, 56),
                        icon: SizedBox(
                          height: 24.w,
                          width: 24.w,
                          child: Image.asset(
                            AppImages.filterPng,
                            fit: BoxFit.fill,
                          ),
                        ),
                        color: AppColors.disableButtonColor,
                        onSelected: (int index) {
                          controller.filterIndex.value = index;
                          if (index == 2) {
                            controller.filterNotifications.value =
                                controller.pagingController.itemList!.where((element) => element.isRead == false).toList();
                          }
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Color(0xFF364670),
                            width: 3.0,
                          ),
                        ),
                        itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
                          PopupMenuItem<int>(
                            value: 1,
                            child: controller.filterIndex == 1
                                ? Container(
                                    padding: EdgeInsets.only(left: 10, top: 6, bottom: 6),
                                    width: 130.w,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.rectangle, color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(8.0)),
                                    child: Text(
                                      'al'.tr,
                                      style: interTextStyle.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Text(
                                      'al'.tr,
                                      style: interTextStyle.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.secondaryTextColor,
                                      ),
                                    ),
                                  ),
                          ),
                          PopupMenuItem<int>(
                            value: 2,
                            child: controller.filterIndex == 2
                                ? Container(
                                    padding: EdgeInsets.only(left: 10, top: 6, bottom: 6),
                                    width: 130.w,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.rectangle, color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(8.0)),
                                    child: Text(
                                      'unread'.tr,
                                      style: interTextStyle.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Text(
                                      'unread'.tr,
                                      style: interTextStyle.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.secondaryTextColor,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.0.h),
                  Expanded(
                    child: controller.filterIndex == 1
                        ? RefreshIndicator(
                            onRefresh: () async {
                              controller.pagingController.refresh();
                            },
                            child: PagedListView.separated(
                              pagingController: controller.pagingController,
                              padding: EdgeInsets.symmetric(horizontal: 20),
                              separatorBuilder: (context, index) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: Divider(color: Color(0xFF364670)),
                              ),
                              physics: BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                              builderDelegate: PagedChildBuilderDelegate<NotificationsModel>(
                                firstPageProgressIndicatorBuilder: (context) => SizedBox(
                                  height: 50.0,
                                  width: 50.0,
                                  child: const NotificationViewShimmer(),
                                ),
                                noItemsFoundIndicatorBuilder: (context) => Center(
                                  child: Text(
                                    'notificationNotFound'.tr,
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
                                    'notificationNotFound'.tr,
                                    textAlign: TextAlign.center,
                                    style: interTextStyle.copyWith(
                                      fontSize: 16.0.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                newPageProgressIndicatorBuilder: (context) => Center(child: CircularProgressIndicator()),
                                itemBuilder: (context, item, index) {
                                  return _notificationCard(
                                    onTap: () {
                                      // Get.toNamed(Routes.SPLIT_DETAIL_VIEW);
                                      // Get.toNamed(Routes.SPLIT_BUILDER_VIEW);
                                      if (item.dataType == 'payment') {
                                        if (item.dataId != null) {
                                          Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [true, item.dataId]);
                                        }
                                      }
                                      controller.putReadNotifications(item, index).then((success) {
                                        if (success) {
                                          item.isRead = true;
                                          controller.filterNotifications.value =
                                              controller.pagingController.itemList!.where((element) => element.isRead == false).toList();
                                        }
                                      });
                                    },
                                    isRead: item.isRead!,
                                    message: item.message!,
                                    dateTime: formatDate(item.createdAt!.toLocal()),
                                    dateTimeConvertToAgo: convertToAgo(item.createdAt!.toLocal()),
                                    index: index,
                                    avatar: item.iconUrl.toString(),
                                  );
                                },
                              ),
                            ),
                          )
                        : controller.notifications.length < GlobalConstant.pageLimit && controller.filterNotifications.length < 1
                            ? Center(
                                child: Text(
                                'notificationNotFound'.tr,
                                textAlign: TextAlign.center,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.0.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ))
                            : RefreshIndicator(
                                onRefresh: () async {
                                  controller.pagingController.refresh();
                                },
                                child: PagedListView.separated(
                                    pagingController: controller.pagingController,
                                    padding: EdgeInsets.symmetric(horizontal: 20),
                                    separatorBuilder: (context, index) => controller.pagingController.value.itemList![index].isRead == true
                                        ? SizedBox.shrink()
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                                            child: Divider(color: Color(0xFF364670)),
                                          ),
                                    physics: BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                                    builderDelegate: PagedChildBuilderDelegate<NotificationsModel>(
                                      firstPageProgressIndicatorBuilder: (context) => SizedBox(
                                        height: 50.0,
                                        width: 50.0,
                                        child: const NotificationViewShimmer(),
                                      ),
                                      noItemsFoundIndicatorBuilder: (context) => Center(
                                        child: Text(
                                          'notificationNotFound'.tr,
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
                                          'notificationNotFound'.tr,
                                          textAlign: TextAlign.center,
                                          style: interTextStyle.copyWith(
                                            fontSize: 16.0.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      newPageProgressIndicatorBuilder: (context) => Center(child: CircularProgressIndicator()),
                                      itemBuilder: (context, item, index) {
                                        if (item.isRead == true) {
                                          return SizedBox.shrink();
                                        } else {
                                          return _notificationCard(
                                            onTap: () {
                                              if (item.dataType == 'payment') {
                                                if (item.dataId != null) {
                                                  Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [true, item.dataId]);
                                                }
                                              }
                                              controller.putReadNotifications(item, index).then((success) {
                                                if (success) {
                                                  item.isRead = true;
                                                  controller.filterNotifications.value =
                                                      controller.pagingController.itemList!.where((element) => element.isRead == false).toList();
                                                }
                                              });
                                            },
                                            isRead: item.isRead!,
                                            message: item.message!,
                                            dateTime: formatDate(item.createdAt!.toLocal()),
                                            dateTimeConvertToAgo: convertToAgo(item.createdAt!.toLocal()),
                                            index: index,
                                            avatar: item.iconUrl.toString(),
                                          );
                                        }
                                      },
                                    ))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _notificationCard({
    required void Function()? onTap,
    required bool isRead,
    required String message,
    required String dateTime,
    required String dateTimeConvertToAgo,
    required String avatar,
    required int index,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        child: Column(
          children: [
            leadingTopListTile(
              leading: Container(
                height: 40.w,
                width: 40.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: networkImage(
                    imageUrl: avatar,
                  ),
                ),
              ),
              title: Text(
                message,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: interTextStyle.copyWith(
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryTextColor,
                ),
              ),
              subTitle: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateTime,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  Text(
                    dateTimeConvertToAgo,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.sp,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                ],
              ),
              trailing: isRead == false
                  ? Container(
                      height: 10.w,
                      width: 10.w,
                      child: Image.asset(
                        AppImages.ellipsePng,
                        fit: BoxFit.fill,
                      ),
                    )
                  : const SizedBox(),
              spaceTitleSubTitle: 4.0,
              spaceLeadingTitle: 8.0,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    controller.pagingController.dispose();
    super.dispose();
  }
}
