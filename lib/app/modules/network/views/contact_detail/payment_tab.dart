import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/network/controllers/contact_detail_controller.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/shimmer/payment_view_shimmer.dart';

class PaymentTab extends StatefulWidget {
  const PaymentTab({super.key});

  @override
  State<PaymentTab> createState() => _PaymentTabState();
}

class _PaymentTabState extends State<PaymentTab> {
  ContactDetailController controller = Get.put(ContactDetailController());

  @override
  void initState() {
    super.initState();

    if (!controller.isListenerAdded.value) {
      print(2929292929);
      controller.isListenerAdded.value = true;

      controller.newTransactionListController.addPageRequestListener((pageKey) {
        controller.getPayments(pageKey);
      });
    } else {
      controller.getPayments(1);
    }
  }

  @override
  void dispose() {
    controller.newTransactionListController.value.itemList?.clear();
    controller.transactionDetailData.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
        onRefresh: () async {
          controller.isLoading.value = true;
          controller.newTransactionListController.value.itemList?.clear();
          controller.transactionDetailData.clear();
          controller.newTransactionListController.refresh();
        },
        child: PagedListView(
            padding: EdgeInsets.only(top: 15),
            pagingController: controller.newTransactionListController,
            physics:
                BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            builderDelegate: PagedChildBuilderDelegate<TransactionDetail>(
              firstPageProgressIndicatorBuilder: (context) => SizedBox(
                height: 50.0,
                child: PaymentViewShimmer(),
              ),
              noItemsFoundIndicatorBuilder: (context) =>
                  controller.isLoading.value
                      ? SizedBox(
                          height: 50.0,
                          child: PaymentViewShimmer(),
                        )
                      : Center(
                          child: Text(
                            'paymentsNotFound'.tr,
                            style: interTextStyle.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 18.0.sp,
                            ),
                          ),
                        ),
              firstPageErrorIndicatorBuilder: (context) =>
                  Center(child: CircularProgressIndicator()),
              newPageProgressIndicatorBuilder: (context) =>
                  Center(child: CircularProgressIndicator()),
              itemBuilder: (context, item, index) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () {
                      Get.toNamed(
                        '/contact-payment-detail-view',
                        arguments: [item],
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 8.0),
                      padding: EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Color(0xFF2A334C),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: listTile(
                        title: Text(
                          item.amount!.formattedQuantity!,
                          style: interTextStyle.copyWith(
                            fontSize: 14.0.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        subTitle: Text(
                          DateFormat('MMM dd, yyyy')
                              .format(DateTime.parse(item.createdAt ?? '')),
                          style: interTextStyle.copyWith(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50.0),
                            color: paymentStatusColor(
                                status: item.paymentDisplayStatus ?? ''),
                          ),
                          child: Text(
                            item.paymentDisplayStatus ?? '',
                            style: interTextStyle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        spaceTitleSubTitle: 4.0,
                        spaceLeadingTitle: 0,
                      ),
                    ),
                  ),
                );
              },
            )));

    // ListView.builder(
    //             itemCount: controller.transactionDetailData.length,
    //             padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
    //             itemBuilder: (context, index) {
    //               TransactionDetail item = controller.transactionDetailData[index];
    //               return GestureDetector(
    //                 onTap: () {
    //                   Get.toNamed(
    //                     '/contact-payment-detail-view',
    //                     arguments: [item],
    //                   );
    //                 },
    //                 child: Container(
    //                   margin: EdgeInsets.only(bottom: 8.0),
    //                   padding: EdgeInsets.all(16.0),
    //                   decoration: BoxDecoration(
    //                     color: Color(0xFF2A334C),
    //                     borderRadius: BorderRadius.circular(12.0),
    //                   ),
    //                   child: listTile(
    //                     title: Text(
    //                       item.amount!.formattedQuantity!,
    //                       style: interTextStyle.copyWith(
    //                         fontSize: 14.0.sp,
    //                         fontWeight: FontWeight.w600,
    //                         color: Colors.white,
    //                       ),
    //                     ),
    //                     subTitle: Text(
    //                       DateFormat('MMM dd, yyyy').format(DateTime.parse(item.createdAt ?? '')),
    //                       style: interTextStyle.copyWith(
    //                         fontSize: 12.0.sp,
    //                         fontWeight: FontWeight.w500,
    //                         color: AppColors.secondaryTextColor,
    //                       ),
    //                     ),
    //                     trailing: Container(
    //                       padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(50.0),
    //                         color: paymentStatusColor(status: item.paymentDisplayStatus ?? ''),
    //                       ),
    //                       child: Text(
    //                         item.paymentDisplayStatus ?? '',
    //                         style: interTextStyle.copyWith(
    //                           fontSize: 12.sp,
    //                           fontWeight: FontWeight.w500,
    //                           color: Colors.black,
    //                         ),
    //                       ),
    //                     ),
    //                     spaceTitleSubTitle: 4.0,
    //                     spaceLeadingTitle: 0,
    //                   ),
    //                 ),
    //               );
    //             },
    //           )
    // : Center(
    //     child: Text(
    //       'paymentsNotFound'.tr,
    //       style: interTextStyle.copyWith(
    //         color: Colors.white,
    //         fontWeight: FontWeight.w600,
    //         fontSize: 18.0.sp,
    //       ),
    //     ),
    //   ),
  }
}
