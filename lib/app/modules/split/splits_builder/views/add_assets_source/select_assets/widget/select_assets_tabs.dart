import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/split/splits_builder/controllers/splits_builder_controller/splits_builder_controller.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

// Format view count (e.g., 1000 -> 1K, 1000000 -> 1M)
String formatViewCount(int? count) {
  if (count == null || count <= 0) {
    return '0' + 'views'.tr;
  }

  if (count >= 1000000000) {
    return '${(count / 1000000000).toStringAsFixed(1)}B' + 'views'.tr;
  } else if (count >= 1000000) {
    return '${(count / 1000000).toStringAsFixed(1)}M' + 'views'.tr;
  } else if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)}K' + 'views'.tr;
  } else {
    return '$count' + 'views'.tr;
  }
}

String formatDuration(int? durationMilliseconds) {
  if (durationMilliseconds == null || durationMilliseconds <= 0) {
    return '00:00';
  }

  int totalSeconds = (durationMilliseconds / 1000).floor();

  int hours = totalSeconds ~/ 3600;
  int minutes = (totalSeconds % 3600) ~/ 60;
  int seconds = totalSeconds % 60;

  String hoursStr = hours > 0 ? hours.toString().padLeft(2, '0') + ':' : '';
  String minutesStr = minutes.toString().padLeft(2, '0');
  String secondsStr = seconds.toString().padLeft(2, '0');

  // Return formatted time string
  return "$hoursStr$minutesStr:$secondsStr";
}

// Helper widget for loading indicator
Widget _buildLoadMoreIndicator() {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 16.0),
    alignment: Alignment.center,
    child: CircularProgressIndicator(
      color: AppColors.buttonColor,
      strokeWidth: 2.0,
    ),
  );
}

// Helper function to build list item
Widget _buildListItem(SplitsBuilderController controller, var tabData) {
  return Obx(
    () => Container(
      margin: EdgeInsets.only(bottom: 8.0.h),
      padding: EdgeInsets.all(8.0.h),
      decoration: controller.selectedId.contains(tabData?.id)
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: AppColors.buttonColor),
              color: AppColors.buttonColor.withOpacity(0.2),
            )
          : BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: Colors.transparent),
              color: Colors.transparent,
            ),
      child: listTile(
          leading: Stack(
            children: [
              Container(
                height: 75.h,
                width: 115.w,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: networkImage(
                    imageUrl: tabData.externalImages?[0].url ?? '',
                  ),
                ),
              ),
              Positioned(
                bottom: 2.0,
                right: 4.0,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1, horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Text(
                    formatDuration(tabData.durationMilliseconds),
                    style: interTextStyle.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.backgroundColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  tabData?.title ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: interTextStyle.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    color: AppColors.whiteColor,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(width: 10.0),
              SizedBox(
                height: 30.0,
                width: 30.0,
                child: Checkbox(
                  value: controller.selectedId.contains(tabData?.id),
                  onChanged: (value) {
                    if (controller.selectedId.contains(tabData?.id)) {
                      controller.selectedId.remove(tabData?.id);
                    } else {
                      controller.selectedId.add(tabData?.id);
                    }
                  },
                  activeColor: AppColors.whiteColor,
                  side: BorderSide(width: 2, color: AppColors.dividerColor),
                  checkColor: AppColors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          subTitle: Text(
            tabData.parentPortfolioItemIds?[0].title ?? '-',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
            ),
          ),
          threeLine: Text(
            formatViewCount(tabData.viewCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              color: AppColors.secondaryTextColor,
            ),
          ),
          spaceLeadingTitle: 10.0,
          spaceTitleSubTitle: 0,
          spaceSubTitleThreeLine: 0),
    ),
  );
}

Widget allTab(SplitsBuilderController controller) {
  return NotificationListener<ScrollNotification>(
    onNotification: (ScrollNotification scrollInfo) {
      if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
        // User has reached the end of the list, load more items
        controller.loadMoreItems();
      }
      return true;
    },
    child: ListView.builder(
        itemCount: controller.filteredPortfolioItems.value.length + (controller.isLoadingMore.value && controller.hasMoreItems.value ? 1 : 0),
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 10.0, bottom: 20.0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index >= controller.filteredPortfolioItems.value.length) {
            return _buildLoadMoreIndicator();
          }

          var tabData = controller.filteredPortfolioItems.value[index];
          return _buildListItem(controller, tabData);
        }),
  );
}

Widget videosTab(SplitsBuilderController controller) {
  return NotificationListener<ScrollNotification>(
    onNotification: (ScrollNotification scrollInfo) {
      if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
        // User has reached the end of the list, load more items
        controller.loadMoreItems();
      }
      return true;
    },
    child: ListView.builder(
        itemCount: controller.filteredPortfolioItems.value.length + (controller.isLoadingMore.value && controller.hasMoreItems.value ? 1 : 0),
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 10.0, bottom: 20.0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index >= controller.filteredPortfolioItems.value.length) {
            return _buildLoadMoreIndicator();
          }

          var tabData = controller.filteredPortfolioItems.value[index];
          return _buildListItem(controller, tabData);
        }),
  );
}

Widget shortsTab(SplitsBuilderController controller) {
  return NotificationListener<ScrollNotification>(
    onNotification: (ScrollNotification scrollInfo) {
      if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
        // User has reached the end of the list, load more items
        controller.loadMoreItems();
      }
      return true;
    },
    child: ListView.builder(
        itemCount: controller.filteredPortfolioItems.value.length + (controller.isLoadingMore.value && controller.hasMoreItems.value ? 1 : 0),
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 10.0, bottom: 20.0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index >= controller.filteredPortfolioItems.value.length) {
            return _buildLoadMoreIndicator();
          }

          var tabData = controller.filteredPortfolioItems.value[index];
          return _buildListItem(controller, tabData);
        }),
  );
}

Widget liveStreamsTab(SplitsBuilderController controller) {
  return NotificationListener<ScrollNotification>(
    onNotification: (ScrollNotification scrollInfo) {
      if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
        // User has reached the end of the list, load more items
        controller.loadMoreItems();
      }
      return true;
    },
    child: ListView.builder(
        itemCount: controller.filteredPortfolioItems.value.length + (controller.isLoadingMore.value && controller.hasMoreItems.value ? 1 : 0),
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 10.0, bottom: 20.0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index >= controller.filteredPortfolioItems.value.length) {
            return _buildLoadMoreIndicator();
          }

          var tabData = controller.filteredPortfolioItems.value[index];
          return _buildListItem(controller, tabData);
        }),
  );
}
