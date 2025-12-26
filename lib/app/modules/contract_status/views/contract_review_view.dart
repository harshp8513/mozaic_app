import 'dart:io';
import 'dart:ui';

import 'package:cr_calendar/cr_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/modules/contract_status/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/home/widget/day_item_widget.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/modules/home/widget/week_day_widget.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/shimmer/contract_review_view_shimmer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_data.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_recoupment_slider.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/contract_review_controller.dart';

class ContractReviewView extends StatefulWidget {
  const ContractReviewView({Key? key}) : super(key: key);

  @override
  State<ContractReviewView> createState() => _ContractReviewViewState();
}

class _ContractReviewViewState extends State<ContractReviewView> with TickerProviderStateMixin {
  final _c = Get.put(ContractReviewController());
  final _homeController = Get.find<HomeController>();
  late TabController _tabController;
  late CrCalendarController _calendarController;
  final _monthNameNotifier = ValueNotifier<String>('');
  final _currentDate = DateTime.now();
  Rx<TextEditingController> qrCodeURL = TextEditingController().obs;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ContractReviewView');
    _setTexts(_currentDate.year, _currentDate.month);
    _createExampleEvents();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _monthNameNotifier.dispose();
    _calendarController.dispose();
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

  void _changeCalendarPage({required bool showNext}) {
    showNext ? _calendarController.swipeToNextMonth() : _calendarController.swipeToPreviousPage();
  }

  void _setTexts(int year, int month) {
    final date = DateTime(year, month);
    _monthNameNotifier.value = date.format('MMMM yyyy');
  }

  Color getColorFromStatus(String status) {
    Color clr = const Color(0xFFFBBC05);
    if (status == 'On Hold') {
      clr = const Color(0xFFFBBC05);
    } else if (status == 'Pending') {
      clr = const Color(0xFF31EEF9);
    } else if (status == 'Received') {
      clr = const Color(0xFF22C55E);
    }
    return clr;
  }

