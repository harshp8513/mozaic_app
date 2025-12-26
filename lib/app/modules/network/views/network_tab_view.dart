import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/network/controllers/network_tab_controller.dart';
import 'package:mozaic/app/modules/network/widgets/network_tab_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/shimmer/contact_view_shimmer.dart';

class NetworkTabView extends StatefulWidget {
  const NetworkTabView({super.key});

  @override
  State<NetworkTabView> createState() => _NetworkTabViewState();
}

class _NetworkTabViewState extends State<NetworkTabView> {
  NetworkTabController controller = Get.put(NetworkTabController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'NetworkTabView');
    controller.contactPagingController.addPageRequestListener((pageKey) {
      controller.getContacts(pageKey);
    });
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
              child: Column(
                children: [
                  SizedBox(height: 20.0.h),
                  networkTabAppBar(onTap: () {
                    Get.toNamed('/invitation-view')!.then((value) {
                      controller.contactPagingController.refresh();
                    });
                  }),
                  SizedBox(height: 20.0.h),
                  Obx(
                    () => searchField(
                      controller: controller.currentIndex.value == 0
                          ? controller.contactSearchController.value
                          : controller.invitesSearchController.value,
                      onChanged: (value) {
                        controller.contactSearchData.clear();
                        controller.inviteSearchData.clear();
                        if (controller.currentIndex.value == 0) {
                          if (value.isNotEmpty) {
                            controller.isContactSearchEnable.value = true;
                          } else {
                            controller.isContactSearchEnable.value = false;
                          }
                          controller.contactPagingController.itemList!.forEach((element) {
                            if ((element.knownName).toString().toLowerCase().contains(value.toLowerCase()) ||
                                (element.firstName).toString().toLowerCase().contains(value.toLowerCase()) ||
                                (element.lastName).toString().toLowerCase().contains(value.toLowerCase()) ||
                                (element.emailAddresses![0].address!.toLowerCase().contains(value.toLowerCase()))) {
                              controller.contactSearchData.add(element);
                            }
                          });
                        } else {
                          if (value.isNotEmpty) {
                            controller.isInviteSearchEnable.value = true;
                          } else {
                            controller.isInviteSearchEnable.value = false;
                          }
                          controller.invitesPagingController.itemList!.forEach((element) {
                            if ((element.invitingContact!.knownName)
                                    .toString()
                                    .toLowerCase()
                                    .contains(value.toLowerCase()) ||
                                (element.invitingContact!.email!.toLowerCase().contains(value.toLowerCase()))) {
                              controller.inviteSearchData.add(element);
                            }
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(height: 16.0.h),
                  Expanded(
                    child: Obx(
                      () => controller.isContactSearchEnable.value
                          ? controller.contactSearchData.isNotEmpty
                          ? ListView.builder(
                        itemCount: controller.contactSearchData.length,
                        padding: EdgeInsets.symmetric(horizontal: 24.0),
                        physics:
                        controller.contactSearchData.length == 0 ? null : BouncingScrollPhysics(),
                        itemBuilder: (context, index) => _contractsView(
                          avatar: controller.contactSearchData[index].avatarUrl ?? '',
                          name: controller.contactSearchData[index].knownName!.isEmpty ||
                              controller.contactSearchData[index].knownName == null
                              ? controller.contactSearchData[index].emailAddresses![0].address!
                              : controller.contactSearchData[index].knownName!,
                          emailAddress:
                          controller.contactSearchData[index].emailAddresses![0].address != null
                              ? controller.contactSearchData[index].emailAddresses![0].address!
                              : '',
                          isInvited: controller.contactSearchData[index].contactStatus!,
                          onTap: () {
                            disposeKeyboard();
                            Get.toNamed(
                              '/contact-detail-view',
                              arguments: [controller.contactSearchData[index]],
                            );
                          },
                        ),
                      )
                          : Center(
                        child: Text(
                          'Contacts not found!',
                          textAlign: TextAlign.center,
                          style: interTextStyle.copyWith(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      )
                          : RefreshIndicator(
                        onRefresh: () async {
                          controller.contactPagingController.refresh();
                        },
                        child: PagedListView.separated(
                          pagingController: controller.contactPagingController,
                          padding: EdgeInsets.symmetric(horizontal: 24.0),
                          physics: (controller.contactPagingController.itemList == null ||
                              controller.contactPagingController.itemList?.length == 0)
                              ? null
                              : BouncingScrollPhysics(),
                          builderDelegate: PagedChildBuilderDelegate<Users>(
                            firstPageProgressIndicatorBuilder: (context) => SizedBox(
                              height: 50.0,
                              width: 50.0,
                              child: const ContactViewShimmer(),
                            ),
                            noItemsFoundIndicatorBuilder: (context) => Center(
                              child: Text(
                                'Contacts not found!',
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
                                'Contacts not found!',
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
                            itemBuilder: (context, item, index) => _contractsView(
                              avatar: item.avatarUrl ?? '',
                              name: item.knownName!.isEmpty || item.knownName == null
                                  ? item.emailAddresses![0].address ?? ''
                                  : item.knownName!,
                              emailAddress: item.emailAddresses![0].address != null
                                  ? item.emailAddresses![0].address!
                                  : '',
                              isInvited: item.contactStatus!,
                              onTap: () {
                                disposeKeyboard();
                                Get.toNamed(
                                  '/contact-detail-view',
                                  arguments: [item],
                                );
                              },
                            ),
                          ),separatorBuilder: (context, index) => SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavLine(),
          ],
        ),
      ),
    );
  }

  _contractsView({
    required String avatar,
    required String name,
    required String emailAddress,
    required String isInvited,
    required void Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.0),
        margin: EdgeInsets.only(bottom: 8.0),
        decoration: BoxDecoration(
          color: Color(0xFF2A334C),
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: listTile(
          leading: Container(
            height: 45.0.h,
            width: 45.0.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: networkImage(
              imageUrl: avatar,
              boxFit: BoxFit.cover,
            ),
          ),
          title: Text(
            capitalizeUsername(name),
            maxLines: 1,
            style: interTextStyle.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16.0.sp,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          subTitle: Row(
            children: [
              Expanded(
                child: Text(
                  emailAddress,
                  maxLines: 1,
                  style: interTextStyle.copyWith(
                    color: AppColors.secondaryTextColor,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0.sp,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              isInvited == 'invited' // undefinded, rejected, accepted, invited
                  ? Container(
                      padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 14.0),
                      decoration: BoxDecoration(
                        color: Color(0xFF31E1F9),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Text(
                        'Invited',
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.0.sp,
                          color: Color(0xFF171725),
                        ),
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
          spaceLeadingTitle: 8.0,
          spaceTitleSubTitle: 4.0,
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.contactPagingController.dispose();
    super.dispose();
  }
}