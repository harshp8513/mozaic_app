import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/network/controllers/contact_payment_detail_controller.dart';
import 'package:mozaic/app/modules/network/widgets/contact_payment_detail_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/flavors/build_config.dart';

import '../../../../data/global_constant.dart';

class ContactPaymentDetailView extends StatefulWidget {
  const ContactPaymentDetailView({super.key});

  @override
  State<ContactPaymentDetailView> createState() =>
      _ContactPaymentDetailViewState();
}

class _ContactPaymentDetailViewState extends State<ContactPaymentDetailView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ContactPaymentDetailView');
  }

  ContactPaymentDetailController controller =
      Get.put(ContactPaymentDetailController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomAppBar(
            isLeadingWidget: true,
            isMiddleWidget: false,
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
              '',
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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'transactionId'.tr +
                          ': ${controller.transactionDetail.value.shortID}',
                      style: interTextStyle.copyWith(
                        fontSize: 20.0.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
                    margin: EdgeInsets.only(left: 24.0, right: 24.0, top: 10.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: paymentStatusColor(
                          status: controller
                              .transactionDetail.value.paymentDisplayStatus!
                              .toLowerCase()),
                    ),
                    child: Text(
                      controller.transactionDetail.value.paymentDisplayStatus ??
                          '',
                      style: interTextStyle.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.0.h),
                  amountBox(
                    amount: controller
                        .transactionDetail.value.amount!.formattedQuantity
                        .toString(),
                    includesAmount: '---',
                  ),
                  SizedBox(height: 8.0.h),
                  fromBox(
                    avatar:
                        '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${controller.transactionDetail.value.from!.userAccountId}?avatar-type=profile#',
                    name: controller.transactionDetail.value.from!.name ?? '',
                    companyName: '---',
                    email: controller.transactionDetail.value.from!.email ?? '',
                    phoneNumber:
                        controller.transactionDetail.value.from!.phone ?? '',
                    paymentMethod: '---',
                    address: '---',
                  ),
                  SizedBox(height: 8.0.h),
                  toBox(
                    avatar:
                        '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${controller.transactionDetail.value.to!.userAccountId}?avatar-type=profile#',
                    name: controller.transactionDetail.value.to!.name ?? '',
                    companyName: '---',
                    email: controller.transactionDetail.value.to!.email ?? '',
                    phoneNumber:
                        controller.transactionDetail.value.to!.phone ?? '',
                    paymentMethod: '---',
                    address: '---',
                  ),
                  SizedBox(height: 20.0.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
