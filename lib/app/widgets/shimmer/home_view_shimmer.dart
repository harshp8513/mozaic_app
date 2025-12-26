import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';

class HomeViewShimmer extends StatelessWidget {
  const HomeViewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            customShimmer(
              child: Container(
                height: 12.0.h,
                width: 99.0.w,
                margin: const EdgeInsets.symmetric(horizontal: 20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50.0),
                ),
              ),
            ),
            SizedBox(height: 8.0.h),
            customShimmer(
              child: Container(
                height: 20.0.h,
                width: 183.0.w,
                margin: const EdgeInsets.symmetric(horizontal: 20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50.0),
                ),
              ),
            ),
            SizedBox(height: 16.0.h),
            Container(
              width: kWidth,
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2335),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: AppColors.disableButtonColor),
              ),
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Column(
                children: [
                  customShimmer(
                    child: Container(
                      height: 15.0.h,
                      width: 71.0.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0.h),
                  customShimmer(
                    child: Container(
                      height: 24.0.h,
                      width: 139.0.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.0.h),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2335),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: AppColors.disableButtonColor),
              ),
              child: Column(
                children: [
                  SizedBox(height: 20.0.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            customShimmer(
                              child: Container(
                                height: 12.0.h,
                                width: 124.0.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50.0),
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0.h),
                            customShimmer(
                              child: Container(
                                height: 20.0.h,
                                width: 85.0.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50.0),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            customShimmer(
                              child: Container(
                                height: 12.0.h,
                                width: 124.0.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50.0),
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0.h),
                            customShimmer(
                              child: Container(
                                height: 20.0.h,
                                width: 85.0.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50.0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        customShimmer(
                          child: Container(
                            height: 20.0.h,
                            width: 60.0.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50.0),
                            ),
                          ),
                        ),
                        customShimmer(
                          child: Container(
                            height: 20.0.h,
                            width: 60.0.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50.0),
                            ),
                          ),
                        ),
                        customShimmer(
                          child: Container(
                            height: 20.0.h,
                            width: 60.0.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50.0),
                            ),
                          ),
                        ),
                        customShimmer(
                          child: Container(
                            height: 20.0.h,
                            width: 60.0.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.0.h),
                  customShimmer(
                    child: Container(
                      margin: const EdgeInsets.all(4.0),
                      height: 200.0.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.0.h),
            customShimmer(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20.0),
                height: 20.0.h,
                width: 124.0.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50.0),
                ),
              ),
            ),
            SizedBox(height: 20.0.h),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2335),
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
            SizedBox(height: 8.0.h),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2335),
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
            SizedBox(height: 8.0.h),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1D2335),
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
            SizedBox(height: 8.0.h),
          ],
        ),
      ),
    );
  }
}
