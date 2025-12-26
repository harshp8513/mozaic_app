import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class NotificationViewShimmer extends StatelessWidget {
  const NotificationViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 20,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(0),
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(16.0),
        margin: const EdgeInsets.only(bottom: 8.0),
        decoration: BoxDecoration(
          color: AppColors.disableButtonColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: leadingTopListTile(
          leading: backdropCustomShimmer(
            child: Container(
              height: 40.0.h,
              width: 40.0.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),
          title: backdropCustomShimmer(
            child: Container(
              height: 12.0.h,
              width: 240.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.0),
                color: Colors.white,
              ),
            ),
          ),
          subTitle: backdropCustomShimmer(
            child: Container(
              height: 12.0.h,
              width: 180.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.0),
                color: Colors.white,
              ),
            ),
          ),
          threeLine: backdropCustomShimmer(
            child: Container(
              height: 12.0.h,
              width: 74.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.0),
                color: Colors.white,
              ),
            ),
          ),
          spaceLeadingTitle: 8.0,
          spaceSubTitleThreeLine: 8.0,
          spaceTitleSubTitle: 8.0,
        ),
      ),
    );
  }
}
