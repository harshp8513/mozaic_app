import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';

Widget collaboratorsTile({
  required String profileImage,
  required String name,
  required String email,
  required bool isAdded,
  required void Function() onAdd,
  required void Function() onRemove,
  final bool showAdd = true,
  final void Function()? onSelect,
}) {
  return GestureDetector(
      onTap: onSelect,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          color: isAdded
              ? Color(0xFF6154FD).withOpacity(0.2)
              : AppColors.disableButtonColor,
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: listTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(50.0),
            child: Container(
              color: AppColors.disableButtonColor,
              child: profileImage.toString().startsWith('http')
                  ? Image.network(
                      profileImage.toString(),
                      height: 40.0.h,
                      width: 40.0.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          AppImages.profileCollaborator,
                          height: 40.0.h,
                          width: 40.0.w,
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(
                      profileImage.toString(),
                      height: 40.0.h,
                      width: 40.0.w,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          title: Text(
            name,
            style: interTextStyle.copyWith(
                color: AppColors.whiteColor,
                fontSize: 14.0.sp,
                fontWeight: FontWeight.w600),
          ),
          subTitle: Text(
            email,
            style: interTextStyle.copyWith(
                color: AppColors.secondaryTextColor,
                fontSize: 12.0.sp,
                fontWeight: FontWeight.w500),
          ),
          trailing: showAdd
              ? isAdded
                  ? GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        child: Center(
                          child: Text(
                            'added'.tr,
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor.withOpacity(0.5),
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50.0),
                          border: Border.all(
                              color: AppColors.whiteColor, width: 1.0),
                        ),
                        child: Center(
                          child: Text(
                            'add'.tr,
                            style: interTextStyle.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
              : SizedBox(),
          spaceTitleSubTitle: 0.0,
          spaceSubTitleThreeLine: 0.0,
        ),
      ));
}
