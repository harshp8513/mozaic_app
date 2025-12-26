import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/splits/controllers/split_agreements_controller.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class SplitAgreementsView extends StatefulWidget {
  SplitAgreementsView({Key? key}) : super(key: key);

  @override
  State<SplitAgreementsView> createState() => _SplitAgreementsViewState();
}

class _SplitAgreementsViewState extends State<SplitAgreementsView> {
  late final SplitAgreementsController _c;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SplitAgreementsView');
    _c = Get.put(SplitAgreementsController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1D2335),
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'splitAgreements'.tr,
          style: interTextStyle.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Color(0xFF1D2335),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {
              // Add menu options if needed
            },
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: GetX<SplitAgreementsController>(
        init: _c,
        builder: (controller) => ListView.separated(
          padding: EdgeInsets.all(20.w),
          itemCount: controller.splitAgreements.length,
          separatorBuilder: (context, index) => Divider(
            color: Colors.white.withOpacity(0.1),
            height: 1,
          ),
          itemBuilder: (context, index) {
            final agreement = controller.splitAgreements[index];
            return SplitAgreementItem(
              agreement: agreement,
              onTap: () {
                // Handle tap
              },
            );
          },
        ),
      ),
    );
  }
}
