import 'package:flutter/material.dart';
import 'package:mozaic/app/data/app_images.dart';

Widget networkImage({
  required String imageUrl,
  BoxFit? boxFit,
  double? height,
  double? width,
  bool isSplit = false,
  BorderRadius? borderRadius,
}) =>
    ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Image.network(
        imageUrl,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          isSplit ? AppImages.profileDefaultSplit : AppImages.profileDefault,
          fit: isSplit ? boxFit ?? BoxFit.contain : boxFit ?? BoxFit.fill,
          height: height,
          width: width,
        ),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Image.asset(
            AppImages.profileDefault,
            fit: boxFit ?? BoxFit.fill,
            height: height,
            width: width,
          );
        },
        fit: boxFit ?? BoxFit.fill,
        height: height,
        width: width,
      ),
    );
