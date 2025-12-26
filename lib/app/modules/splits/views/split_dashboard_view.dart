import 'dart:io';
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/splits/controllers/split_dashboard_controller.dart';
import 'package:mozaic/app/modules/splits/views/owner_split_builder_view.dart';
import 'package:mozaic/app/modules/splits/views/split_detail_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';
import 'package:mozaic/app/widgets/shimmer/splits_list_shimmer.dart';
import 'package:mozaic/app/widgets/shimmer/top_collaborators_list_shimmer.dart';

class SplitDashboardView extends StatefulWidget {
  const SplitDashboardView({Key? key}) : super(key: key);

  @override
  State<SplitDashboardView> createState() => _SplitDashboardViewState();
}

class _SplitDashboardViewState extends State<SplitDashboardView> {
  late final SplitDashboardController _c;
  final authService = Get.find<AuthenticationService>();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isScrolled = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _c = Get.put(SplitDashboardController());
    FireBaseAnalytics.logEvent(page: 'SplitDashboardView');
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isScrolled.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 0 && !_isScrolled.value) {
      _isScrolled.value = true;
    } else if (_scrollController.offset <= 0 && _isScrolled.value) {
      _isScrolled.value = false;
    }
  }

  int collabIds = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF171725),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder<bool>(
          valueListenable: _isScrolled,
          builder: (context, isScrolled, child) {
            return Container(
              decoration: BoxDecoration(
                color: isScrolled ? Color(0xFF171725) : Colors.transparent,
              ),
              padding: EdgeInsets.only(bottom: 15.0),
              child: CustomAppBar(
                isLeadingWidget: false,
                isMiddleWidget: true,
                isTrailingWidget: false,
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  // bottom: Platform.isAndroid ? 20.0 : 0,
                  // top: Platform.isAndroid ? 10.0 : 0,
                ),
                middleWidget: Text(
                  'splits'.tr,
                  style: interTextStyle.copyWith(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _c.getTopCollaborators();
          _c.getAllSplitsDetails();
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                  child: Text(
                    'portfolioOverview'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                _buildChart(),
                SizedBox(height: 24.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: ElevatedButton(
                    onPressed: () async {
                      await _c.createSplitAsDraft().then((value) {
                        Get.toNamed(Routes.EMPTY_SPLIT_BUILDER_VIEW);
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF6154FD),
                      minimumSize: Size(double.infinity, 56.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 8.w),
                        Text(
                          'createNewSplit'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                _buildTopCollaborators(),
                _buildAllSplits(),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCollaborators() {
    return Padding(
      padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'topCollaborators'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Obx(
                () => _c.collaboratorList.length >= 10
                    ? InkWell(
                        onTap: () {
                          // showCollaboratorsBottomSheet();
                          Get.toNamed(Routes.TOP_COLLABORATORS_VIEW);
                        },
                        child: Text('seeAll'.tr, style: interTextStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700, color: AppColors.lightPurpleColor, decoration: TextDecoration.underline)),
                      )
                    : SizedBox(
                        width: 0.0,
                      ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 90.0.h,
            child: Obx(
              () => _c.isCollaboratorsLoading.value
                  ? TopCollaboratorsListShimmer()
                  : _c.collaboratorList.length > 0
                      ? Obx(
                          () => ListView.builder(
                            itemCount: _c.collaboratorList.length >= 10 ? 10 : _c.collaboratorList.length,
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.only(right: 20.0),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(50.0),
                                    child: networkImage(
                                      imageUrl: _c.collaboratorList[index].avatarUrl ?? '',
                                      height: 62.0.h,
                                      width: 62.0.h,
                                    ),
                                  ),
                                  SizedBox(height: 4.0),
                                  SizedBox(
                                    width: 60.0.w,
                                    child: Text(
                                      _c.collaboratorList[index].knownName ?? 'NaN',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: interTextStyle.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.secondaryTextColor,
                                        fontSize: 14.0.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                AppImages.noCollaborators,
                                width: 56.w,
                                height: 56.w,
                              ),
                              SizedBox(width: 12.w),
                              Text(
                                'noCollaboratorsAdded'.tr,
                                style: interTextStyle.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllSplits() {
    return Padding(
      padding: EdgeInsets.all(24.h),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'allSplits'.tr,
              style: interTextStyle.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Obx(
              () => _c.splitsDetailsList.length > 4
                  ? InkWell(
                      onTap: () {
                        Get.toNamed(Routes.COLLABS_VIEW);
                      },
                      child: Text('seeAll'.tr, style: interTextStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700, color: AppColors.lightPurpleColor, decoration: TextDecoration.underline)),
                    )
                  : SizedBox(width: 0.0),
            )
          ],
        ),
        SizedBox(height: 12.h),
        Obx(
          () => _c.isSplitsLoading.value == false
              ? _c.splitsDetailsList.length > 0
                  ? GridView.builder(
                      itemCount: _c.splitsDetailsList.length < 4 ? _c.splitsDetailsList.length : 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16.0,
                        // mainAxisSpacing: 16.0,
                        childAspectRatio: 0.7.h,
                      ),
                      itemBuilder: (context, index) => GestureDetector(
                        onTap: () {
                          if (authService.user.value.tenantId == _c.splitsDetailsList[index].owner!.userId && !_c.splitsDetailsList[index].isActive) {
                            Get.to(() => OwnerSplitBuilderView(
                              isFromSelectSplit: true,
                              splitList: _c.splitsDetailsList[index],
                            ));
                          } else {
                            Get.to(
                              SplitDetailView(
                                // fromWhere: Routes.COLLABS_VIEW,
                                contractID: _c.splitsDetailsList[index].contractId,
                              ),
                            );
                            // Get.toNamed(
                            //   Routes.SPLIT_DETAIL_VIEW,
                            //   arguments: {
                            //     // 'splitData': _c.splitsDetailsList[index],
                            //     'contractId': _c.splitsDetailsList[index].contractId,
                            //   },
                            // );
                          }
                          // Get.to(() => OwnerSplitBuilderView(
                          //   isFromSelectSplit: true,
                          //   splitList: _c.splitsDetailsList[index],
                          // ));
                          // Get.toNamed(
                          //   '/split-detail-view',
                          //   arguments: {
                          //     'splitData': _c.splitsDetailsList[index],
                          //   },
                          // )!
                          //     .then((value) {
                          //   _c.getAllSplitsDetails();
                          // });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15.0),
                              child: SizedBox(
                                height: 160.0.h,
                                width: 400.0.w,
                                child: Stack(
                                  children: [
                                    splitImage(imageUrl: _c.getImageUrl(contractId: _c.splitsDetailsList[index].contractId ?? ''), bearerToken: _c.bearerToken),
                                    _c.splitsDetailsList[index].splitTiers!.isNotEmpty && _c.splitsDetailsList[index].splitTiers![0].descendents!.isNotEmpty && _c.splitsDetailsList[index].splitTiers![0].descendents!.isNotEmpty && _c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.isNotEmpty ? Container(
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8.0.w),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            width: 70.0.w,
                                            bottom: 8.0.w,
                                            right: 12.0.w,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                if (_c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.length > 0)
                                                  for (int i = 0; i < (_c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.length > 2 ? 2 : _c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.length); i++)
                                                    Container(
                                                      margin: EdgeInsets.symmetric(vertical: 0),
                                                      child: Align(
                                                          widthFactor: 0.5,
                                                          child: Container(
                                                            height: 30.0,
                                                            width: 30.0,
                                                            decoration: BoxDecoration(
                                                              shape: BoxShape.circle,
                                                              border: Border.all(
                                                                color: Colors.black,
                                                                width: 2.0,
                                                              ),
                                                            ),
                                                            child: networkImage(
                                                                borderRadius: BorderRadius.circular(15),
                                                                imageUrl:
                                                                '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${_c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents![i].to!.userAccountId}?avatar-type=profile#'),
                                                          )),
                                                    )
                                              ],
                                            ),
                                          ),
                                          if (_c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.length > 2)
                                            Positioned(
                                              width: 20.0.w,
                                              bottom: 8.0.w,
                                              right: 14.0.w,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    margin: EdgeInsets.symmetric(vertical: 0),
                                                    child: Align(
                                                      widthFactor: 0.5,
                                                      child: CircleAvatar(
                                                        radius: 16.0.w,
                                                        backgroundColor: Colors.black,
                                                        child: CircleAvatar(
                                                          backgroundColor: Colors.white,
                                                          radius: 14.0.w,
                                                          child: Center(
                                                            child: Text(
                                                              '${_c.splitsDetailsList[index].splitTiers![0].descendents![0].descendents!.length - 2}+',
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 14.sp,
                                                                fontWeight: FontWeight.w600,
                                                                height: 0.5,
                                                                color: const Color(0xFF171725),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            )
                                        ],
                                      ),
                                    ) : const SizedBox(),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Text(
                              _c.splitsDetailsList[index].title ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontSize: 16.0.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              // '',
                              '${DateFormat('yMMMMd').format(_c.splitsDetailsList[index].startDate!)} - ${_c.splitsDetailsList[index].endDate ?? 'present'.tr}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: interTextStyle.copyWith(
                                fontSize: 14.0.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50.0),
                                border: Border.all(color: _c.splitsDetailsList[index].isActive ?? false ? Color(0xFF5DFE98) : Color(0xFFD9D9D9)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(5.0),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _c.splitsDetailsList[index].isActive ? Color(0xFF5DFE98).withOpacity(0.2) : Color(0xFFD9D9D9).withOpacity(0.2),
                                    ),
                                    child: Container(
                                      height: 6.0,
                                      width: 6.0,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _c.splitsDetailsList[index].isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 5.0),
                                  Text(
                                    !_c.splitsDetailsList[index].isActive
                                        ? 'deActive'.tr
                                        : !_c.splitsDetailsList[index].isActive
                                            ? 'inDraft'.tr
                                            : 'active'.tr,
                                    style: interTextStyle.copyWith(
                                      color: _c.splitsDetailsList[index].isActive ? Color(0xFF5DFE98) : Color(0xFFD9D9D9),
                                      fontSize: 14.0.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            AppImages.noSplits,
                            width: 80.w,
                            height: 80.w,
                          ),
                          SizedBox(height: 10.w),
                          Text(
                            'noSplitsAdded'.tr,
                            style: interTextStyle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    )
              : SplitsListShimmer(),
        ),
      ]),
    );
  }

  // Update the chart widget with new styling
  Widget _buildChart() {
    return Container(
      height: 300.h,
      padding: EdgeInsets.only(top: 20.h, left: 20.w, right: 20.w),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 250,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Color(0xFF364670),
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              axisNameSize: 1,
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                  if (value.toInt() < 0 || value.toInt() >= months.length) {
                    return const Text('');
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Text(
                      months[value.toInt()],
                      style: interTextStyle.copyWith(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 10.sp,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 250,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  if (value >= 1001) {
                    return const Text('');
                  }
                  return Text(
                    value.toInt().toString(),
                    style: interTextStyle.copyWith(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11.sp,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(
                color: Color(0xFF364670),
                width: 1,
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: Color(0xFF2A334C),
              tooltipRoundedRadius: 8,
              tooltipPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              tooltipMargin: 16,
              fitInsideVertically: true,
              fitInsideHorizontally: true,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  return LineTooltipItem(
                    '${barSpot.y.toStringAsFixed(2)} USD\n',
                    interTextStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                    children: [
                      TextSpan(
                        text: _c.getTooltipDate(barSpot.x.toInt()),
                        style: interTextStyle.copyWith(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
            getTouchLineStart: (data, index) => 0,
            getTouchLineEnd: (data, index) => double.infinity,
            getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
              return spotIndexes.map((spotIndex) {
                return TouchedSpotIndicatorData(
                  FlLine(
                    color: Color(0xFF95D4FF),
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                  FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 5,
                        color: Colors.white,
                        strokeWidth: 2.5,
                        strokeColor: Color(0xFF6E56F8),
                      );
                    },
                  ),
                );
              }).toList();
            },
          ),
          minX: 0,
          maxX: 11,
          minY: _c.getMinY(),
          maxY: _c.getMaxY() + 1,
          // Add 1 to avoid showing the max value label
          lineBarsData: [
            LineChartBarData(
              spots: _c.getChartData(),
              isCurved: true,
              curveSmoothness: 0.35,
              color: Color(0xFF6E56F8),
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: false, // Hide all default dots
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF6E56F8).withOpacity(0.3),
                    Color(0xFF6E56F8).withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showCollaboratorsBottomSheet() {
    Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: const Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: GestureDetector(
            onTap: () => disposeKeyboard(),
            child: Container(
              height: Get.height * 0.88,
              decoration: const BoxDecoration(
                color: Color(0xFF1D2335),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 16.0.h),
                  Container(
                    height: 5.0.h,
                    width: 40.0.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0D5DD).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'topCollaborators'.tr,
                          style: interTextStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.0.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Icon(Icons.close_rounded, size: 24.0, color: AppColors.whiteColor),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Obx(
                    () => searchField(
                      controller: _c.collaboratorsSearchController.value,
                      onChanged: (value) {
                        _c.searchList(value);
                      },
                    ),
                  ),
                  SizedBox(height: 24.0.h),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Obx(() => (_c.isSearchActive.value && _c.searchedCollaboratorList.length > 0) || (_c.isSearchActive.value == false && _c.collaboratorList.length > 0)
                          ? ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _c.isSearchActive.value == true ? _c.searchedCollaboratorList.length : _c.collaboratorList.length,
                              itemBuilder: (context, index) {
                                var item = _c.isSearchActive.value == true ? _c.searchedCollaboratorList[index] : _c.collaboratorList[index];
                                return Container(
                                  padding: EdgeInsets.all(16.0),
                                  margin: EdgeInsets.only(bottom: 8.0),
                                  decoration: BoxDecoration(
                                    color: AppColors.disableButtonColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      style: BorderStyle.solid,
                                      color: AppColors.dividerColor,
                                      width: 1.0.w, // assuming you're using flutter_screenutil
                                    ),
                                  ),
                                  child: listTile(
                                    spaceTitleSubTitle: 0.0,
                                    spaceSubTitleThreeLine: 0.0,
                                    title: Text(item.knownName!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: interTextStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16.0.sp,
                                          color: AppColors.whiteColor,
                                        )),
                                    subTitle: Text(item.emailAddresses![0].address.toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: interTextStyle.copyWith(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.0.sp,
                                          color: AppColors.secondaryTextColor,
                                        )),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(100),
                                      child: Image.network(
                                        item.avatarUrl!,
                                        width: 40.0.w,
                                        height: 40.0.h,
                                        // fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            )
                          : Text('collaboratorsNotFound'.tr)),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget searchField({
    required void Function(String) onChanged,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.0),
      child: TextFormField(
        controller: controller,
        cursorColor: Colors.white,
        keyboardType: TextInputType.text,
        style: interTextStyle.copyWith(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF364670)),
            borderRadius: BorderRadius.circular(8.0),
          ),
          hintText: 'search'.tr,
          hintStyle: interTextStyle.copyWith(
            fontSize: 16.0.sp,
            fontWeight: FontWeight.w500,
            color: Color(0xFF747C91),
          ),
          prefixIcon: const Icon(CupertinoIcons.search),
          prefixIconColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.focused) ? Colors.white : Colors.grey),
          contentPadding: EdgeInsets.fromLTRB(6.0.w, 8.0.h, 6.0.w, 8.0.h),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF364670)),
            borderRadius: BorderRadius.circular(8.0.w),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF364670)),
            borderRadius: BorderRadius.circular(8.0.w),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
