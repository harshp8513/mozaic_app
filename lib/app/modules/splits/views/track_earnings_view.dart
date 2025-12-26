import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/home/widget/common_widgets.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/splits/controllers/track_earnings_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

class TrackEarningsView extends StatefulWidget {
  const TrackEarningsView({Key? key}) : super(key: key);

  @override
  State<TrackEarningsView> createState() => _TrackEarningsViewState();
}

class _TrackEarningsViewState extends State<TrackEarningsView>
    with SingleTickerProviderStateMixin {
  late final TrackEarningsController _c;
  late TabController _tabController;
  final authService = Get.find<AuthenticationService>();
  final _paymentController = Get.put(PaymentTabController());

  String checkTransactionType(TransactionDetail transactionDetail) {
    return authService.user.value.tenantId == null ||
            authService.user.value.tenantId!.isEmpty
        ? '+'
        : transactionDetail.to!.userId == null &&
                transactionDetail.from!.userId ==
                    authService.user.value.tenantId!
            ? '-'
            : transactionDetail.to!.userId == authService.user.value.tenantId!
                ? '+'
                : '-';
  }

  String getTransactionProfile(TransactionDetail transactionDetail) {
    String status = checkTransactionType(transactionDetail);
    if (status == '-') {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.to!.userAccountId!}'
          '?avatar-type=profile#';
    } else {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.from!.userAccountId!}'
          '?avatar-type=profile#';
    }
  }

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'TrackEarningsView');
    _c = Get.put(TrackEarningsController());
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1D2335),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'trackEarnings'.tr,
          style: interTextStyle.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              padding: EdgeInsets.all(16.w),
              child: typeTab(
                controller: _tabController,
                tabs: [
                  Tab(text: 'contractEarning'.tr),
                  Tab(text: 'yourEarnings'.tr),
                ],
                onTap: (val) {
                  print('val :: ${val}');
                },
              ),
            ),
            splitBalanceBox(
              onTap: () async {},
              title: 'youEarnedInTotal'.tr,
              splitBalance: 1.00,
              showBtn: true,
              btnTitle: 'withdraw'.tr,
              hideBottomView: true,
            ),
            SizedBox(height: 16.h),
            _buildTabBar(),
            SizedBox(height: 24.h),
            _buildAmountAndPeriod(),
            Container(
              height: MediaQuery.of(context).size.height * 0.30,
              padding: EdgeInsets.only(top: 24.h),
              child: _buildChart(),
            ),
            TransactionList(),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  // Add this to your controller variables at the top of the state class
  RxInt selectedTab = 0.obs;

  Widget _buildTabBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Divider(
            color: Color(0xFF364670),
            thickness: 1,
            height: 1,
          ),
          SizedBox(height: 24.h),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => selectedTab.value = 0,
                  child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'fromAsset'.tr,
                            style: interTextStyle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(
                                  selectedTab.value == 0 ? 1.0 : 0.5),
                            ),
                          ),
                        ],
                      )),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => selectedTab.value = 1,
                  child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'recoupment'.tr,
                            style: interTextStyle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(
                                  selectedTab.value == 1 ? 1.0 : 0.5),
                            ),
                          ),
                        ],
                      )),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Stack(
            children: [
              Container(
                height: 1.h,
                color: Color(0xFF364670),
              ),
              Obx(() => AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    width: MediaQuery.of(context).size.width * 0.5 - 16.w,
                    height: 2.h,
                    margin: EdgeInsets.only(
                        left: selectedTab.value == 1
                            ? MediaQuery.of(context).size.width * 0.5
                            : 0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF6E56F8),
                          Color(0xFF6E56F8).withOpacity(0.0),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  // Add this to your state class
  RxString selectedPeriod = '30 days'.obs;

  Widget _buildAmountAndPeriod() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '\$40,870',
            style: interTextStyle.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Color(0xFF364670),
                width: 1,
              ),
            ),
            child: PopupMenuButton<String>(
              offset: Offset(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              color: Color(0xFF2A334C),
              itemBuilder: (context) => [
                'today'.tr,
                '7' + ' days'.tr,
                '15' + ' days'.tr,
                '30' + ' days'.tr,
                '3' + 'months'.tr,
              ]
                  .map((String period) => PopupMenuItem<String>(
                        value: period,
                        child: Text(
                          period,
                          style: interTextStyle.copyWith(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ))
                  .toList(),
              onSelected: (String value) {
                selectedPeriod.value = value;
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Obx(() => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedPeriod.value,
                          style: interTextStyle.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.white,
                          size: 16.w,
                        ),
                      ],
                    )),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: LineChart(
        duration: const Duration(milliseconds: 1000),
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 250,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Color(0xFF364670),
                strokeWidth: 1.0,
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
                  const months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec'
                  ];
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
              tooltipPadding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
            getTouchedSpotIndicator:
                (LineChartBarData barData, List<int> spotIndexes) {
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
          maxY: _c.getMaxY() + 1, // Add 1 to avoid showing the max value label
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

  Widget TransactionList() {
    return Column(children: [
      // Transaction view
      SizedBox(height: 8.h),
      Container(
        color: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 0.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'recentTransactions'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 18.0.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              _paymentController.recentTransactionList.length > 3
                  ? TextButton(
                      onPressed: () {
                        Get.toNamed('/transaction-history-view');
                      },
                      child: Text(
                        'viewAll'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC3B8FA),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFFC3B8FA),
                          height: 1.0,
                        ),
                      ),
                    )
                  : SizedBox(
                      height: 50.0.h,
                    ),
            ],
          ),
        ),
      ),
      Container(
        color: Colors.transparent,
        child: Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 10.h),
            child: _paymentController.recentTransactionList.isEmpty
                ? SizedBox(
                    height: 100.h,
                    child: Center(
                      child: Text(
                        'noTransactionFound'.tr,
                        style: interTextStyle.copyWith(
                          color: Colors.white,
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                : // Projects / Splits / Simple Contract
                Container(
                    color: Colors.transparent,
                    child: ListView.builder(
                      itemCount:
                          _paymentController.recentTransactionList.length > 3
                              ? 3
                              : _paymentController.recentTransactionList.length,
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        TransactionDetail userTransaction =
                            _paymentController.recentTransactionList[index];
                        return transactionBox(
                          image: getTransactionProfile(userTransaction),
                          userName: userTransaction.direction == 'transfer'
                              ? 'balanceTransfer'.tr
                              : userTransaction.direction == 'payout' &&
                                      userTransaction.status == 'PayoutFailed'
                                  ? getCardNumForTransaction(userTransaction)
                                  : userTransaction.object == 'payment-transfer'
                                      ? getCardNumForTransaction(
                                          userTransaction)
                                      : getUserNameForTransaction(
                                          userTransaction),
                          transactionType:
                              checkTransactionType(userTransaction),
                          quantity: userTransaction.amount!.formattedQuantity!,
                          transactionDate: userTransaction.transactionDate!,
                          status: userTransaction.paymentDisplayStatus!,
                          memo: userTransaction.memo ?? '',
                          isTransferred: userTransaction.direction == 'transfer'
                              ? true
                              : userTransaction.direction == 'payout' &&
                                      userTransaction.status == 'PayoutFailed'
                                  ? true
                                  : userTransaction.object == 'payment-transfer'
                                      ? true
                                      : false,
                          onTap: () {
                            _c.setSelectedTransactionIndex(index);
                            Get.toNamed(
                              Routes.TRANSACTION_DETAIL_VIEW,
                              arguments: [userTransaction],
                            );
                          },
                        );
                      },
                    ),
                  )),
      ),
    ]);
  }

  String getCardNumForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    String paymentMethod = '';

    paymentMethod = transactionDetail.paymentProcessingDetail!.paymentMethod! ==
            'bank_account'
        ? 'bankAccount'.tr
        : transactionDetail.paymentProcessingDetail!.paymentMethod!;
    userName = paymentMethod +
        ' ****' +
        transactionDetail.paymentProcessingDetail!.last4Digits!;

    return userName;
  }

  String getUserNameForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    if (_paymentController.authService.user.value.tenantId == null ||
        _paymentController.authService.user.value.tenantId!.isEmpty) {
      userName = transactionDetail.from!.name!;
    } else if (transactionDetail.to!.userId == null &&
        transactionDetail.from!.userId ==
            _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.to!.name!;
    } else if (transactionDetail.to!.userId ==
        _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.from!.name!;
    } else {
      userName = transactionDetail.to!.name!;
    }
    return userName;
  }
}
