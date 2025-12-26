import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class PaymentViewShimmer extends StatelessWidget {
  const PaymentViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(16.0),
        margin: const EdgeInsets.only(bottom: 8.0),
        decoration: BoxDecoration(
          color: AppColors.disableButtonColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: listTile(
          trailing: backdropCustomShimmer(
            child: Container(
              height: 20.0.h,
              width: 60.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0),
              ),
            ),
          ),
          title: backdropCustomShimmer(
            child: Container(
              height: 15.0.h,
              width: 71.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.0),
                color: Colors.white,
              ),
            ),
          ),
          subTitle: backdropCustomShimmer(
            child: Container(
              height: 12.0.h,
              width: 106.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.0),
                color: Colors.white,
              ),
            ),
          ),
          spaceTitleSubTitle: 8.0,
          spaceLeadingTitle: 8.0,
        ),
      ),
    );
  }
}
