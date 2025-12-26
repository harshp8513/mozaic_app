import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/identification_flow/controllers/identification_controller.dart';
import 'package:mozaic/app/modules/identification_flow/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

class SelectTypeView extends StatefulWidget {
  const SelectTypeView({super.key});

  @override
  State<SelectTypeView> createState() => _SelectTypeViewState();
}

class _SelectTypeViewState extends State<SelectTypeView> {
  List<Map> data = [
    {
      'icon': AppImages.userRound,
      'title': 'individual',
      'description': 'individualDescription',
    },
    {
      'icon': AppImages.building,
      'title': 'business',
      'description': 'businessDescription',
    },
  ];

  final c = Get.put(IdentificationController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'IdentificationAccountTypeView');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          identificationFlowHeadings(text: 'accountType'.tr),
          SizedBox(height: 20.0.h),
          ListView.builder(
            itemCount: data.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) => Obx(
              () => GestureDetector(
                onTap: () {
                  c.selectedTypeIndex.value = index;
                  c.selectedIcon.value = data[index]['icon'];
                  if (index == 0) {
                    c.selectedType.value = 'individual';
                  } else {
                    c.selectedType.value = 'business';
                  }
                },
                child: _type(
                  icon: data[index]['icon'],
                  title: data[index]['title'],
                  description: data[index]['description'],
                  index: index,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _type({
    required String icon,
    required String title,
    required String description,
    required int index,
  }) {
    return Container(
      padding: EdgeInsets.all(20.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: AppColors.disableButtonColor,
        borderRadius: BorderRadius.circular(12.0),
        border: c.selectedTypeIndex.value == index
            ? const GradientBoxBorder(
                width: 2.0,
                gradient: LinearGradient(
                  stops: [0, 1],
                  begin: Alignment(0.20, -0.7),
                  end: Alignment(0.40, 0.7),
                  colors: [
                    Color(0xFF9821FF),
                    Color(0xFF54BFFF),
                  ],
                ),
              )
            : Border.all(
                color: Colors.transparent,
                width: 2.0,
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 55.0.h,
            width: 55.0.w,
            padding: EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF364670),
            ),
            child: Container(
              padding: EdgeInsets.all(13.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF1D2335),
              ),
              child: Image.asset(icon),
            ),
          ),
          SizedBox(height: 12.0.h),
          Text(
            title.tr,
            style: interTextStyle.copyWith(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.0.h),
          Text(
            description.tr,
            style: interTextStyle.copyWith(
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

Widget sendMoneyOption({
  required IconData icon,
  required String title,
  required String desc,
  required void Function() onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(14.0.w),
      ),
      padding: EdgeInsets.all(16.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 50.0.w,
            width: 50.0.w,
            decoration: BoxDecoration(
              color: Color(0xFF1D2335),
              shape: BoxShape.circle,
              border: Border.all(
                color: Color(0xFF364670),
              ),
            ),
            child: Icon(
              icon,
              color: Color(0xFFC3B8FA),
              size: 32.0.sp,
            ),
          ),
          SizedBox(height: 8.0.h),
          Text(
            desc,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.0.sp,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
