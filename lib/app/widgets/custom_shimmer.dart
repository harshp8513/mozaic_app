import 'package:flutter/material.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:shimmer/shimmer.dart';

Widget customShimmer({required Widget child}) {
  return Shimmer.fromColors(
    baseColor: AppColors.disableButtonColor,
    highlightColor: AppColors.disableFontColor,
    child: child,
  );
}

Widget backdropCustomShimmer({required Widget child}) {
  return Shimmer.fromColors(
    baseColor: AppColors.disableFontColor,
    highlightColor: AppColors.disableButtonColor,
    child: child,
  );
}
