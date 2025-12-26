import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class InvitesViewShimmer extends StatelessWidget {
  const InvitesViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => Container(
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
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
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
            SizedBox(height: 10.0),
            Row(
              children: [
                Expanded(
                  child: backdropCustomShimmer(
                    child: Container(
                      height: 35.0.h,
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.0.w),
                Expanded(
                  child: backdropCustomShimmer(
                    child: Container(
                      height: 35.0.h,
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
