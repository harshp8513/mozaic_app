import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/splits/controllers/collabs_controller.dart';
import 'package:mozaic/app/modules/splits/views/split_detail_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

Widget allCollabs(CollabsController controller) {
  return GridView.builder(
    itemCount: controller.allSplitsDetailsList.length,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 16.0,
      // mainAxisSpacing: 16.0,
      childAspectRatio: 0.7.h,
    ),
    itemBuilder: (context, index) => GestureDetector(
      onTap: () {
        Get.to(
          SplitDetailView(
            fromWhere: Routes.COLLABS_VIEW,
            contractID: controller.allSplitsDetailsList[index].contractId,
          ),
        );
        // Get.toNamed(Routes.SPLIT_DETAIL_VIEW, arguments: {
        //   // 'splitData': controller.allSplitsDetailsList[index],
        //   'fromWhere': Routes.COLLABS_VIEW,
        //   'contractId': controller.allSplitsDetailsList[index].contractId,
        // });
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
                  splitImage(imageUrl: controller.getImageUrl(contractId: controller.allSplitsDetailsList[index].contractId ?? ''), bearerToken: controller.bearerToken),
                  Container(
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
                              if (controller.collaborators.length > 0)
                                for (int i = 0; i < (controller.collaborators.length > 2 ? 2 : controller.collaborators.length); i++)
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
                                          child: networkImage(borderRadius: BorderRadius.circular(15), imageUrl: 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?q=80&w=1480&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'),
                                        )),
                                  )
                            ],
                          ),
                        ),
                        if (controller.collaborators.length > 2)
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
                                            '${controller.collaborators.length - 2}+',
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
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.0),
          Text(
            // 'controller.allSplitsDetailsList[index].title',
            controller.allSplitsDetailsList[index].title ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${DateFormat('yMMMMd').format(controller.allSplitsDetailsList[index].startDate!)} - ${controller.allSplitsDetailsList[index].endDate ?? 'Present'}',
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
              border: Border.all(color: controller.allSplitsDetailsList[index].isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9)),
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
                    color: controller.allSplitsDetailsList[index].isActive ?? false ? Color(0xFF5DFE98).withOpacity(0.2) : Color(0xFFD9D9D9).withOpacity(0.2),
                  ),
                  child: Container(
                    height: 6.0,
                    width: 6.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.allSplitsDetailsList[index].isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                      // color: Color(0xFFD9D9D9),
                    ),
                  ),
                ),
                SizedBox(width: 5.0),
                Text(
                  controller.allSplitsDetailsList[index].isActive
                      ? 'Active'
                      : controller.allSplitsDetailsList[index].activatedAt.isNotEmpty
                          ? 'Draft'
                          : 'Inactive',
                  style: interTextStyle.copyWith(
                    color: controller.allSplitsDetailsList[index].isActive! ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                    fontSize: 14.0.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
