import 'dart:async';
import 'dart:io';

import 'package:cr_calendar/cr_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/contract_status/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_shimmer.dart';
import 'package:mozaic/app/widgets/shimmer/contract_review_view_shimmer.dart';
import 'package:mozaic/flavors/build_config.dart';
import '../../../data/app_colors.dart';
import '../../../data/app_data.dart';
import '../../../widgets/custom_recoupment_slider.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/contract_detail_controller.dart';

class ContractDetailView extends StatefulWidget {
  const ContractDetailView({Key? key}) : super(key: key);

  @override
  State<ContractDetailView> createState() => _ContractDetailViewState();
}

class _ContractDetailViewState extends State<ContractDetailView> with TickerProviderStateMixin {
  Timer? tooltipTimer;
  final _c = Get.put(ContractDetailController());
  final _homeController = Get.find<HomeController>();
  final _dashboardController = Get.find<DashboardController>();
  late TabController _tabController;
  final authService = Get.find<AuthenticationService>();
  late CrCalendarController _calendarController;
  final _monthNameNotifier = ValueNotifier<String>('');
  final _currentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ContractDetailView');
    _setTexts(_currentDate.year, _currentDate.month);
    _createExampleEvents();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _monthNameNotifier.dispose();
    _calendarController.dispose();
    tooltipTimer?.cancel();
    super.dispose();
  }

  void _onCalendarPageChanged(int year, int month) {
    _setTexts(year, month);
  }

  void _createExampleEvents() {
    _calendarController = CrCalendarController(
      onSwipe: _onCalendarPageChanged,
    );
  }

  void _setTexts(int year, int month) {
    final date = DateTime(year, month);
    _monthNameNotifier.value = date.format('MMMM yyyy');
  }

  Color transStatusColor(String status) {
    Color clr = const Color(0xFF5DFE98);
    status == 'posted' || status == 'sent' || status == 'completed' || status == 'received'
        ? clr = Color(0xFF5DFE98)
        : status == 'pending' || status == 'processing'
            ? clr = Color(0xFF31E1F9)
            : status == 'declined' || status == 'suspended'
                ? clr = Color(0xFFFE768E)
                : clr = Color(0xFFFE768E);

    return clr;
  }

  String checkTransactionType(TransactionDetail transactionDetail) {
    return authService.user.value.tenantId == null || authService.user.value.tenantId!.isEmpty
        ? '+'
        : transactionDetail.to!.userId == null && transactionDetail.from!.userId == authService.user.value.tenantId!
            ? '-'
            : transactionDetail.to!.userId == authService.user.value.tenantId!
                ? '+'
                : '-';
  }

  String getTransactionProfile(TransactionDetail transactionDetail) {
    String status = checkTransactionType(transactionDetail);
    if (status == '-') {
      return '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.getAvatars}/${transactionDetail.to!.userAccountId!}'
          '?avatar-type=profile#';
    } else {
      return '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.getContacts}/${transactionDetail.from!.userAccountId!}'
          '?avatar-type=profile#';
    }
  }

  String getCollaboratorsProfile(FlatRateTerm flatRateTerm) {
    // return '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${flatRateTerm.to!.userAccountId!}?avatar-type=profile&initials=${getInitials(flatRateTerm.to!.firstName!, flatRateTerm.to!.lastName!)}';
    return '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${flatRateTerm.to!.userAccountId!}?avatar-type=profile';
  }

  @override
  Widget build(BuildContext context) {
    final data = ModalRoute.of(context)!.settings.arguments;
    if (data != null) {
      Log.d("Contract id from notification ---- ${(data as Map)['contractId']}");
      // _c.getContract((data)['contractId']).then((value) {
      //   _c.isContractLoading.value = false;
      // });
    } else {
      Log.d('Contract id from List ---- ${_dashboardController.contractListHelper}');
      _c.contract =
          _dashboardController.contractListHelper[_c.selectedContractIndex.value];
      _c.getTransactionList(_c.contract!.contractId!);
      _c.getEarnings(_c.contract!.contractId!);
    }
    return Scaffold(
      body: Obx(
        () => _c.isContractLoading.value
            ? const ContractReviewViewShimmer()
            : Stack(
                children: [
                  Column(
                    children: [
                      Container(
                        color: AppColors.backgroundColor,
                      ),
                      CustomAppBar(
                        isLeadingWidget: true,
                        isMiddleWidget: true,
                        isTrailingWidget: true,
                        padding: EdgeInsets.only(top: Platform.isAndroid ? 10.0 : 10.0, right: 20.w, left: 20.w),
                        leadingWidget: GestureDetector(
                          onTap: () => Get.back(),
                          child: SizedBox(
                            height: 30.w,
                            width: 30.w,
                            child: Image.asset(
                              AppImages.back,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        middleWidget: Text(
                          'detailProject'.tr,
                          style: interTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600, height: 1.4),
                        ),
                        trailingWidget: const SizedBox(
                          height: 30.0,
                          width: 30.0,
                        ),
                        bottomSafeArea: false,
                      ),
                      SizedBox(height: 20.h),
                      Expanded(
                          child: _c.isContractLoading.isTrue
                              ? SizedBox(
                                  height: kHeight,
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : SingleChildScrollView(
                                  physics: BouncingScrollPhysics(),
                                  child: Column(
                                    children: [
                                      SizedBox(height: 10.h),
                                      //Contract Name
                                      Container(
                                        color: Colors.transparent,
                                        margin: EdgeInsets.only(right: 20.w, left: 20.w),
                                        height: kIsIPad ? 124.h : 114.h,
                                        padding: EdgeInsets.only(left: 8.w),
                                        child: Row(
                                          children: [
                                            Container(
                                              clipBehavior: Clip.antiAlias,
                                              decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(16.0.w),
                                                  border: Border.all(color: Color(0xFF364670), width: 1.0)),
                                              height: 96.w,
                                              width: 96.w,
                                              padding: EdgeInsets.all(4.w),
                                              child: networkImage(
                                                imageUrl: _c.contract!.imageUrl,
                                                boxFit: BoxFit.contain,
                                                isSplit: true,
                                                borderRadius: BorderRadius.circular(12.0.w),
                                              ),
                                            ),
                                            SizedBox(width: 16.0.w),
                                            Expanded(
                                              child: Container(
                                                padding: EdgeInsets.only(top: 8.h),
                                                color: Colors.transparent,
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      width: 60.w,
                                                      padding: EdgeInsets.only(top: 3.h, bottom: 3.h),
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.all(Radius.circular(15.w)),
                                                        color: _c.contract!.isActive.isTrue ? const Color(0xFF5DFE98) : const Color(0xFFFFCA63),
                                                        border: Border.all(
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          _c.contract!.isActive.isTrue ? 'active'.tr : 'pending'.tr,
                                                          style: interTextStyle.copyWith(
                                                            fontSize: 12.sp,
                                                            fontWeight: FontWeight.w600,
                                                            color: Colors.black,
                                                            height: 1.3,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Text(
                                                      _c.contract!.title!,
                                                      style: interTextStyle.copyWith(
                                                        fontSize: 18.sp,
                                                        fontWeight: FontWeight.w600,
                                                        height: 1.35,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Text(
                                                      _c.contract!.activatedAt == null || _c.contract!.activatedAt == ''
                                                          ? '-'
                                                          : DateFormat('yyyy-MM-ddTHH:mm:ss')
                                                              .parse(_c.contract!.activatedAt!, true)
                                                              .format('MMMM dd, yyyy'),
                                                      style: interTextStyle.copyWith(
                                                        fontSize: 14.sp,
                                                        fontWeight: FontWeight.w600,
                                                        height: 1.4,
                                                        color: AppColors.secondaryTextColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 15.h),
                                      separatorLine(),
                                      SizedBox(height: 10.h),
                                      //Contract Earnings
                                      Container(
                                        width: kWidth - 30.w,
                                        padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 4.h),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16.w),
                                          border: Border.all(
                                            color: const Color(0xFF364670),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: !_c.isContractEarningsLoading.value
                                            ? backdropCustomShimmer(
                                                child: Container(
                                                  height: 90.0.h,
                                                  width: kWidth - 65.w,
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(12.0),
                                                  ),
                                                ),
                                              )
                                            : Container(
                                                width: kWidth - 65.w,
                                                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(12.w),
                                                  color: AppColors.buttonColor,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    earnings(
                                                      earningsType: 'contractEarnings',
                                                      amount:
                                                          _c.isPending.isTrue ? '\$0' : '${_c.contractEarning.isEmpty ? '0' : _c.contractEarning}',
                                                    ),
                                                    SizedBox(width: kWidth * 0.1),
                                                    earnings(
                                                      earningsType: 'myEarnings',
                                                      amount: _c.isPending.isTrue ? '\$0' : '${_c.myEarning.isEmpty ? '0' : _c.myEarning}',
                                                    ),
                                                  ],
                                                ),
                                              ),
                                      ),
                                      //Recent Payments
                                      SizedBox(height: 20.h),
                                      Container(
                                        margin: EdgeInsets.only(left: 20.w, right: 20.w),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Text('recentTransactions'.tr,
                                                style: interTextStyle.copyWith(
                                                    fontSize: 16.sp, height: 1.33, fontWeight: FontWeight.w600, color: Colors.white)),
                                            if (_c.transactionData.length > 0 || _c.transactionData.length > 4)
                                              TextButton(
                                                onPressed: () {
                                                  Get.toNamed('/transaction-history-view', arguments: [
                                                    {'isFromContract': true, 'id': '${_c.contract!.contractId!}'}
                                                  ]);
                                                },
                                                child: _c.transactionData.length > 4
                                                    ? Text('viewAll'.tr,
                                                        style: interTextStyle.copyWith(
                                                            fontSize: 14.sp,
                                                            height: 1.33,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors.lightPurpleColor))
                                                    : const SizedBox(),
                                              ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 20.h),
                                      _c.transactionData.length <= 0
                                          ? Container(
                                              // height: 30.h,
                                              padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 20.h),
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  'noPaymentData'.tr,
                                                  style: interTextStyle.copyWith(
                                                      color: AppColors.textWhiteColor, fontSize: 14.sp, fontWeight: FontWeight.w600, height: 1.4),
                                                ),
                                              ))
                                          : Container(
                                              color: Colors.transparent,
                                              child: ListView.builder(
                                                padding: EdgeInsets.zero,
                                                itemCount: _c.transactionData.length > 4 ? 4 : _c.transactionData.length,
                                                shrinkWrap: true,
                                                physics: const NeverScrollableScrollPhysics(),
                                                itemBuilder: (context, index) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      if (_homeController.tansactionsList.value.transactions != null &&
                                                          _homeController.tansactionsList.value.transactions!.isNotEmpty) {
                                                        Get.toNamed(
                                                          Routes.TRANSACTION_DETAIL_VIEW,
                                                          arguments: [_c.transactionData[index]],
                                                        );
                                                      } else {
                                                      }
                                                    },
                                                    child: Container(
                                                        decoration: BoxDecoration(
                                                          color: AppColors.disableButtonColor,
                                                          borderRadius: BorderRadius.circular(12.w),
                                                        ),
                                                        margin: EdgeInsets.only(bottom: 8.h, right: 20.w, left: 20.w),
                                                        height: kIsIPad ? 86.h : 76.h,
                                                        padding: EdgeInsets.only(left: 12.w),
                                                        child: Center(
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            children: [
                                                              Container(
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: const BoxDecoration(shape: BoxShape.circle),
                                                                height: 40.h,
                                                                width: 40.h,
                                                                child: networkImage(imageUrl: getTransactionProfile(_c.transactionData[index])),
                                                              ),
                                                              SizedBox(width: 8.0.w),
                                                              Container(
                                                                color: Colors.transparent,
                                                                width: kWidth - 115.w,
                                                                child: Column(
                                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                  children: [
                                                                    Row(
                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                                      children: [
                                                                        Container(
                                                                          width:
                                                                              200.w,
                                                                          child:
                                                                              Text(
                                                                            '${_c.transactionData.value![index].to!.name}',
                                                                            style: interTextStyle.copyWith(
                                                                                fontSize: 14.sp,
                                                                                fontWeight: FontWeight.w600,
                                                                                height: 1.4,
                                                                                color: Colors.white),
                                                                          ),
                                                                        ),
                                                                        SizedBox(width: 4.h),
                                                                        Text(
                                                                          checkTransactionType(_c.transactionData[index]) +
                                                                              _c.transactionData[index].amount!.formattedQuantity!,
                                                                          style: interTextStyle.copyWith(
                                                                              fontSize: 14.sp,
                                                                              fontWeight: FontWeight.w600,
                                                                              height: 1.4,
                                                                              color: Colors.white),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    SizedBox(height: 4.h),
                                                                    Row(
                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                                      children: [
                                                                        Text(
                                                                          '${_c.transactionData[index].transactionDate}',
                                                                          style: interTextStyle.copyWith(
                                                                              fontSize: 12.sp,
                                                                              fontWeight: FontWeight.w500,
                                                                              height: 1.3,
                                                                              color: Colors.white.withOpacity(0.7)),
                                                                        ),
                                                                        SizedBox(width: 4.h),
                                                                        Row(
                                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                                          crossAxisAlignment: CrossAxisAlignment.center,
                                                                          children: [
                                                                            Center(
                                                                              child: Container(
                                                                                padding: EdgeInsets.fromLTRB(8.w, 2.h, 8.w, 2.h),
                                                                                decoration: BoxDecoration(
                                                                                    borderRadius: BorderRadius.circular(100.w),
                                                                                    color: transStatusColor(
                                                                                        '${_c.transactionData[index].paymentDisplayStatus!.toLowerCase()}')),
                                                                                child: Text(_c.transactionData[index].paymentDisplayStatus ?? '',
                                                                                    style: interTextStyle.copyWith(
                                                                                      fontSize: 12.sp,
                                                                                      color: Colors.black,
                                                                                      height: 1.3,
                                                                                      fontWeight: FontWeight.w500,
                                                                                    )),
                                                                              ),
                                                                            )
                                                                          ],
                                                                        )
                                                                      ],
                                                                    )
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        )),
                                                  );

                                                  // );
                                                },
                                              )),
                                      //Split agreements
                                      SizedBox(height: 12.h),
                                      Container(
                                          margin: EdgeInsets.only(left: 20.w, right: 20.w),
                                          alignment: Alignment.topLeft,
                                          child: Text('splitAgreements'.tr,
                                              style: interTextStyle.copyWith(
                                                  fontSize: 16.sp, height: 1.33, fontWeight: FontWeight.w600, color: Colors.white))),
                                      SizedBox(height: 20.h),
                                      //Pie Chart
                                      Container(
                                        margin: EdgeInsets.symmetric(horizontal: 20.0.w),
                                        decoration: BoxDecoration(
                                          color: Color(0xFF1D2335),
                                          borderRadius: BorderRadius.circular(16.w),
                                          border: Border.all(
                                            width: 1.w,
                                            color: AppColors.dividerColor,
                                          ),
                                        ),
                                        padding: EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'collaborators'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                height: 1.5,
                                              ),
                                            ),
                                            SizedBox(height: 25.h),

                                            _c.contract!.splits!.length <= 0
                                                ? Container(
                                                    // height: 30.h,
                                                    padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 20.h),
                                                    child: Container(
                                                        child: Align(
                                                      alignment: Alignment.center,
                                                      child: Text(
                                                        'noCollaborationData'.tr,
                                                        style: interTextStyle.copyWith(
                                                            color: AppColors.textWhiteColor,
                                                            fontSize: 14.sp,
                                                            fontWeight: FontWeight.w600,
                                                            height: 1.4),
                                                      ),
                                                    )))
                                                : AspectRatio(
                                                    aspectRatio: 2,
                                                    child: PieChart(
                                                      PieChartData(
                                                          centerSpaceRadius: 60, // Donut effect
                                                          sectionsSpace: 0,
                                                          pieTouchData: PieTouchData(
                                                            enabled: true,
                                                            touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                                              setState(() {
                                                                if (!event.isInterestedForInteractions ||
                                                                    pieTouchResponse == null ||
                                                                    pieTouchResponse.touchedSection == null) {
                                                                  tooltipTimer?.cancel();

                                                                  // Start a timer to reset the touchedIndex after 2 seconds
                                                                  tooltipTimer = Timer(const Duration(seconds: 2), () {
                                                                    _c.touchedPieChartIndex = -1;
                                                                    _c.update();
                                                                  });
                                                                  return;
                                                                }

                                                                _c.touchedPieChartIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;

                                                                // Cancel any previous timer before starting a new one
                                                                tooltipTimer?.cancel();

                                                                // Start a timer to reset the _c.touchedPieChartIndex after 2 seconds
                                                                tooltipTimer = Timer(const Duration(seconds: 2), () {
                                                                  _c.touchedPieChartIndex = -1;
                                                                  _c.update();
                                                                });
                                                              });
                                                            },
                                                          ),
                                                          sections: _c.showingSections()),
                                                    ),
                                                  ),
                                            _c.contract!.splits!.length <= 0 ? const SizedBox() : SizedBox(height: 25.h),
                                            SizedBox(height: 5.h),

                                            _c.contract!.splits!.length <= 0
                                                ? const SizedBox()
                                                : Divider(thickness: 1.w, color: Colors.white.withOpacity(0.05)),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child: ListView.separated(
                                                    separatorBuilder: (context, index) {
                                                      return Divider(thickness: 1.w, color: Colors.white.withOpacity(0.05));
                                                    },
                                                    shrinkWrap: true,
                                                    physics: const BouncingScrollPhysics(),
                                                    itemCount: _c.contract!.splits!.length,
                                                    padding: EdgeInsets.zero,
                                                    itemBuilder: (BuildContext context, int index) {
                                                      return Container(
                                                          decoration: BoxDecoration(
                                                            color: Colors.transparent,
                                                            borderRadius: BorderRadius.circular(12.w),
                                                          ),
                                                          height: kIsIPad ? 76.h : 66.h,
                                                          child: Center(
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              crossAxisAlignment: CrossAxisAlignment.center,
                                                              children: [
                                                                Container(
                                                                  clipBehavior: Clip.hardEdge,
                                                                  decoration: BoxDecoration(
                                                                    shape: BoxShape.circle,
                                                                    border: Border.all(
                                                                        color: _c.colorList[index],
                                                                        width: 2,
                                                                        strokeAlign: BorderSide.strokeAlignOutside),
                                                                  ),
                                                                  height: 40.h,
                                                                  width: 40.h,
                                                                  child: networkImage(
                                                                      imageUrl:
                                                                          getCollaboratorsProfile((_c.contract!.splits![index] as FlatRateTerm))),
                                                                ),
                                                                SizedBox(width: 10.0.w),
                                                                Container(
                                                                  color: Colors.transparent,
                                                                  width: kWidth - 130.w,
                                                                  child: Row(
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                      Expanded(
                                                                        child: Column(
                                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                          children: [
                                                                            Text(
                                                                              (_c.contract!.splits![index] as FlatRateTerm).to!.getPersonaName(),
                                                                              style: interTextStyle.copyWith(
                                                                                  fontSize: 14.sp,
                                                                                  fontWeight: FontWeight.w600,
                                                                                  height: 1.4,
                                                                                  color: Colors.white),
                                                                            ),
                                                                            SizedBox(width: 8.h),
                                                                            Text(
                                                                              (_c.contract!.splits![index] as FlatRateTerm).to!.getRole(),
                                                                              style: interTextStyle.copyWith(
                                                                                  fontSize: 12.sp,
                                                                                  fontWeight: FontWeight.w500,
                                                                                  height: 1.3,
                                                                                  color: AppColors.secondaryTextColor),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                      SizedBox(height: 8.h),
                                                                      Row(
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                          Text(
                                                                            '${(_c.contract!.splits![index] as FlatRateTerm).rate!.toStringAsFixed(2)}%',
                                                                            style: interTextStyle.copyWith(
                                                                                fontSize: 14.sp,
                                                                                fontWeight: FontWeight.w600,
                                                                                height: 1.4,
                                                                                color: Colors.white),
                                                                          ),
                                                                        ],
                                                                      )
                                                                    ],
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                          ));
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      SizedBox(height: 25.h),
                                      Container(
                                        alignment: Alignment.center,
                                        color: Colors.transparent,
                                        child: Center(
                                          child: CustomRecoupmentComponent(
                                            recoupables: _c.contract!.recoupables,
                                            sliderValue: _c.isPending.isTrue ? 75.0 : _c.sliderValue,
                                            onChanged: (value) {
                                              _c.sliderValue = value;
                                              _c.update();
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // ),
                                )),
                    ],
                  )
                ],
              ),
      ),
    );
  }

  final int _divider = 25;
  final int _leftLabelsCount = 6;
  double _minX = 0;
  double _maxX = 0;
  double _minY = 0;
  double _maxY = 0;
  double _leftTitlesInterval = 0;
  List<FlSpot> _values = const [];

  Widget mainData(List<ChartData> data) {
    double minY = double.maxFinite;
    double maxY = double.minPositive;

    _values = data.map((datum) {
      double x = datum.date!.millisecondsSinceEpoch.toDouble();
      double y = datum.close;
      if (minY > datum.close) minY = datum.close;
      if (maxY < datum.close) maxY = datum.close;
      return FlSpot(x, y);
    }).toList();

    _minX = _values.first.x;
    _maxX = _values.last.x;
    _minY = (minY / _divider).floorToDouble() * _divider;
    _maxY = (maxY / _divider).ceilToDouble() * _divider;
    _leftTitlesInterval = ((_maxY - _minY) / (_leftLabelsCount - 1)).floorToDouble();

    return LineChart(
      LineChartData(
        gridData: _gridData(),
        titlesData: FlTitlesData(
          show: false,
          bottomTitles: _bottomTitles(),
          leftTitles: _leftTitles(),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: _minX,
        maxX: _maxX,
        minY: _minY,
        maxY: _maxY,
        lineBarsData: [
          LineChartBarData(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF9025FC),
                Color(0xFF42E9FF),
              ],
            ),
            spots: _values,
            isCurved: true,
            barWidth: 2.w,
            isStrokeCapRound: false,
            dotData: const FlDotData(
              show: false,
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2FAAFF).withOpacity(0.32),
                  const Color(0xFF311867).withOpacity(0),
                ],
              ),
            ),
            preventCurveOverShooting: true,
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
              tooltipRoundedRadius: 80.w,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              tooltipBgColor: Colors.white,
              getTooltipItems: (List<LineBarSpot> touchedSpots) {
                return touchedSpots.map((LineBarSpot touchedSpot) {
                  return LineTooltipItem(
                    '+\$${touchedSpot.y.toStringAsFixed(1)}',
                    const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  );
                }).toList();
              }),
          getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
            return spotIndexes.map((spotIndex) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: const Color(0xFF95D4FF),
                  strokeWidth: 1.w,
                  dashArray: [10, 10],
                ),
                FlDotData(
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 5.5.w,
                      color: const Color(0xFF2FAAFF),
                      strokeWidth: 3.w,
                      strokeColor: Colors.white,
                    );
                  },
                ),
              );
            }).toList();
          },
          handleBuiltInTouches: true,
        ),
      ),
    );
  }

  AxisTitles _leftTitles() {
    return AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        getTitlesWidget: (value, meta) {
          Widget text;
          String data = value.toStringAsFixed(0).toString();
          text = Text(
            data,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          );
          return text;
        },
        reservedSize: 30.0,
        interval: (_maxY - _minY) / 5,
      ),
    );
  }

  AxisTitles _bottomTitles() {
    return AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        getTitlesWidget: (value, meta) {
          Widget text;
          if (_c.tabBarIndex.value == 0) {
            final DateTime date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
            text = Text(
              DateFormat.Hm().format(date),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            );
          } else if (_c.tabBarIndex.value == 1) {
            final DateTime date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
            text = Text(
              DateFormat('E').format(date),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            );
          } else {
            final DateTime date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
            text = Text(
              DateFormat('d').format(date),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            );
          }
          return SideTitleWidget(
            axisSide: meta.axisSide,
            fitInside: const SideTitleFitInsideData(
              enabled: true,
              axisPosition: 0,
              parentAxisSize: 10.0,
              distanceFromEdge: 0,
            ),
            child: text,
          );
        },
        reservedSize: 30.0,
        interval: _c.tabBarIndex.value == 0
            ? (_maxX - _minX) / 5
            : _c.tabBarIndex.value == 1
                ? (_maxX - _minX) / 3
                : (_maxX - _minX) / 10,
      ),
    );
  }

  FlGridData _gridData() {
    return FlGridData(
      show: false,
      drawVerticalLine: false,
      horizontalInterval: (_maxY - _minY) / 5,
      checkToShowHorizontalLine: (value) {
        return (value - _minY) % _leftTitlesInterval == 0;
      },
    );
  }
}