  Widget displayContractDetail() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF000000).withOpacity(0.0),
            const Color(0xFF11111C).withOpacity(0.74),
            const Color(0xFF11111C),
          ],
          stops: const [0, 0.51, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.only(top: 50.h, left: 20.h, right: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: Image.asset(
                  AppImages.back,
                  fit: BoxFit.fill,
                  height: 30.h,
                  width: 30.w,
                ),
              ),
              GestureDetector(
                onTap: () => Get.back(),
                child: SizedBox(
                  height: 30.w,
                  width: 30.w,
                  child: Image.asset(
                    AppImages.menu_icon,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 40.h),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _c.contract.isActive.isFalse ? 'newSplitInvite'.tr : 'split'.tr,
                style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600, color: AppColors.secondaryTextColor, height: 1.4),
              ),
              Text(
                _c.contract.title!,
                style: interTextStyle.copyWith(fontSize: 28.sp, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4),
              ),
              SizedBox(height: 20.h),
              listTile(
                leading: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  height: 40.h,
                  width: 40.h,
                  child: networkImage(imageUrl: _c.contract.invitee['avatar']!),
                ),
                title: Text(
                  _c.contract.invitee['name']!,
                  style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600, height: 1.4, color: Colors.white),
                ),
                subTitle: Text(
                  _c.contract.invitee['email']!,
                  style: interTextStyle.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w500, height: 1.4, color: AppColors.secondaryTextColor),
                ),
                trailing: Container(
                  padding: EdgeInsets.fromLTRB(10.w, 3.h, 10.w, 3.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.w)),
                    color: _c.isPending.isTrue ? const Color(0xFFFFCA63) : const Color(0xFF5DFE98),
                    border: Border.all(
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _c.isPending.isTrue ? 'pending'.tr : 'active'.tr,
                      style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, color: Colors.black, height: 1.45),
                    ),
                  ),
                ),
                spaceLeadingTitle: 8.0.w,
                spaceTitleSubTitle: 0,
              ),
            ],
          )
        ],
      ),
    );
  }

  bool isCollaboratorsAvailable() {
    return (_c.contract.collaborators != null && _c.contract.collaborators!.isNotEmpty);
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
      _c.contract = _homeController.contractListHelper[_c.selectedContractIndex.value];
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
                      Expanded(
                          child: _c.isContractLoading.isTrue
                              ? SizedBox(
                                  height: kHeight,
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 250.0.h,
                                        width: kWidth,
                                        child: Stack(
                                          children: [
                                            Image.network(
                                              _c.contract.imageUrl,
                                              fit: BoxFit.cover,
                                              width: kWidth,
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                width: kWidth,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8.0),
                                                  image: const DecorationImage(
                                                    image: AssetImage(AppImages.defaultImage),
                                                    fit: BoxFit.fill,
                                                  ),
                                                ),
                                                child: displayContractDetail(),
                                              ),
                                              loadingBuilder: (context, child, loadingProgress) {
                                                if (loadingProgress == null) return child;
                                                return Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    displayContractDetail(),
                                                    Positioned(
                                                      child: SizedBox(
                                                        height: 50.w,
                                                        width: 50.w,
                                                        child: const CircularProgressIndicator(color: Colors.white),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                            displayContractDetail(),
                                          ],
                                        ),
                                      ),

                                      SizedBox(height: 40.h),
                                      //Contract Earnings
                                      Container(
                                        width: kWidth - 30.w,
                                        padding: EdgeInsets.fromLTRB(5.w, 5.h, 5.w, 5.h),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16.w),
                                          border: Border.all(
                                            color: const Color(0xFF364670),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Container(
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
                                                amount: _c.isPending.isTrue ? '\$0' : '\$28,073.05',
                                              ),
                                              SizedBox(width: 50.w),
                                              earnings(
                                                earningsType: 'yourEarnings',
                                                amount: _c.isPending.isTrue ? '\$0' : '\$2,011.09',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 30.h),
                                      //Pie Chart
                                      Container(
                                        margin: EdgeInsets.symmetric(horizontal: 15.0),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1D2335),
                                          borderRadius: BorderRadius.circular(16.w),
                                          border: Border.all(
                                            color: const Color(0xFF364670),
                                            width: 1,
                                          ),
                                        ),
                                        padding: EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(height: 40.h),
                                            Text(
                                              'splits'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                height: 1.2,
                                              ),
                                            ),
                                            SizedBox(height: 12.h),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: ListView.builder(
                                                    shrinkWrap: true,
                                                    physics: const BouncingScrollPhysics(),
                                                    itemCount: _c.contract.splits!.length,
                                                    padding: EdgeInsets.zero,
                                                    itemBuilder: (BuildContext context, int index) {
                                                      return splitsWidget(
                                                        badgeColor: index < _c.colorList.length ? _c.colorList[index] : _c.colorList[0],
                                                        splits: (_c.contract.splits![index] as FlatRateTerm).to!.getPersonaName(),
                                                        value: '${(_c.contract.splits![index] as FlatRateTerm).rate!.toStringAsFixed(2)}%',
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      //Chart Section
                                      SizedBox(height: 16.h),
                                      Container(
                                        margin: EdgeInsets.only(left: 20.w, right: 20.w),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16.w),
                                          border: Border.all(
                                            color: const Color(0xFF364670),
                                            width: 1.0,
                                          ),
                                          color: const Color(0xFF1D2335),
                                        ),
                                        child: Obx(
                                          () => Column(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 15.0,
                                                  vertical: 20.0,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    _moneyInOutBox(
                                                      statusIcon: Icons.trending_up,
                                                      status: 'moneyIn'.tr,
                                                      amount: '\$1,923.00',
                                                      percentage: '42.9%',
                                                      statusColor: const Color(0xFF22C55E),
                                                    ),
                                                    _moneyInOutBox(
                                                      statusIcon: Icons.trending_down,
                                                      status: 'moneyOut'.tr,
                                                      amount: '\$1,923.00',
                                                      percentage: '42.9%',
                                                      statusColor: const Color(0xFFFE768E),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                height: 32.h,
                                                margin: const EdgeInsets.symmetric(horizontal: 12.0),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF1D2335),
                                                  borderRadius: BorderRadius.circular(30.w),
                                                ),
                                                child: TabBar(
                                                  controller: _tabController,
                                                  padding: EdgeInsets.zero,
                                                  tabAlignment: TabAlignment.fill,
                                                  labelPadding: const EdgeInsets.all(0),
                                                  indicatorColor: Colors.transparent,
                                                  dividerColor: Colors.transparent,
                                                  indicator: BoxDecoration(
                                                    color: Colors.white10,
                                                    borderRadius: BorderRadius.circular(50),
                                                  ),
                                                  labelColor: Colors.white,
                                                  unselectedLabelColor: AppColors.secondaryTextColor,
                                                  indicatorSize: TabBarIndicatorSize.tab,
                                                  onTap: (val) async {
                                                    _c.onTabBarChanged(val).then((value) {
                                                      if (_c.tabBarIndex.value == 3) {
                                                        datePickerWidget();
                                                      }
                                                    });
                                                  },
                                                  labelStyle: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600, height: 1.4),
                                                  tabs: [
                                                    Tab(text: 'today'.tr),
                                                    Tab(text: 'week'.tr),
                                                    Tab(text: 'month'.tr),
                                                    Tab(child: Image.asset(AppImages.calendar, height: 22.w, width: 22.w)),
                                                  ],
                                                ),
                                              ),
                                              _c.tabBarIndex.value == 3 &&
                                                      _c.selectedStartDate.value.isNotEmpty &&
                                                      _c.selectedEndDate.value.isNotEmpty
                                                  ? Padding(
                                                      padding: const EdgeInsets.only(
                                                        top: 5.0,
                                                        left: 12.0,
                                                        right: 12.0,
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Image.asset(
                                                            AppImages.calendar,
                                                            color: Colors.white,
                                                            height: 24.0.h,
                                                          ),
                                                          SizedBox(width: 8.w),
                                                          Text(
                                                            '${_c.selectedStartDate.value} - ${_c.selectedEndDate.value}',
                                                            style: interTextStyle.copyWith(
                                                              color: Colors.white,
                                                              fontWeight: FontWeight.w500,
                                                              fontSize: 16.0.sp,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : const SizedBox(),
                                              Container(
                                                height: 250.h,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(12.w),
                                                  color: AppColors.disableButtonColor,
                                                ),
                                                width: kWidth,
                                                margin: EdgeInsets.only(top: 12.h, left: 4.w, right: 4.w, bottom: 4.w),
                                                padding: const EdgeInsets.all(2.0),
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(12.w),
                                                  child: _c.tabBarIndex.value == 0
                                                      ? mainData(dayGraphData)
                                                      : _c.tabBarIndex.value == 1
                                                          ? mainData(weekGraphData)
                                                          : _c.tabBarIndex.value == 2
                                                              ? mainData(monthGraphData)
                                                              : mainData(dayGraphData),
                                                ),
                                              ),
                                              _c.contract.isYoutubeConnector == false
                                                  ? const SizedBox()
                                                  : Container(
                                                      padding: EdgeInsets.only(
                                                        left: 16.w,
                                                        right: 16.w,
                                                        top: 22.h,
                                                        bottom: 16.h,
                                                      ),
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            'projects'.tr,
                                                            style: interTextStyle.copyWith(
                                                              fontSize: 16.sp,
                                                              fontWeight: FontWeight.w600,
                                                              color: Colors.white,
                                                              height: 1.5,
                                                            ),
                                                          ),
                                                          SizedBox(height: 6.h),
                                                          ListView.builder(
                                                            shrinkWrap: true,
                                                            physics: const BouncingScrollPhysics(),
                                                            padding: EdgeInsets.only(top: 8.h, bottom: 8.h),
                                                            itemCount: _c.contract.projects!.length,
                                                            itemBuilder: (BuildContext context, int index) {
                                                              return projectsWidget(
                                                                badgeColor: index < _c.colorList.length ? _c.colorList[index] : _c.colorList[0],
                                                                projects: '${_c.contract.projects![index]['title']}',
                                                                value: _c.isPending.isTrue ? '\$0' : '${_c.contract.projects![index]['amount']}',
                                                              );
                                                            },
                                                          ),
                                                          SizedBox(height: 5.h),
                                                          Align(
                                                            alignment: Alignment.centerRight,
                                                            child: Text(
                                                              'viewAllProjects'.tr,
                                                              style: interTextStyle.copyWith(
                                                                fontSize: 14.sp,
                                                                fontWeight: FontWeight.w600,
                                                                color: Colors.white,
                                                                decoration: TextDecoration.underline,
                                                                height: 1.5,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      _c.contract.isYoutubeConnector == false
                                          ? Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 20),
                                              padding: const EdgeInsets.only(
                                                left: 16.0,
                                                right: 16.0,
                                                top: 41.0,
                                                bottom: 16.0,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF1D2335),
                                                borderRadius: BorderRadius.circular(16.w),
                                                border: Border.all(
                                                  width: 1.w,
                                                  color: const Color(0xFF364670),
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'qrCode'.tr,
                                                    style: interTextStyle.copyWith(
                                                      fontSize: 16.sp,
                                                      height: 1.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(height: 16.h),
                                                  Center(
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(16.0),
                                                        gradient: const LinearGradient(
                                                          colors: [
                                                            Color(0xFF42E9FF),
                                                            Color(0xFF991EFF),
                                                          ],
                                                          begin: Alignment.topRight,
                                                          end: Alignment.bottomLeft,
                                                        ),
                                                      ),
                                                      child: Container(
                                                        margin: const EdgeInsets.all(10),
                                                        decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius: BorderRadius.circular(12.0),
                                                        ),
                                                        child: QrImageView(
                                                          data: 'https://buy.stripe.com/test_bIYdRz2v76Wybdu8xY',
                                                          size: 140,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'linkUrl'.tr,
                                                    style: interTextStyle.copyWith(
                                                      color: AppColors.secondaryTextColor,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  TextFormField(
                                                    controller: qrCodeURL.value,
                                                    cursorColor: Colors.white,
                                                    keyboardType: TextInputType.text,
                                                    readOnly: true,
                                                    decoration: InputDecoration(
                                                      focusedBorder: OutlineInputBorder(
                                                        borderSide: const BorderSide(
                                                          width: 3,
                                                          color: Color(0xFF364670),
                                                        ),
                                                        borderRadius: BorderRadius.circular(12.0),
                                                      ),
                                                      contentPadding: EdgeInsets.fromLTRB(10.0.w, 0.0.h, 10.0.w, 12.0.h),
                                                      hintText: 'https://buy.stripe.com/test_bIYdRz2v76Wybdu8xY',
                                                      hintStyle: interTextStyle.copyWith(color: Colors.white.withOpacity(.5), fontSize: 16.sp),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderSide: const BorderSide(
                                                          width: 2,
                                                          color: Color(0xFF364670),
                                                        ),
                                                        borderRadius: BorderRadius.circular(12.0),
                                                      ),
                                                      focusedErrorBorder: focusedErrorBorder,
                                                    ),
                                                  ),
                                                  SizedBox(height: 12.h),
                                                  Row(
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () {
                                                          Clipboard.setData(
                                                            const ClipboardData(
                                                              text: 'https://buy.stripe.com/test_bIYdRz2v76Wybdu8xY',
                                                            ),
                                                          ).then((value) => {
                                                                Toast.successToast(message: 'Link copied to clipboard'),
                                                              });
                                                        },
                                                        child: Container(
                                                          padding: const EdgeInsets.all(6),
                                                          decoration: const BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            border: GradientBoxBorder(
                                                              gradient: LinearGradient(
                                                                colors: [
                                                                  Color(0xFF991EFF),
                                                                  Color(0xFF42E9FF),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          child: Center(
                                                            child: Icon(
                                                              CupertinoIcons.link,
                                                              color: Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 12.w),
                                                      GestureDetector(
                                                        onTap: () async {
                                                          shareQRCode();
                                                        },
                                                        child: Container(
                                                          padding: const EdgeInsets.all(6.0),
                                                          decoration: const BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            border: GradientBoxBorder(
                                                              gradient: LinearGradient(
                                                                colors: [
                                                                  Color(0xFF991EFF),
                                                                  Color(0xFF42E9FF),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          child: Center(
                                                            child: const Icon(Icons.share_outlined),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 12.w),
                                                      Expanded(
                                                        child: CustomButton(
                                                          gradientDecoration: true,
                                                          borderSide: BorderSide.none,
                                                          buttonLabel: '',
                                                          onPressed: () {
                                                          },
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              const Icon(
                                                                Icons.file_download_outlined,
                                                                size: 24,
                                                                color: Colors.white,
                                                              ),
                                                              const SizedBox(width: 8),
                                                              Text(
                                                                'download'.tr,
                                                                style: interTextStyle.copyWith(
                                                                  fontSize: 14,
                                                                  fontWeight: FontWeight.w700,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const SizedBox(),
                                      // Recoupment
                                      SizedBox(height: 25.h),
                                      Container(
                                        alignment: Alignment.center,
                                        color: AppColors.backgroundColor,
                                        child: Center(
                                          child: CustomRecoupmentComponent(
                                            sliderValue: _c.isPending.isTrue ? 75.0 : _c.sliderValue,
                                            onChanged: (value) {
                                              _c.sliderValue = value;
                                              _c.update();
                                            },
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 20.h),
                                      //Collaborators
                                      Container(
                                          width: kWidth,
                                          padding: EdgeInsets.only(left: 20.w, right: 20.w),
                                          color: Colors.transparent,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1D2335),
                                              borderRadius: BorderRadius.circular(16.w),
                                              border: Border.all(
                                                width: 1.w,
                                                color: const Color(0xFF364670),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'collaborators'.tr,
                                                          style: interTextStyle.copyWith(
                                                            fontSize: 16.sp,
                                                            height: 1.5,
                                                            fontWeight: FontWeight.w600,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                        isCollaboratorsAvailable()
                                                            ? ListView.separated(
                                                                padding: EdgeInsets.only(top: 12.h),
                                                                shrinkWrap: true,
                                                                physics: const NeverScrollableScrollPhysics(),
                                                                itemCount: _c.contract.collaborators!.length,
                                                                separatorBuilder: (BuildContext context, int index) => const Divider(),
                                                                itemBuilder: (BuildContext context, int index) {
                                                                  return Padding(
                                                                    padding: EdgeInsets.only(top: 10.h, bottom: 10.h),
                                                                    child: Row(
                                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        Container(
                                                                          clipBehavior: Clip.antiAlias,
                                                                          decoration: BoxDecoration(
                                                                            borderRadius: BorderRadius.circular(100.0.w),
                                                                          ),
                                                                          height: 40.h,
                                                                          width: 40.h,
                                                                          child: networkImage(
                                                                            imageUrl: _c.contract.collaborators![index].avatarUrl ?? '',
                                                                          ),
                                                                        ),
                                                                        SizedBox(width: 8.0.w),
                                                                        Container(
                                                                          color: Colors.transparent,
                                                                          width: kWidth - 125.w,
                                                                          child: Row(
                                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: [
                                                                              Column(
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                                  children: [
                                                                                    Text(
                                                                                      _c.contract.collaborators![index].getPersonaName(),
                                                                                      style: interTextStyle.copyWith(
                                                                                        fontSize: 14.sp,
                                                                                        fontWeight: FontWeight.w600,
                                                                                        height: 1.5,
                                                                                        color: Colors.white,
                                                                                      ),
                                                                                    ),
                                                                                    SizedBox(height: 4.h),
                                                                                    Text(
                                                                                      _c.contract.collaborators![index].role! == ''
                                                                                          ? '--'
                                                                                          : _c.contract.collaborators![index].role!,
                                                                                      style: interTextStyle.copyWith(
                                                                                          fontSize: 12.sp,
                                                                                          fontWeight: FontWeight.w500,
                                                                                          height: 1.3,
                                                                                          color: Colors.white.withOpacity(0.5)),
                                                                                    ),
                                                                                  ]),
                                                                              Padding(
                                                                                padding: EdgeInsets.only(top: 12.h),
                                                                                child: Text(
                                                                                  _c.contract.collaborators![index].stake == ''
                                                                                      ? '--'
                                                                                      : '${_c.contract.collaborators![index].stake}%',
                                                                                  style: interTextStyle.copyWith(
                                                                                      fontSize: 14.sp,
                                                                                      fontWeight: FontWeight.w600,
                                                                                      height: 1.4,
                                                                                      color: Colors.white),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        // SizedBox(height: 12.h)
                                                                      ],
                                                                    ),
                                                                  );
                                                                },
                                                              )
                                                            : Container(
                                                                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                                                                child: Align(
                                                                  alignment: Alignment.center,
                                                                  child: Text(
                                                                    'noCollaboratorsFound'.tr,
                                                                    style: interTextStyle.copyWith(
                                                                        color: AppColors.textWhiteColor,
                                                                        fontSize: 14.sp,
                                                                        fontWeight: FontWeight.w600,
                                                                        height: 1.4),
                                                                  ),
                                                                )),
                                                      ],
                                                    )),
                                              ],
                                            ),
                                          )),
                                      //Recent Payments
                                      SizedBox(height: 16.h),
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                                        child: Container(
                                          alignment: Alignment.topLeft,
                                          child: Text('recentPayments'.tr,
                                              style: interTextStyle.copyWith(
                                                  fontSize: 16.sp, height: 1.33, fontWeight: FontWeight.w600, color: Colors.white)),
                                        ),
                                      ),
                                      SizedBox(height: 10.h),
                                      _c.isPending.isTrue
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
                                                itemCount: _c.contract.recentTransactions!.length,
                                                shrinkWrap: true,
                                                physics: const NeverScrollableScrollPhysics(),
                                                itemBuilder: (context, index) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      if (_homeController.tansactionsList.value.transactions != null &&
                                                          _homeController.tansactionsList.value.transactions!.isNotEmpty) {
                                                        _homeController.setSelectedTransactionIndex(-1000);
                                                        Get.toNamed('/transaction-detail-view');
                                                      } else {}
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
                                                                child: networkImage(imageUrl: _c.contract.recentTransactions![index]['avatar']),
                                                              ),
                                                              SizedBox(width: 8.0.w),
                                                              Container(
                                                                color: Colors.transparent,
                                                                width: kWidth - 115.w,
                                                                // padding: EdgeInsets.only(top: 10.h),
                                                                // height: 42.h,
                                                                child: Column(
                                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                                  children: [
                                                                    Row(
                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                                      children: [
                                                                        Text(
                                                                          "${_c.contract.recentTransactions![index]['name']}",
                                                                          style: interTextStyle.copyWith(
                                                                              fontSize: 14.sp,
                                                                              fontWeight: FontWeight.w600,
                                                                              height: 1.4,
                                                                              color: Colors.white),
                                                                        ),
                                                                        SizedBox(width: 4.h),
                                                                        Text(
                                                                          "${_c.contract.recentTransactions![index]['amount']}",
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
                                                                          "${_c.contract.recentTransactions![index]['pay_date']}",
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
                                                                                    color: getColorFromStatus(
                                                                                        _c.contract.recentTransactions![index]['status']!)),
                                                                                child: Text("${_c.contract.recentTransactions![index]['status']}",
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
                                              ))
                                    ],
                                  ),
                                  // ),
                                )),
                      _c.isPending.isTrue
                          ? Container(
                              padding: EdgeInsets.only(bottom: 20.h, top: 8.h, left: 20.w, right: 20.w),
                              child: Align(
                                alignment: FractionalOffset.bottomCenter,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    LayoutBuilder(
                                      builder: (context, constraints) => GestureDetector(
                                        onTap: () {
                                          _c.contract.setIsActive(true);
                                          _c.setIsPending(false);
                                          _homeController.setContractActive(_c.selectedContractIndex.value);
                                        },
                                        child: Container(
                                          height: 48.h,
                                          width: constraints.maxWidth < 920 ? 400.0 : kWidth * 0.95,
                                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: AppColors.buttonColor),
                                          child: Center(
                                            child: Text('acceptContract'.tr,
                                                style: interTextStyle.copyWith(
                                                    fontSize: 16.sp, color: AppColors.appWhiteColor, fontWeight: FontWeight.w600)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    LayoutBuilder(
                                      builder: (context, constraints) => GestureDetector(
                                        onTap: () {
                                          Get.back();
                                        },
                                        child: Container(
                                          height: 48.h,
                                          width: constraints.maxWidth < 920 ? 400.0 : kWidth * 0.95,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(50),
                                            border: const GradientBoxBorder(
                                              width: 1.0,
                                              gradient: LinearGradient(
                                                  stops: [0, 1],
                                                  begin: Alignment(0.26, -1.4),
                                                  end: Alignment(0.29, 1.4),
                                                  colors: [
                                                    Color(0xFF991EFF),
                                                    Color(0xFF42E9FF),
                                                  ]),
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              'decline'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 16.sp,
                                                color: AppColors.appWhiteColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : SizedBox(height: 30.h)
                    ],
                  )
                ],
              ),
      ),
    );
  }

  _moneyInOutBox({
    required String status,
    required IconData statusIcon,
    required String percentage,
    required String amount,
    required Color statusColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              status,
              style: interTextStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryTextColor,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(statusIcon, color: statusColor, size: 18.w), //trending_down
            SizedBox(width: 4.w),
            Text(
              percentage,
              style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, color: statusColor, height: 1.33),
            ),
          ],
        ),
        Text(
          amount,
          style: interTextStyle.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  datePickerWidget() {
    return Get.bottomSheet(
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      barrierColor: Colors.white.withOpacity(0.04),
      backgroundColor: Colors.transparent,
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: kHeight * 0.75,
          decoration: const BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 5,
                width: 50.0,
                margin: const EdgeInsets.only(
                  top: 16.0,
                  bottom: 22.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(50.0),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      height: 24.0,
                      width: 24.0,
                    ),
                    Text(
                      'selectDate'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.back();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 24.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    ///start date field
                    Expanded(
                      child: TextField(
                        controller: _c.startDateController.value,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'startDate'.tr,
                          labelText: 'startDate'.tr,
                          labelStyle: interTextStyle.copyWith(fontSize: 16.0),
                          hintStyle: interTextStyle,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12.0,
                            horizontal: 16.0,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                              width: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    ///center dash
                    Container(
                      height: 1.5,
                      width: 10.0,
                      margin: const EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),

                    ///end date field
                    Expanded(
                      child: TextField(
                        controller: _c.endDateController.value,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'endDate'.tr,
                          labelText: 'endDate'.tr,
                          labelStyle: interTextStyle.copyWith(fontSize: 16.0),
                          hintStyle: interTextStyle,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12.0,
                            horizontal: 16.0,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: const BorderSide(
                              color: Color(0xFF364670),
                              width: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        size: 20.0,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      onPressed: () {
                        _changeCalendarPage(showNext: false);
                      },
                    ),
                    ValueListenableBuilder(
                      valueListenable: _monthNameNotifier,
                      builder: (ctx, value, child) => Text(
                        value,
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 20.0,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      onPressed: () {
                        _changeCalendarPage(showNext: true);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: CrCalendar(
                    firstDayOfWeek: WeekDay.monday,
                    initialDate: DateTime.now(),
                    controller: _calendarController,
                    dayItemBuilder: (builderArgument) {
                      return DayItemWidget(properties: builderArgument);
                    },
                    weekDaysBuilder: (day) => WeekDaysWidget(day: day),
                    onRangeSelected: (events, begin, end) {
                      if (begin != null) {
                        _c.startDateController.value.text = DateFormat('d/M/y').format(begin);
                      }
                      if (end != null) {
                        _c.endDateController.value.text = DateFormat('d/M/y').format(end);
                      }
                    },
                    touchMode: TouchMode.rangeSelection,
                    minDate: DateTime.now().subtract(const Duration(days: 1000)),
                    maxDate: DateTime.now(),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(20.0),
                decoration: getGradientButton(),
                child: CustomButton(
                  onPressed: () {
                    Get.back();
                    _c.selectedStartDate.value = _c.startDateController.value.text;
                    _c.selectedEndDate.value = _c.endDateController.value.text;
                    _c.startDateController.value.clear();
                    _c.endDateController.value.clear();
                    _calendarController.clearSelected();
                  },
                  buttonLabel: '',
                  //backgroundColor: Colors.transparent,
                  borderSide: const BorderSide(width: 0),
                  elevation: 0,
                  child: Text('save'.tr, style: interTextStyle.copyWith(fontSize: 16, color: AppColors.appWhiteColor, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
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

  shareQRCode() async {
    final image = await QrPainter(
      data: 'https://buy.stripe.com/test_bIYdRz2v76Wybdu8xY',
      version: QrVersions.auto,
      dataModuleStyle: const QrDataModuleStyle(
        color: Colors.white,
        dataModuleShape: QrDataModuleShape.square,
      ),
      eyeStyle: const QrEyeStyle(
        color: Colors.white,
        eyeShape: QrEyeShape.square,
      ),
      gapless: false,
    ).toImage(200);
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();
    Directory tempDir = await getTemporaryDirectory();
    String tempFilePath = '${tempDir.path}/temp_image.png';
    await File(tempFilePath).writeAsBytes(pngBytes);
    final result = await Share.shareXFiles([XFile(tempFilePath)]);
    if (result.status == ShareResultStatus.success) {
      Log.d('SuccessFully Shared');
    }
  }
}
