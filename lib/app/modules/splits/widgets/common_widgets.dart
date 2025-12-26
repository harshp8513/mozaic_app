import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/split_list_model.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';

// Section Header Widget
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final bool showEdit;
  final bool showEditTitle;
  final String buttonTitle;
  final EdgeInsetsGeometry? padding;

  const SectionHeader({
    Key? key,
    required this.title,
    this.onTap,
    this.onEditTap,
    this.showEdit = true,
    this.showEditTitle = true,
    this.buttonTitle = '',
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: interTextStyle.copyWith(
                fontSize: 18.sp,
                height: 1.33,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showEditTitle)
                TextButton(
                  onPressed: onTap,
                  child: Text(
                    buttonTitle,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA8A8FF),
                      decoration: TextDecoration.underline,
                      decorationColor: Color(0xFFA8A8FF),
                    ),
                  ),
                ),
              if (showEdit) ...[
                if (showEditTitle) SizedBox(width: 8.w),
                GestureDetector(
                  onTap: onEditTap,
                  child: Image.asset(
                    width: 20.w,
                    height: 20.h,
                    AppImages.pencilSquare,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final bool showEdit;

  const SectionTitle({
    Key? key,
    required this.title,
    this.onTap,
    this.onEditTap,
    this.showEdit = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Row(children: [
              Container(
                width: 16.w,
                height: 2,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: interTextStyle.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ]),
          ),
          if (showEdit) ...[
            GestureDetector(
              onTap: onEditTap,
              child: Image.asset(
                width: 20.w,
                height: 20.h,
                AppImages.pencilSquare,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionBox extends StatelessWidget {
  final Widget child;
  final Color? accentColor;

  const SectionBox({
    Key? key,
    required this.child,
    this.accentColor =
        const Color(0xFFDDF88B), // Changed default color to match design
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color(0xFF1D2335),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12.r),
                      bottomLeft: Radius.circular(12.r),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 26.h,
            child: Container(
              width: 4.w,
              height: 16.h,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(100),
                  bottomRight: Radius.circular(100),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: Image.asset(
                AppImages.splitBuilderOptionBackground,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SplitProfileTile extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String percentage;
  final bool showCrown;

  const SplitProfileTile({
    Key? key,
    required this.imageUrl,
    required this.name,
    required this.percentage,
    this.showCrown = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6.w),
        padding:
            EdgeInsets.only(bottom: 16.h, top: 16.h), //left: 12.w, right: 12.w
        decoration: BoxDecoration(
          color: Color(0xFF2A334C),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 56.h,
                  width: 56.h,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: networkImage(imageUrl: imageUrl),
                ),
                if (showCrown)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: Color(0xFFFF673E),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Color(0xFF2A334C),
                          width: 2,
                        ),
                      ),
                      child: SvgPicture.asset(
                        AppImages.crown,
                        height: 12.h,
                        width: 12.w,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              name,
              textAlign: TextAlign.center,
              style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Get $percentage',
              textAlign: TextAlign.center,
              style: interTextStyle.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFCED4E8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SplitActionBottomSheet extends StatelessWidget {
  final VoidCallback onSplitInformation;
  final VoidCallback onSplitConfiguration;
  final VoidCallback onDeactivateSplit;
  final VoidCallback onArchiveSplit;

  const SplitActionBottomSheet({
    Key? key,
    required this.onSplitInformation,
    required this.onSplitConfiguration,
    required this.onDeactivateSplit,
    required this.onArchiveSplit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF171725),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 16.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Color(0XFFD0D5DD).withOpacity(0.2),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'actionSplit'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          //

          ActionListTile(
            leadingIcon: Image.asset(
              AppImages.pencilSquare,
              width: 24.w,
              height: 24.h,
              color: Colors.white,
            ),
            title: 'splitInformation'.tr,
            onTap: onSplitInformation,
          ),

          ActionListTile(
            leadingIcon: Icon(
              Icons.settings_outlined,
              color: Colors.white,
            ),
            title: 'splitConfiguration'.tr,
            onTap: onSplitConfiguration,
          ),
          ActionListTile(
            leadingIcon: SvgPicture.asset(
              AppImages.switchImg,
              width: 24.w,
              height: 24.h,
              color: AppColors.closeAccountColor,
            ),
            title: 'deactivateSplit'.tr,
            textColor: AppColors.closeAccountColor,
            onTap: onDeactivateSplit,
          ),
          ActionListTile(
            leadingIcon: SvgPicture.asset(
              AppImages.archiveBox,
              width: 24.w,
              height: 24.h,
              color: AppColors.closeAccountColor,
            ),
            title: 'archiveSplit'.tr,
            textColor: AppColors.closeAccountColor,
            onTap: onArchiveSplit,
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

class ActionListTile extends StatelessWidget {
  final String title;
  final Widget? leadingIcon;
  final VoidCallback onTap;
  final Color? textColor;
  final bool closeOnTap;

  const ActionListTile({
    Key? key,
    required this.title,
    this.leadingIcon,
    required this.onTap,
    this.textColor = Colors.white,
    this.closeOnTap = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leadingIcon,
      title: Text(
        title,
        style: interTextStyle.copyWith(
            color: textColor, fontSize: 16.sp, fontWeight: FontWeight.w600),
      ),
      onTap: () {
        if (closeOnTap) {
          Navigator.pop(context);
        }
        onTap();
      },
    );
  }
}

class SplitInformationSheet extends StatefulWidget {
  final Function(String title, String desc) onSave;
  final VoidCallback onImageUpload;
  final VoidCallback onCloseSheet;
  final dynamic imageUrl;
  final bool isLocalImage;
  final bool isLoading;
  final String? bearerToken;
  final TextEditingController controllerTitle;
  final TextEditingController controllerDes;

  SplitInformationSheet({
    Key? key,
    // required this.titleController,
    // required this.descriptionController,
    required this.onSave,
    required this.onCloseSheet,
    required this.onImageUpload,
    this.imageUrl,
    this.isLocalImage = false,
    this.isLoading = false,
    this.bearerToken,
    required this.controllerTitle,
    required this.controllerDes,
  }) : super(key: key);

  @override
  State<SplitInformationSheet> createState() => _SplitInformationSheetState();
}

class _SplitInformationSheetState extends State<SplitInformationSheet> {
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFF171725),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    margin: EdgeInsets.only(top: 16.h),
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Color(0XFFD0D5DD).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'splitInformation'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.white),
                        onPressed: widget.onCloseSheet,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 120.h,
                        width: 120.h,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: Color(0xFF6154FD).withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: widget.isLocalImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12.0.w),
                                child: Image.file(
                                  widget.imageUrl,
                                  fit: BoxFit.cover,
                                  height: 160.0.h,
                                  width: 400.0.w,
                                ),
                              )
                            : splitImage(
                                imageUrl: widget.imageUrl,
                                bearerToken: widget.bearerToken),
                      ),
                      SizedBox(height: 16.h),
                      InkWell(
                        onTap: widget.onImageUpload,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1.0),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add,
                                  color: Color(0xFFC3B8FA), size: 20.w),
                              SizedBox(width: 8.w),
                              Text(
                                'uploadImage'.tr,
                                style: interTextStyle.copyWith(
                                  color: Color(0xFFC3B8FA),
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'title'.tr,
                            style: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          CustomTextFormField(
                            controller: widget.controllerTitle,
                            onChanged: (value) {
                              widget.controllerTitle.text = value.toString();
                            },
                            hintText: 'splitTitleToStayOrganized'.tr,
                            keyboardType: TextInputType.text,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'pleaseEnterTitle'.tr;
                              }
                              return null;
                            },
                            // focusNode: node,
                            contentPadding: EdgeInsets.only(
                              left: 16.0,
                              top: 12.0,
                              bottom: 12.0,
                            ),
                            hintStyle: interTextStyle.copyWith(
                              color: Color(0xFF747C91),
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            textStyle: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF6154FD),
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'descriptions'.tr,
                            style: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          CustomTextFormField(
                            controller: widget.controllerDes,
                            onChanged: (value) {
                              widget.controllerDes.text = value.toString();
                            },
                            minLines: 4,
                            hintText: 'descriptionHere'.tr,
                            keyboardType: TextInputType.multiline,
                            maxLines: 4,
                            validator: (value) {
                              return null;
                            },
                            // focusNode: node,
                            contentPadding: EdgeInsets.only(
                              left: 16.0,
                              top: 12.0,
                              bottom: 12.0,
                            ),
                            hintStyle: interTextStyle.copyWith(
                              color: Color(0xFF747C91),
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            textStyle: interTextStyle.copyWith(
                              color: Colors.white,
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF6154FD),
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: ElevatedButton(
                          onPressed: widget.isLoading
                              ? null
                              : () async {
                                  await widget.onSave(
                                      widget.controllerTitle.text,
                                      widget.controllerDes.text);
                                },
                          style: ElevatedButton.styleFrom(
                            disabledBackgroundColor: Color(0xFF6154FD),
                            backgroundColor: Color(0xFF6154FD),
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: widget.isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: AppColors.whiteColor,
                                  ),
                                )
                              : Text(
                                  'save'.tr,
                                  style: interTextStyle.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}

class DeleteConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const DeleteConfirmationDialog({
    Key? key,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Color(0xFF171725),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'archiveSplit'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'doYouWantToArchiveThisSplit'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100.r),
                        side: BorderSide(color: Colors.white.withOpacity(0.2)),
                      ),
                    ),
                    child: Text(
                      'cancel'.tr,
                      style: interTextStyle.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF6154FD),
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),
                    child: Text(
                      'yes'.tr,
                      style: interTextStyle.copyWith(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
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

class AmountInfoWidget extends StatelessWidget {
  final String title;
  final String amount;

  const AmountInfoWidget({
    Key? key,
    required this.title,
    required this.amount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: interTextStyle.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: Color(0xFFCED4E8),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          amount,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class ProgressBarWidget extends StatelessWidget {
  final double progress;
  final double width;

  const ProgressBarWidget({
    Key? key,
    required this.progress,
    required this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'paymentProgress'.tr,
          style: interTextStyle.copyWith(
            fontSize: 12.sp,
            color: Color(0xFFCED4E8),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 4.h,
              width: width,
              decoration: BoxDecoration(
                color: Color(0xFF364670),
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            Container(
              height: 4.h,
              width: width * progress,
              decoration: BoxDecoration(
                color: Color(0xFFFFCA63),
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            Positioned(
              left: width * progress - 6.w,
              top: -4.h,
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: Color(0xFF2A334C),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Color(0xFFFFCA63),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var percentage in ['0%', '25%', '50%', '75%', '100%'])
              Text(
                percentage,
                style: interTextStyle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class RecoupmentCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String role;
  final String totalAmount;
  final String amountRecouped;
  final String remaining;
  final double progress;
  final String description;

  const RecoupmentCard({
    Key? key,
    required this.imageUrl,
    required this.name,
    required this.role,
    required this.totalAmount,
    required this.amountRecouped,
    required this.remaining,
    required this.progress,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Color(0xFF364670),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    height: 40.w,
                    width: 40.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24.r),
                      child: networkImage(
                        imageUrl: imageUrl,
                        boxFit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: interTextStyle.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        role,
                        style: interTextStyle.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFC3B8FA),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                '\$$totalAmount',
                style: interTextStyle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(
            color: Color(0xFF364670),
            thickness: 1,
            height: 1,
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AmountInfoWidget(
                title: 'amountRecouped'.tr,
                amount: '\$$amountRecouped',
              ),
              AmountInfoWidget(
                title: 'remaining'.tr,
                amount: '\$$remaining',
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ProgressBarWidget(
            progress: progress,
            width: Get.width - 72.w,
          ),
          SizedBox(height: 16.h),
          Container(
            width: Get.width - 48.w,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Color(0xFF364670),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              description,
              style: interTextStyle.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileImageWithCrown extends StatelessWidget {
  final String imageUrl;
  final bool showCrown;
  final double size;

  const ProfileImageWithCrown({
    Key? key,
    required this.imageUrl,
    this.showCrown = false,
    this.size = 48,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: size.w,
          width: size.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular((size / 2).r),
            child: networkImage(
              imageUrl: imageUrl,
              boxFit: BoxFit.cover,
            ),
          ),
        ),
        if (showCrown)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Color(0xFFFF673E),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Color(0xFF2A334C),
                  width: 2,
                ),
              ),
              child: SvgPicture.asset(
                AppImages.crown,
                height: 12.h,
                width: 12.w,
              ),
            ),
          ),
      ],
    );
  }
}

class CircularProgressWithPercentage extends StatelessWidget {
  final double percentage;
  final double size;
  final Color backgroundColor;
  final Color progressColor;

  const CircularProgressWithPercentage({
    Key? key,
    required this.percentage,
    this.size = 64,
    this.backgroundColor = const Color(0xFF2A2A3C),
    this.progressColor = const Color(0xFFFFB800),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: (size * 0.75).w,
            height: (size * 0.75).w,
            child: CircularProgressIndicator(
              value: percentage / 100,
              backgroundColor: backgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              strokeWidth: 4.w,
            ),
          ),
          Text(
            '${percentage.toInt()}%',
            style: interTextStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}


splitBalanceBox({
  required void Function()? onTap,
  required double splitBalance,
  double yourEarnings = 0.0,
  String title ='splitsEarnings',
  String subTitle = '',
  String btnTitle = 'trackEarnings',
  bool showBtn = false,
  bool hideBottomView = false,
}) {
  return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(15.0),
              topLeft: Radius.circular(15.0),
              bottomLeft: Radius.circular(12.0),
              bottomRight: Radius.circular(12.0),
            ),
            gradient: LinearGradient(
              colors: [
                Color(0xFF373e50).withOpacity(0.9),
                Color(0xFF282f44).withOpacity(0.7),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Column(
            children: [
              Stack(
                children: [
                  Image.asset(
                    AppImages.balanceBg,
                    width: kWidth,
                  ),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 16.h,
                            ),
                            Text(
                              title.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${splitBalance.toStringAsFixed(2)} USD',
                              style: interTextStyle.copyWith(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            if (subTitle.isNotEmpty)
                              Row(children: [
                                Text(
                                  '${subTitle.tr}: ',
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFDDF88B),
                                  ),
                                ),
                                Text(
                                  '\$${yourEarnings.toStringAsFixed(2)}',
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFDDF88B),
                                  ),
                                ),
                              ])
                          ],
                        ),
                        if (showBtn)
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 4.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.0),
                              ),
                            ),
                            child: Text(
                              btnTitle.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF6154FD),
                              ),
                            ),
                          ),
                      ])),
                ],
              ),
              if (!hideBottomView)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 12.0),
                  child: GestureDetector(
                    onTap: onTap,
                    child: Row(
                      children: [
                        Text(
                          'trackEarnings'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFC3B8FA),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Color(0xFFC3B8FA),
                          size: 14.sp,
                        ),
                      ],
                    ),
                  ),
                )
            ],
          ),
        ),
      ));
}

class YoutubeChannelCard extends StatelessWidget {
  final String channelName;
  final String profileImage;
  final List<String> videoThumbnails;
  final List<String> videoTitles;
  final List<String> videoDurations;
  final VoidCallback? onTap;
  final bool userDisplay;
  final bool bottomSpaceOfChannelName;
  final bool isVisibleSeeAll;
  final int seeAllCount;

  const YoutubeChannelCard({
    Key? key,
    this.channelName = '',
    this.profileImage = '',
    required this.videoThumbnails,
    required this.videoTitles,
    required this.videoDurations,
    this.userDisplay = true,
    this.bottomSpaceOfChannelName = false,
    this.onTap,
    required this.isVisibleSeeAll,
    this.seeAllCount = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.h,
          ),
          decoration: BoxDecoration(
            color: Color(0xFF2A334C),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              if (userDisplay) _buildChannelHeader(),
              SizedBox(height: bottomSpaceOfChannelName ? 16.h : 0),
              _buildVideoGrid(),
            ],
          ),
        ),
        if(isVisibleSeeAll) GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => AllAssetsSourceBottomSheet(
                videoThumbnails: videoThumbnails,
                videoTitles: videoTitles,
                videoDurations: videoDurations,
                channelName: channelName,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            decoration: BoxDecoration(
              color: Color(0xFF171725),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(16.0),
                bottomLeft: Radius.circular(16.0),
              ),
              border: Border.all(
                color: Color(0xFF171725),
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                'seeAll'.tr + ' ${seeAllCount}' + ' videos'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 16.sp,
                  color: Color(0xFFC3B8FA),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChannelHeader() {
    return Row(
      children: [
        Container(
          height: 48.h,
          width: 48.h,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: networkImage(
            imageUrl: profileImage,
          ),
        ),
        SizedBox(width: 12.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              channelName,
              style: interTextStyle.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Row(
              children: [
                Image.asset(
                  height: 20.h,
                  width: 20.h,
                  AppImages.icYoutube,
                ),
                SizedBox(width: 4.w),
                Text(
                  'youtube'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVideoGrid() {
    final screenWidth = Get.width;
    final itemWidth = (screenWidth - 40.w - 32.w - 8.w) / 2;
    final itemHeight = itemWidth * (9 / 16) + 32.h;

    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: screenWidth * 0.02,
      crossAxisSpacing: screenWidth * 0.02,
      childAspectRatio: itemWidth / itemHeight,
      children: List.generate(
        videoThumbnails.length,
        (index) => _buildVideoItem(index),
      ),
    );
  }

  Widget _buildVideoItem(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 85.h,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 5.0,
                sigmaY: 5.0,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    videoThumbnails[index],
                    fit: BoxFit.cover,
                    height: 85.h,
                  ),
                  Positioned(
                    right: 8.w,
                    bottom: 8.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.58),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        videoDurations[index],
                        style: interTextStyle.copyWith(
                          fontSize: 10.sp,
                          color: Color(0xFF171725),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 4.0),
        Text(
          videoTitles[index],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: interTextStyle.copyWith(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class AllAssetsSourceBottomSheet extends StatelessWidget {
  final String channelName;
  final List<String> videoThumbnails;
  final List<String> videoTitles;
  final List<String> videoDurations;

  const AllAssetsSourceBottomSheet({
    super.key,
    required this.videoThumbnails,
    required this.videoTitles,
    required this.videoDurations,
    required this.channelName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: const Color(0xFF1D2335),
        color: Color(0xFF171725),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 16.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Color(0XFFD0D5DD).withOpacity(0.2),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'allAssets'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: Colors.white),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 16.r),
              itemCount: videoThumbnails.length,
              itemBuilder: (context, index) {
                final videoThumbnail = videoThumbnails[index];
                final videoTitle = videoTitles[index];
                final videoDuration = videoDurations[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 16.r),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: Container(
                            width: 100.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF2A334C),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  videoThumbnail,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Color(0xFF2A334C),
                                      child: Icon(
                                        Icons.image_not_supported,
                                        color: Colors.white54,
                                      ),
                                    );
                                  },
                                ),
                                Positioned(
                                  right: 8.w,
                                  bottom: 8.h,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                      vertical: 3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.58),
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    child: Text(
                                      videoDuration,
                                      style: interTextStyle.copyWith(
                                        fontSize: 10.sp,
                                        color: Color(0xFF171725),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              videoTitle,
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              channelName,
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '100' + 'views'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SplitAgreementList extends StatelessWidget {
  final List<Map<String, dynamic>> agreements;
  final VoidCallback? onItemTap;

  const SplitAgreementList({
    Key? key,
    required this.agreements,
    this.onItemTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: agreements.length,
      separatorBuilder: (context, index) => Divider(
        color: Colors.white.withOpacity(0.1),
        height: 1,
      ),
      itemBuilder: (context, index) => SplitAgreementItem(
        agreement: agreements[index],
        onTap: onItemTap,
      ),
    );
  }
}

class SplitAgreementItem extends StatelessWidget {
  final Map<String, dynamic> agreement;
  final VoidCallback? onTap;

  const SplitAgreementItem({
    Key? key,
    required this.agreement,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Parse percentage value safely
    double percentage = 0.0;
    final rawPercentage = agreement['percentage'];
    if (rawPercentage != null) {
      if (rawPercentage is num) {
        percentage = rawPercentage.toDouble();
      } else if (rawPercentage is String) {
        percentage = double.tryParse(rawPercentage) ?? 0.0;
      }
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.w),
        child: Row(
          children: [
            ProfileImageWithCrown(
              imageUrl:
                  agreement['imageUrl']?.toString() ?? AppImages.profileDefault,
              showCrown: agreement['showCrown'] == true,
              size: 48,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agreement['name']?.toString() ?? 'unknown'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    agreement['role']?.toString() ?? '',
                    style: interTextStyle.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFCED4E8),
                    ),
                  ),
                ],
              ),
            ),
            if (agreement['showProgressBar'])
              CircularProgressWithPercentage(
                percentage: percentage,
              ),
            if (!agreement['showProgressBar'])
              Text(
                '${agreement['percentage']?.toString()}%' ?? '',
                style: interTextStyle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget recoupmentBox(
    {required String image,
    required String userName,
    required String part,
    required String designation,
    final String details = '',
    final bool showProgress = false,
    final String progressDetails = '',
    final double recoupedTotalPercentage = 0.0,
    final bool showBottomView = true,
    required void Function() onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(16.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42.h,
                width: 42.h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Color(0xFF6154FD).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: networkImage(imageUrl: image),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            capitalizeUsername(userName),
                            maxLines: 1,
                            style: interTextStyle.copyWith(
                              fontSize: 14.0.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.0.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          designation,
                          style: interTextStyle.copyWith(
                            fontSize: 12.0.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                part,
                maxLines: 1,
                style: interTextStyle.copyWith(
                  fontSize: 14.0.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) SizedBox(height: 8.h),
          Divider(
            color: Colors.white.withOpacity(0.1),
            thickness: 1,
          ),
          showBottomView
              ? Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(height: 8.h),
                      Text(
                        details,
                        maxLines: 2,
                        style: interTextStyle.copyWith(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      showProgress
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10.0),
                              child: LinearProgressIndicator(
                                value: recoupedTotalPercentage / 100,
                                backgroundColor:
                                    const Color(0xFF343949).withOpacity(1),
                                valueColor: recoupedTotalPercentage / 100 < 1.0
                                    ? AlwaysStoppedAnimation<Color>(
                                        const Color(0xFFFFCA63).withOpacity(1))
                                    : AlwaysStoppedAnimation<Color>(
                                        const Color(0xFF42CA7B).withOpacity(1)),
                                minHeight: 8,
                              ),
                            )
                          : SizedBox(height: 0.h),
                      showProgress
                          ? SizedBox(height: 8.h)
                          : SizedBox(height: 0.h),
                      Text(
                        progressDetails,
                        maxLines: 1,
                        style: interTextStyle.copyWith(
                          fontSize: 12.0.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox(height: 0.h),
        ],
      ),
    ),
  );
}

class SplitDetailHeader extends StatelessWidget {
  final String imageUrl;
  final String bearerToken;
  final String title;
  final String createdDate;
  final bool isActive;
  final bool showEdit;
  final DateTime? activatedAt;
  final String creatorImageUrl;
  final TextEditingController? titleController;
  final TextEditingController? descriptionController;
  final void Function()? editClick;

  const SplitDetailHeader({
    Key? key,
    this.imageUrl = '',
    this.bearerToken = '',
    required this.title,
    required this.createdDate,
    this.isActive = true,
    this.showEdit = false,
    this.activatedAt,
    this.creatorImageUrl = '',
    this.titleController,
    this.descriptionController,
    this.editClick,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      height: kIsIPad ? 124.h : 114.h,
      padding: EdgeInsets.only(left: 8.w),
      child: listTile(
        leading: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0.w),
            border: Border.all(color: Color(0xFF364670), width: 1.0),
          ),
          height: 96.w,
          width: 96.w,
          padding: EdgeInsets.all(4.w),
          child: splitImage(imageUrl: imageUrl, bearerToken: bearerToken),
        ),
        title: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50.0),
            border: Border.all(
                color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(5.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? Color(0xFF5DFE98).withOpacity(0.2)
                      : Color(0xFFD9D9D9).withOpacity(0.2),
                ),
                child: Container(
                  height: 6.0,
                  width: 6.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                  ),
                ),
              ),
              SizedBox(width: 5.0),
              Text(
                !isActive
                    ? 'deActive'.tr
                    : !isActive && activatedAt == null
                        ? 'inDraft'.tr
                        : 'active'.tr,
                style: interTextStyle.copyWith(
                  color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                  fontSize: 14.0.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        subTitle: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: interTextStyle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: Colors.white,
          ),
        ),
        threeLine: Text(
          createdDate,
          style: interTextStyle.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: AppColors.secondaryTextColor,
          ),
        ),
        trailing: showEdit ? TextButton(
          onPressed: editClick,
          // onPressed: () {
          //   showModalBottomSheet(
          //     context: context,
          //     backgroundColor: Colors.transparent,
          //     isScrollControlled: true,
          //     builder: (BuildContext context) => GestureDetector(
          //       onTap: () {
          //         disposeKeyboard();
          //       },
          //       child: Obx(
          //         () => SplitInformationSheet(
          //           isLoading: false,
          //           isLocalImage: false,
          //           bearerToken: '',
          //           imageUrl: '',
          //           // titleController: _c.titleController.value,
          //           // descriptionController: _c.descriptionController.value,
          //           controllerTitle: titleController,
          //           controllerDes: widgdescriptionController.value,
          //           // onSave: (title, desc) async {
          //           //   if (title.isEmpty || desc.isEmpty) {
          //           //     return;
          //           //   }
          //           //   _c.isDataUploaded.value = true;
          //           //   await _c.updateSplitData(title: title, description: desc, splitId: _c.splitsDetailsData.value.id).then((value) async {
          //           //     setState(() {
          //           //       _c.splitsDetailsData.value.title = _c.titleController.value.text;
          //           //       _c.splitsDetailsData.value.description = _c.descriptionController.value.text;
          //           //       _c.update();
          //           //     });
          //           //     Log.d('DATA TITLE CLASS -- ${_c.splitsDetailsData.value.title}');
          //           //     Log.d('DATA DESCRIPTION CLASS -- ${_c.splitsDetailsData.value.description}');
          //           //     Log.d('LOCAL IMAGE -- ${_c.isLocalImage.value}');
          //           //
          //           //     if (_c.isLocalImage.value == true) {
          //           //       Log.d('IMAGE UPDATE API CALLED');
          //           //       await _c.uploadSplitImage().then((value) {
          //           //         Navigator.pop(context);
          //           //         Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
          //           //         _c.isLocalImage.value = false;
          //           //         _c.isDataUploaded.value = false;
          //           //       }).onError((error, stacktrace) {
          //           //         Navigator.pop(context);
          //           //         Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
          //           //         _c.isDataUploaded.value = false;
          //           //       });
          //           //     } else {
          //           //       Navigator.pop(context);
          //           //       Toast.successToast(message: 'Splits Details Changed Successfully'.tr);
          //           //       _c.isDataUploaded.value = false;
          //           //     }
          //           //   }).onError((error, stacktrace) {
          //           //     Navigator.pop(context);
          //           //     _c.isDataUploaded.value = false;
          //           //   });
          //           //   _c.update();
          //           // },
          //           onImageUpload: () {
          //             // Handle image upload
          //             showDialog(
          //               context: context,
          //               builder: (BuildContext context) {
          //                 return SimpleDialog(
          //                   children: [
          //                     Center(
          //                       child: Text(
          //                         'whereToChoose'.tr,
          //                         style: interTextStyle.copyWith(
          //                           fontSize: 16.0,
          //                           fontWeight: FontWeight.w600,
          //                         ),
          //                       ),
          //                     ),
          //                     SizedBox(height: 15.0.h),
          //                     Row(
          //                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          //                       children: [
          //                         imgSelectionOption(
          //                           optionIcon: Icons.camera_alt_rounded,
          //                           optionText: 'camera'.tr,
          //                           onTap: () async {
          //                             // var status = await Permission.camera.status;
          //                             // if (status.isDenied) {
          //                             //   Get.back();
          //                             //   await Permission.camera.request();
          //                             //   var status = await Permission.camera.status;
          //                             //   if (status.isGranted) {
          //                             //     _c.putImage(ImageSource.camera);
          //                             //   }
          //                             // } else if (status.isPermanentlyDenied) {
          //                             //   Get.back();
          //                             // } else {
          //                             //   Get.back();
          //                             //   _c.putImage(ImageSource.camera);
          //                             // }
          //                           },
          //                         ),
          //                         imgSelectionOption(
          //                           optionIcon: Icons.image_rounded,
          //                           optionText: 'photos'.tr,
          //                           onTap: () async {
          //                             // Map<Permission, PermissionStatus> status = await [Permission.photos, Permission.storage].request();
          //                             //
          //                             // if (status[Permission.photos]?.isDenied ?? false || status[Permission.storage]!.isDenied) {
          //                             //   Get.back();
          //                             //
          //                             //   if (status[Permission.photos]!.isGranted || status[Permission.storage]!.isGranted) {
          //                             //     _c.putImage(ImageSource.gallery);
          //                             //   }
          //                             // } else if (status[Permission.photos]?.isPermanentlyDenied ??
          //                             //     false || status[Permission.storage]!.isPermanentlyDenied) {
          //                             //   Get.back();
          //                             // } else {
          //                             //   Get.back();
          //                             //   _c.putImage(ImageSource.gallery);
          //                             // }
          //                           },
          //                         ),
          //                       ],
          //                     ),
          //                   ],
          //                 );
          //               },
          //             );
          //           },
          //           onCloseSheet: () {
          //             disposeKeyboard();
          //           },
          //         ),
          //       ),
          //     ),
          //   );
          // },
          child: Text(
            'edit'.tr,
            style: interTextStyle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.lightPurpleColor,
            ),
          ),
        ) : const SizedBox(),
        spaceTitleSubTitle: 5.0,
        spaceLeadingTitle: 16.0,
        spaceSubTitleThreeLine: 5.0,
      ),
      // child: Row(
      //   children: [
      //     Container(
      //       clipBehavior: Clip.antiAlias,
      //       decoration: BoxDecoration(
      //         borderRadius: BorderRadius.circular(16.0.w),
      //         border: Border.all(color: Color(0xFF364670), width: 1.0),
      //       ),
      //       height: 96.w,
      //       width: 96.w,
      //       padding: EdgeInsets.all(4.w),
      //       child: networkImage(
      //         imageUrl: imageUrl,
      //         boxFit: BoxFit.contain,
      //         isSplit: true,
      //         borderRadius: BorderRadius.circular(12.0.w),
      //       ),
      //     ),
      //     SizedBox(width: 16.0.w),
      //     Container(
      //       padding: EdgeInsets.only(top: 8.h),
      //       color: Colors.transparent,
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         crossAxisAlignment: CrossAxisAlignment.start,
      //         children: [
      //           Container(
      //             padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      //             decoration: BoxDecoration(
      //               borderRadius: BorderRadius.circular(50.0),
      //               border: Border.all(color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9)),
      //             ),
      //             child: Row(
      //               mainAxisSize: MainAxisSize.min,
      //               children: [
      //                 Container(
      //                   padding: EdgeInsets.all(5.0),
      //                   decoration: BoxDecoration(
      //                     shape: BoxShape.circle,
      //                     color: isActive ? Color(0xFF5DFE98).withOpacity(0.2) : Color(0xFFD9D9D9).withOpacity(0.2),
      //                   ),
      //                   child: Container(
      //                     height: 6.0,
      //                     width: 6.0,
      //                     decoration: BoxDecoration(
      //                       shape: BoxShape.circle,
      //                       color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
      //                     ),
      //                   ),
      //                 ),
      //                 SizedBox(width: 5.0),
      //                 Text(
      //                   isActive ? 'Active' : 'Draft',
      //                   style: interTextStyle.copyWith(
      //                     color: isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
      //                     fontSize: 14.0.sp,
      //                     fontWeight: FontWeight.w500,
      //                   ),
      //                 ),
      //               ],
      //             ),
      //           ),
      //           SizedBox(height: 4.h),
      //           Text(
      //             title,
      //             style: interTextStyle.copyWith(
      //               fontSize: 18.sp,
      //               fontWeight: FontWeight.w600,
      //               height: 1.35,
      //               color: Colors.white,
      //             ),
      //           ),
      //           SizedBox(height: 4.h),
      //           Row(
      //             children: [
      //               Container(
      //                 height: 24.h,
      //                 width: 24.h,
      //                 clipBehavior: Clip.antiAlias,
      //                 decoration: BoxDecoration(
      //                   color: Color(0xFF6154FD).withOpacity(0.2),
      //                   shape: BoxShape.circle,
      //                 ),
      //                 child: networkImage(
      //                   imageUrl: creatorImageUrl.isEmpty ? AppImages.profileDefault : creatorImageUrl,
      //                 ),
      //               ),
      //               SizedBox(width: 4.w),
      //               Text(
      //                 createdDate,
      //                 style: interTextStyle.copyWith(
      //                   fontSize: 12.sp,
      //                   fontWeight: FontWeight.w500,
      //                   height: 1.4,
      //                   color: AppColors.secondaryTextColor,
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}

class AssetItem {
  final String title;
  final String thumbnailUrl;
  final String views;
  final String? description;

  AssetItem({
    required this.title,
    required this.thumbnailUrl,
    required this.views,
    this.description,
  });
}

class SelectedAssetsBottomSheet extends StatelessWidget {
  final List<PortfolioItemData> selectedAssets;
  final VoidCallback onManageAsset;
  final VoidCallback? onEditAssetsTap;

  const SelectedAssetsBottomSheet({
    Key? key,
    required this.selectedAssets,
    required this.onManageAsset,
    this.onEditAssetsTap,


  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: const Color(0xFF1D2335),
        color: Color(0xFF171725),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 16.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Color(0XFFD0D5DD).withOpacity(0.2),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'selectedAssets'.tr + '(${selectedAssets.length})',
                    style: interTextStyle.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: Colors.white),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 16.r),
              itemCount: selectedAssets.length,
              itemBuilder: (context, index) {
                final asset = selectedAssets[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 16.r),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: Container(
                            width: 100.w,
                            height: 80.h,
                            decoration: BoxDecoration(
                              color: Color(0xFF2A334C),
                            ),
                            child: Image.network(
                              asset.thumbnailUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Color(0xFF2A334C),
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white54,
                                  ),
                                );
                              },
                            )),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              asset.title,
                              maxLines: 2,
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${asset.parentPortfolioItemIds![0].title}',
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '100' + 'views'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 14.sp,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Padding(
          //   padding: EdgeInsets.only(bottom: 20.h),
          //   child: SizedBox(
          //     width: double.infinity,
          //     child: Container(
          //         margin: EdgeInsets.symmetric(horizontal: 20.w),
          //         child: CustomButton(
          //           buttonLabel: '',
          //           borderSide: BorderSide.none,
          //           backgroundColor: AppColors.buttonColor,
          //           child: Center(
          //             child: Padding(
          //               padding: EdgeInsets.only(left: 40.w, right: 40.w),
          //               child: Text(
          //                 'manageAsset'.tr,
          //                 maxLines: 1,
          //                 textAlign: TextAlign.center,
          //                 overflow: TextOverflow.ellipsis,
          //                 style: interTextStyle.copyWith(
          //                   fontSize: 18.0.sp,
          //                   fontWeight: FontWeight.w700,
          //                   color: AppColors.textWhiteColor,
          //                 ),
          //               ),
          //             ),
          //           ),
          //           onPressed: onEditAssetsTap 
          //           // () async {
          //           //   Log.d('Manage asset action');
          //           // },
          //         )),
          //   ),
          // ),
        ],
      ),
    );
  }
}

Widget splitDetailsOption({
  required String optionTitle,
  required Color optionToggleColor,
  required IconData triggerIcon,
  required Widget child,
  bool? isSeeAllVisible,
  void Function()? onTap,
  void Function()? editTap,
  void Function()? seeAll,
}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 20.0),
    decoration: BoxDecoration(
      color: Color(0xFF1D2335),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(
        color: Colors.white.withOpacity(0.1),
        width: 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: onTap,
              child: Row(
                children: [
                  Container(
                    width: 4.0,
                    height: 16.0,
                    decoration: BoxDecoration(
                      color: optionToggleColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(12.r),
                        bottomRight: Radius.circular(12.r),
                      ),
                    ),
                  ),
                  SizedBox(width: 15.0),
                  Icon(
                    triggerIcon,
                    color: Colors.white,
                  ),
                  SizedBox(width: 10.0),
                  Text(
                    optionTitle,
                    style: interTextStyle.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: GestureDetector(
                onTap: editTap,
                child: Image.asset(
                  width: 20.w,
                  height: 20.h,
                  AppImages.pencilSquare,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.0),
        Divider(
          color: Color(0xFF364670),
          thickness: 1,
          height: 1,
        ),
        SizedBox(height: 16.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: child,
        ),
      ],
    ),
  );
}

imgSelectionOption({
  required IconData optionIcon,
  required String optionText,
  required void Function()? onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.0),
        color: AppColors.disableButtonColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            optionIcon,
            color: Colors.white,
            size: 24.0,
          ),
          Text(
            optionText,
            style: interTextStyle.copyWith(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget splitImage({required imageUrl, required bearerToken}) {
  Log.d('SPLIT IMAGE START :-------');
  Log.d('IMAGE URL - $imageUrl');
  Log.d('BEARER TOKEN $bearerToken');
  Log.d('SPLIT IMAGE END :-------');
  return ClipRRect(
    borderRadius: BorderRadius.circular(12.0.w),
    child: Image.network('$imageUrl?v=${DateTime.now().millisecondsSinceEpoch}',
        fit: BoxFit.cover,
        height: 160.0.h,
        width: 400.0.w,
        errorBuilder: (context, url, error) => networkImage(
            imageUrl: AppImages.splitDefaultImage,
            boxFit: BoxFit.cover,
            height: 160.0.h,
            width: 400.0.w,
            borderRadius: BorderRadius.circular(12.0.w)),
        loadingBuilder: (context, widgets, loadingProgress) {
          if (loadingProgress == null) {
            return widgets;
          }

          return backdropCustomShimmer(
            child: Container(
              height: 160.0.h,
              width: 400.0.w,
              decoration: BoxDecoration(
                color: Colors.white,
              ),
            ),
          );
        }),
  );
}

alertDialog(
    {required title, required subTitle, required VoidCallback onConfirm}) {
  return Get.dialog(
    barrierDismissible: false,
    SimpleDialog(
      backgroundColor: Color(0xFF1d2336),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      children: [
        SizedBox(height: 20.0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: interTextStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.sp,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.0.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            subTitle,
            style: interTextStyle.copyWith(
              color: AppColors.secondaryTextColor,
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(height: 20.0.h),
        Divider(
          color: AppColors.dividerColor,
          thickness: 1.5,
        ),
        SizedBox(height: 10.0.h),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      border: Border.all(
                        color: AppColors.whiteColor,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'cancel'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 18.0.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.0.w),
              Expanded(
                child: GestureDetector(
                  onTap: onConfirm,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    decoration: BoxDecoration(
                      color: AppColors.confirmButtonColor,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    child: Center(
                      child: Text(
                        'yes'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 18.0.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
