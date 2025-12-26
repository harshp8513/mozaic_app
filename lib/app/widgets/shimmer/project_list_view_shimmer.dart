import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class ProjectListViewShimmer extends StatelessWidget {
  const ProjectListViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(16.0),
        margin: const EdgeInsets.only(bottom: 8.0, left: 20, right: 20),
        decoration: BoxDecoration(
          color: AppColors.disableButtonColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: listTile(
          leading: customShimmer(
            child: Container(
              height: 64.0.h,
              width: 64.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          title: customShimmer(
            child: Container(
              height: 12.0.h,
              width: 181.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0),
              ),
            ),
          ),
          subTitle: customShimmer(
            child: Container(
              height: 20.0.h,
              width: 124.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50.0),
              ),
            ),
          ),
          spaceLeadingTitle: 12.0,
          spaceTitleSubTitle: 8.0,
        ),
      ),
    );
  }
}
