import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/modules/splits/controllers/collabs_controller.dart';
import 'package:mozaic/app/modules/splits/views/owner_split_builder_view.dart';
import 'package:mozaic/app/modules/splits/views/split_detail_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/shimmer/splits_list_shimmer.dart';

class CollabsView extends StatefulWidget {
  const CollabsView({super.key});

  @override
  State<CollabsView> createState() => _CollabsViewState();
}

class _CollabsViewState extends State<CollabsView> with SingleTickerProviderStateMixin {
  final collabsController = Get.put(CollabsController());
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'CollabsView');
    collabsController.tabController = TabController(length: collabsController.tabList.length, vsync: this);
    collabsController.splitPagingController.addPageRequestListener((pageKey) {
      collabsController.getAllSplitsDetails(pageKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'splits'.tr,
          style: TextStyle(
            color: AppColors.whiteColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(
            CupertinoIcons.arrow_left,
          ),
        ),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.0, right: 20.0, bottom: 20.0),
        child: RefreshIndicator(
          onRefresh: () async {
            collabsController.splitPagingController.refresh();
          },
          child: PagedGridView(
            // showNoMoreItemsIndicatorAsGridChild: true,
            // showNewPageProgressIndicatorAsGridChild: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              // mainAxisSpacing: 16.0,
              childAspectRatio: 0.7.h,
            ),
            pagingController: collabsController.splitPagingController,
            physics: (collabsController.splitPagingController.itemList == null || collabsController.splitPagingController.itemList?.length == 0)
                ? null
                : BouncingScrollPhysics(),
            builderDelegate: PagedChildBuilderDelegate<SimpleSplit>(
              firstPageProgressIndicatorBuilder: (context) => SizedBox(
                height: 50.0,
                width: 50.0,
                child: SplitsListShimmer(
                  count: 8,
                ),
              ),
              noItemsFoundIndicatorBuilder: (context) => Center(
                child: Text(
                  'splitsNotFound'.tr,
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
                  'splitsNotFound'.tr,
                  textAlign: TextAlign.center,
                  style: interTextStyle.copyWith(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              itemBuilder: (context, item, index) {
                return GestureDetector(
                  onTap: () {
                    print('incomes :: splitData :: ${item.toJson()}');

                    if (authService.user.value.tenantId == item.owner!.userId && !item.isActive) {
                      Get.to(
                          () => OwnerSplitBuilderView(
                                isFromSelectSplit: true,
                                splitList: item,
                              ),);
                    } else {
                      // Get.toNamed(
                      //   Routes.SPLIT_DETAIL_VIEW,
                      //   arguments: {
                      //     // 'splitData': item,
                      //     'fromWhere': Routes.COLLABS_VIEW,
                      //     'contractId': item.contractId,
                      //   },
                      // );
                      Get.to(
                        SplitDetailView(
                          fromWhere: Routes.COLLABS_VIEW,
                          contractID: item.contractId,
                        ),
                      );
                    }
                    // Get.to(() => OwnerSplitBuilderView(
                    //   isFromSelectSplit: true,
                    //   splitList: item,
                    // ));
                    // Get.toNamed(Routes.SPLIT_DETAIL_VIEW, arguments: {'splitData': item, 'fromWhere': Routes.COLLABS_VIEW});
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15.0),
                        child: SizedBox(
                          height: 160.0.h,
                          width: 400.0.w,
                          child: Stack(
                            children: [
                              splitImage(
                                  imageUrl: collabsController.getImageUrl(contractId: item.contractId ?? ''),
                                  bearerToken: collabsController.bearerToken),
                              item.splitTiers!.isNotEmpty &&
                                      item.splitTiers![0].descendents!.isNotEmpty &&
                                      item.splitTiers![0].descendents![0].descendents!.isNotEmpty
                                  ? Container(
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8.0.w),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            width: 70.0.w,
                                            bottom: 8.0.w,
                                            right: 12.0.w,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                if (item.splitTiers![0].descendents![0].descendents!.length > 0)
                                                  for (int i = 0;
                                                      i <
                                                          (item.splitTiers![0].descendents![0].descendents!.length > 2
                                                              ? 2
                                                              : item.splitTiers![0].descendents![0].descendents!.length);
                                                      i++)
                                                    Container(
                                                      margin: EdgeInsets.symmetric(vertical: 0),
                                                      child: Align(
                                                          widthFactor: 0.5,
                                                          child: Container(
                                                            height: 30.0,
                                                            width: 30.0,
                                                            decoration: BoxDecoration(
                                                              shape: BoxShape.circle,
                                                              border: Border.all(
                                                                color: Colors.black,
                                                                width: 2.0,
                                                              ),
                                                            ),
                                                            child: networkImage(
                                                                borderRadius: BorderRadius.circular(15),
                                                                imageUrl:
                                                                    '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${item.splitTiers![0].descendents![0].descendents![i].to!.userAccountId}?avatar-type=profile#'),
                                                          )),
                                                    )
                                              ],
                                            ),
                                          ),
                                          if (item.splitTiers![0].descendents![0].descendents!.length > 2)
                                            Positioned(
                                              width: 20.0.w,
                                              bottom: 8.0.w,
                                              right: 14.0.w,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    margin: EdgeInsets.symmetric(vertical: 0),
                                                    child: Align(
                                                      widthFactor: 0.5,
                                                      child: CircleAvatar(
                                                        radius: 16.0.w,
                                                        backgroundColor: Colors.black,
                                                        child: CircleAvatar(
                                                          backgroundColor: Colors.white,
                                                          radius: 14.0.w,
                                                          child: Center(
                                                            child: Text(
                                                              '${item.splitTiers![0].descendents![0].descendents!.length - 2}+',
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 14.sp,
                                                                fontWeight: FontWeight.w600,
                                                                height: 0.5,
                                                                color: const Color(0xFF171725),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            )
                                        ],
                                      ),
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        // 'controller.allSplitsDetailsList[index].title',
                        item.title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: interTextStyle.copyWith(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${DateFormat('yMMMMd').format(item.startDate!)} - ${item.endDate ?? 'present'.tr}',
                        // 'date',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: interTextStyle.copyWith(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50.0),
                          border: Border.all(color: item.isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9)),
                          // border: Border.all(color: Color(0xFF5DFE98)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(5.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                // color: Color(0xFFD9D9D9).withOpacity(0.2),
                                color: item.isActive ?? false ? Color(0xFF5DFE98).withOpacity(0.2) : Color(0xFFD9D9D9).withOpacity(0.2),
                              ),
                              child: Container(
                                height: 6.0,
                                width: 6.0,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: item.isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                                  // color: Color(0xFFD9D9D9),
                                ),
                              ),
                            ),
                            SizedBox(width: 5.0),
                            Text(
                              !item.isActive!
                                  ? 'deActive'.tr
                                  : !item.isActive!
                                      ? 'inDraft'.tr
                                      : 'active'.tr,
                              style: interTextStyle.copyWith(
                                color: item.isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

// @override
// Widget build(BuildContext context) {
//   return WillPopScope(
//     onWillPop: () async {
//       return false;
//     },
//     child: Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Collabs',
//           style: TextStyle(
//             color: AppColors.whiteColor,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         leading: IconButton(
//           onPressed: () {
//             Get.back();
//           },
//           icon: Icon(
//             CupertinoIcons.arrow_left,
//           ),
//         ),
//         centerTitle: true,
//         surfaceTintColor: Colors.transparent,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20.0),
//         child: NestedScrollView(
//           headerSliverBuilder: (context, bool) {
//             return <Widget>[
//               SliverAppBar(
//                 titleSpacing: 0,
//                 automaticallyImplyLeading: false,
//                 toolbarHeight: 80.h,
//                 flexibleSpace: FlexibleSpaceBar(collapseMode: CollapseMode.parallax),
//                 floating: false,
//                 title: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(height: 10.0),
//                     listTile(
//                       title: CustomTextFormField(
//                         hintText: 'Search',
//                         controller: collabsController.searchController.value,
//                         prefixIcon: Icon(
//                           CupertinoIcons.search,
//                           size: 20.0.sp,
//                         ),
//                         contentPadding: EdgeInsets.only(left: 20.0, right: 10.0),
//                         errorBorder: errorBorder,
//                         focusedErrorBorder: focusedErrorBorder,
//                         textStyle: interTextStyle.copyWith(
//                           color: AppColors.whiteColor,
//                           fontSize: 16.0.sp,
//                           fontWeight: FontWeight.w500
//                         ),
//                       ),
//                       trailing: Padding(
//                         padding: EdgeInsets.only(left: 16.0.w),
//                         child: Obx(
//                           ()=> GestureDetector(
//                             onTap: (){
//                               collabsController.isSorted.value = !collabsController.isSorted.value;
//                             },
//                             child: Container(
//                               padding: EdgeInsets.all(8.0),
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: collabsController.isSorted.value ?  AppColors.buttonColor : AppColors.disableButtonColor,
//                               ),
//                               child: ImageIcon(
//                                 AssetImage(AppImages.icArrowUpDown),
//                                 size: 20.0,
//                                 color: AppColors.whiteColor,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       spaceTitleSubTitle: 0,
//                       spaceLeadingTitle: 0,
//                     ),
//                   ],
//                 ),
//               ),
//             ];
//           },
//           body: Stack(
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   TabBar(
//                     controller: collabsController.tabController,
//                     tabs: collabsController.tabList,
//                     indicatorSize: TabBarIndicatorSize.tab,
//                     labelStyle: interTextStyle.copyWith(
//                       fontWeight: FontWeight.w600,
//                       fontSize: 16.0.sp,
//                       color: AppColors.secondaryTextColor,
//                     ),
//                     labelPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     tabAlignment: TabAlignment.start,
//                     isScrollable: true,
//                     labelColor: AppColors.whiteColor,
//                     indicatorColor: AppColors.buttonColor,
//                     dividerColor: AppColors.dividerColor,
//                   ),
//                   SizedBox(height: 12.0.h),
//                   Obx(
//                     () => Expanded(
//                       child: TabBarView(
//                         controller: collabsController.tabController,
//                         children: [
//                           collabsController.isSplitsLoading.value == true
//                               ? SplitsListShimmer(
//                                   count: 8,
//                                 )
//                               : allCollabs(collabsController),
//                           collabsController.isSplitsLoading.value == true
//                               ? SplitsListShimmer(
//                                   count: 8,
//                                 )
//                               : allCollabs(collabsController),
//                           collabsController.isSplitsLoading.value == true
//                               ? SplitsListShimmer(
//                                   count: 8,
//                                 )
//                               : allCollabs(collabsController),
//                           collabsController.isSplitsLoading.value == true
//                               ? SplitsListShimmer(
//                                   count: 8,
//                                 )
//                               : allCollabs(collabsController),
//                           collabsController.isSplitsLoading.value == true
//                               ? SplitsListShimmer(
//                                   count: 8,
//                                 )
//                               : allCollabs(collabsController),
//                         ],
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 70.0.h),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     ),
//   );
// }
}
