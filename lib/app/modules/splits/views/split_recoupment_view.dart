import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/splits/controllers/split_recoupment_controller.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class SplitRecoupmentView extends StatefulWidget {
  SplitRecoupmentView({Key? key}) : super(key: key);

  @override
  State<SplitRecoupmentView> createState() => _SplitRecoupmentViewState();
}

class _SplitRecoupmentViewState extends State<SplitRecoupmentView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SplitRecoupmentView');
  }
  final _controller = Get.put(SplitRecoupmentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'recoupments'.tr,
          style: interTextStyle.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {},
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1.6, 0.3),
            radius: 2.94,
            colors: [
              Color(0xFF5548B6),
              Color(0xFF29214C),
              Color(0xFF080612),
              Color(0xFF400F80),
            ],
            stops: [0.1797, 0.636, 0.7687, 1.0],
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + 56.h),
            Padding(
              padding: EdgeInsets.all(20.w),
              child: _buildTotalSection(),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFF1D2335),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: _buildRecoupmentList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSection() {
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildTotalItem(
              'totalRecoupment'.tr,
              '\$${_controller.totalRecoupment.value}',
            ),
            _buildTotalItem(
              'amountRemaining'.tr,
              '\$${_controller.amountRemaining.value}',
            ),
          ],
        ));
  }

  Widget _buildRecoupmentList() {
    return Obx(() => Column(
          children: _controller.recoupmentList.map((item) => RecoupmentCard(
            imageUrl: item['imageUrl'],
            name: item['name'],
            role: item['role'],
            totalAmount: item['totalAmount'].toString(),
            amountRecouped: item['amountRecouped'].toString(),
            remaining: item['remaining'].toString(),
            progress: (item['progress'] as num).toDouble(),
            description: item['description'],
          )).toList(),
        ));
  }

  Widget _buildTotalItem(String title, String amount) {
    return AmountInfoWidget(
      title: title,
      amount: amount,
    );
  }
}
