import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class PendingPaymentViewShimmer extends StatelessWidget {
  const PendingPaymentViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: AppColors.disableButtonColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: [
          listTile(
            leading: backdropCustomShimmer(
              child: Container(
                height: 40.0.h,
                width: 40.0.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            title: backdropCustomShimmer(
              child: Container(
                height: 15.0.h,
                width: 120.0.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.0),
                  color: Colors.white,
                ),
              ),
            ),
            subTitle: backdropCustomShimmer(
              child: Container(
                margin: EdgeInsets.only(top: 5),
                height: 12.0.h,
                width: 80.0.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.0),
                  color: Colors.white,
                ),
              ),
            ),
            spaceTitleSubTitle: 8.0,
            spaceLeadingTitle: 8.0,
            trailing: backdropCustomShimmer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 12.0.h,
                    width: 80.0.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 10),
                    height: 22.0.h,
                    width: 80.0.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // SizedBox(height: 15.0),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   children: [
          //     // backdropCustomShimmer(
          //     //   child: Container(
          //     //     height: 22.0.h,
          //     //     width: 80.0.w,
          //     //     decoration: BoxDecoration(
          //     //       borderRadius: BorderRadius.circular(50.0),
          //     //       color: Colors.white,
          //     //     ),
          //     //   ),
          //     // ),
          //     // SizedBox(width: 12.0),
          //     backdropCustomShimmer(
          //       child: Container(
          //         height: 22.0.h,
          //         width: 80.0.w,
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(50.0),
          //           color: Colors.white,
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
