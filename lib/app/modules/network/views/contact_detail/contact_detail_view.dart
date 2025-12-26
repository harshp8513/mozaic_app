import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/network/controllers/contact_detail_controller.dart';
import 'package:mozaic/app/modules/network/views/contact_detail/overview_tab.dart';
import 'package:mozaic/app/modules/network/views/contact_detail/payment_tab.dart';
import 'package:mozaic/app/modules/network/widgets/contact_detail_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/delegate_class.dart';

class ContactDetailView extends StatefulWidget {
  const ContactDetailView({super.key});

  @override
  State<ContactDetailView> createState() => _ContactDetailViewState();
}

class _ContactDetailViewState extends State<ContactDetailView> with SingleTickerProviderStateMixin {
  ContactDetailController controller = Get.put(ContactDetailController());
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ContactDetailView');
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        body: Column(
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: true,
              isTrailingWidget: true,
              bottomSafeArea: false,
              padding: EdgeInsets.only(
                top: 10.0.h,
                left: 20.w,
                right: 20.w,
                bottom: Platform.isAndroid ? 15.0.h : 0.h,
              ),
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
                'contact'.tr,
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
            SizedBox(height: 20.0.h),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: GetBuilder(
                          init: controller,
                          builder: (controller) {
                            return userContactDetail(
                              avatar: controller.userData.value.avatarUrl ?? '',
                              name: controller.userData.value.displayName ?? '',
                              email: controller.userData.value.emailAddresses![0].address ?? '',
                              status: controller.userData.value.contactStatus ?? 'invited',
                              img: controller.img ?? File(''),
                              avatarOnTap: () {
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return SimpleDialog(children: [
                                        Center(
                                          child: Text(
                                            'whereToChoose'.tr,
                                            style: interTextStyle.copyWith(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ]);
                                    });
                              },
                            );
                          }),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      floating: true,
                      delegate: Delegate(
                          contactTabBar(
                            controller: _tabController,
                            onTap: (index) {},
                            tabs: [
                              Tab(text: 'overview'.tr),
                              Tab(text: 'payments'.tr),
                            ],
                          ),
                          EdgeInsets.symmetric(horizontal: 20.0)),
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    OverviewTab(),
                    PaymentTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
