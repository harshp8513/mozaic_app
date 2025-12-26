import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:cr_calendar/cr_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:mozaic/app/modules/home/widget/common_widgets.dart';
import 'package:mozaic/app/modules/home/widget/day_item_widget.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/modules/home/widget/week_day_widget.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:mozaic/app/widgets/shimmer/custom_status_badge.dart';
import 'package:mozaic/app/widgets/shimmer/home_view_shimmer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_data.dart';
import '../../../data/global_constant.dart';
import '../../../widgets/custom_bottom_sheet.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  final _c = Get.put(HomeController());
  final bottomNavController = Get.put(BottomNavBarController());
  late TabController _tabController;
  late TabController _typeController;

  final authService = Get.find<AuthenticationService>();
  late CrCalendarController _calendarController;
  final _monthNameNotifier = ValueNotifier<String>('');
  final _currentDate = DateTime.now();
  final storage = Get.find<StorageService>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'HomeView');
    if (Platform.isAndroid) {
      Timer(Duration(seconds: 3), () async {
        final isPermanentlyDenied = await Permission.notification.isPermanentlyDenied;
        authService.notificationService.isNotificationGranted = await Permission.notification.isGranted;

        if (isPermanentlyDenied) {
          authService.notificationService.openPermissionAlert(false);
        } else if (authService.notificationService.isNotificationGranted == false) {
          authService.notificationService.requestNotificationPermission((isGranted) {});
        }
      });
      authService.notificationService.forGroundMessage();
      authService.notificationService.firebaseInit(context);
      authService.notificationService.setupInteractMessage(context);
      authService.notificationService.isTokenRefresh();
      authService.notificationService.getDeviceToken().then((value) async {
        Log.d('device token: $value');
        var isDeviceTokenRegistered = await storage.readBool(StorageKey.isDeviceTokenRegistered);
        if (isDeviceTokenRegistered == null) {
          storage.writeBool(key: StorageKey.isDeviceTokenRegistered, value: false);
          await _c.registerDeviceToken(token: value);
        } else if (!isDeviceTokenRegistered) {
          await _c.registerDeviceToken(token: value);
        } else {
          Log.d('${StorageKey.isDeviceTokenRegistered} ---- $isDeviceTokenRegistered');
        }
      });
    } else {
      _c.nativeChannel.invokeMethod('CheckPermission').then((value) async {
        Log.d('Permission status === $value');
        if (value == 'not granted') {
          authService.notificationService.openPermissionAlert(false);
        } else if (value == 'not asked') {
          GlobalConstant.nativeChannel.invokeMethod('AskPermission');
        }
      });
      _c.nativeChannel.invokeMethod('GetApnsToken').then((value) async {
        Log.d('Got device token from native channel: $value');

        if (value != '') {
          var isDeviceTokenRegistered = await storage.readBool(StorageKey.isDeviceTokenRegistered);

          Log.d('isDeviceTokenRegistered: $isDeviceTokenRegistered');

          if (isDeviceTokenRegistered == null) {
            storage.writeBool(key: StorageKey.isDeviceTokenRegistered, value: false);
            await _c.registerDeviceToken(token: value);
          } else if (!isDeviceTokenRegistered) {
            await _c.registerDeviceToken(token: value);
          } else {
            Log.d('${StorageKey.isDeviceTokenRegistered} ---- $isDeviceTokenRegistered');
          }
        }
      }).catchError((err) {
        Log.e('Error while getting token from native channel: $err');
      });
    }
    _setTexts(_currentDate.year, _currentDate.month);
    _createExampleEvents();
    _tabController = TabController(length: 4, vsync: this);
    _typeController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _monthNameNotifier.dispose();
    _calendarController.dispose();
    super.dispose();
  }

  String checkTransactionType(TransactionDetail transactionDetail) {
    return transactionDetail.to!.userId == null
        ? '-'
        : transactionDetail.to!.userId == authService.user.value.tenantId!
            ? '+'
            : '-';
  }

  String getUserNameForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    if (transactionDetail.to!.userId == authService.user.value.tenantId!) {
      userName = transactionDetail.from!.name!;
    } else {
      userName = transactionDetail.to!.name!;
    }
    return userName;
  }

  Widget getTransactionTypeImage(TransactionDetail transactionDetail) {
    if (transactionDetail.to!.userId == null) {
      return redRoundBadge();
    } else {
      if (transactionDetail.to!.userId == authService.user.value.tenantId!) {
        return greenRoundBadge();
      } else {
        return redRoundBadge();
      }
    }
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

  double getHeight() {
    if (_c.typeTabBarIndex.value == 0) {
      if (_c.isContractLoading.isTrue || _c.contractListHelper.isEmpty) {
        return kIsIPad ? 390.h : 290.h;
      } else {
        return (_c.contractListHelper.length * (kIsIPad ? 118.h : 108.h));
      }
    } else {
      if (_c.tansactionsList.value.transactions != null) {
        if (_c.isTransactionLoading.isTrue || _c.tansactionsList.value.transactions!.isEmpty) {
          return kIsIPad ? 390.h : 290.h;
        } else {
          return (_c.tansactionsList.value.transactions!.length * (kIsIPad ? 88.h : 78.h));
        }
      } else {
        return 290.h;
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: Obx(() => RefreshIndicator(
                  onRefresh: () async {
                    if (authService.isFromSignup == false) {
                      await _c.authService.getBalance();
                      await _c.getTransaction();
                      // await _c.getContracts();
                    }
                  },
                  child: Column(
                    children: [
                      CustomAppBar(
                        isLeadingWidget: true,
                        isMiddleWidget: false,
                        isTrailingWidget: true,
                        needCenteredLogo: true,
                        leadingWidget: Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: GestureDetector(
                            onTap: () {
                              bottomNavController.onTabChanged(3);
                              bottomNavController.navBarController.jumpToTab(3);
                            },
                            child: SizedBox(
                              height: 40.w,
                              width: 40.w,
                              child: Image.asset(
                                AppImages.settings,
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        ),
                        trailingWidget: Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: GestureDetector(
                            onTap: () {
                              Get.toNamed('/notification-view')!.then((value) {
                                _c.getUnReadCount();
                              });
                            },
                            child: SizedBox(
                              height: 40.w,
                              width: 40.w,
                              child: Badge(
                                isLabelVisible: _c.unRead.value.unreadCount != null && _c.unRead.value.unreadCount != 0 ? true : false,
                                backgroundColor: AppColors.fontGradientStart,
                                alignment: Alignment.topRight,
                                label: _c.unRead.value.unreadCount != null
                                    ? Text(
                                        _c.unRead.value.unreadCount.toString(),
                                        style: interTextStyle.copyWith(
                                          color: Colors.black,
                                        ),
                                      )
                                    : const Text(''),
                                child: Image.asset(
                                  AppImages.notificationBell,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _c.isLoading.value
                          ? const HomeViewShimmer()
                          : Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 20.w,
                                        right: 20.w,
                                        bottom: 12.0.h,
                                      ),
                                      child: currentBalanceBox(
                                        onPressed: () {
                                          if (authService.isFromSignup) {
                                            if (authService.isIdentified) {
                                              Get.toNamed(Routes.TRANSFER_FUNDS);
                                            } else {
                                              if (authService.user.value.tenantId != null && authService.user.value.tenantId!.isNotEmpty) {
                                                Get.toNamed(
                                                  Routes.IDENTIFICATION_VIEW,
                                                  arguments: [
                                                    'PayoutMethod',
                                                    false,
                                                    authService.user.value.tenantId!.isEmpty ? 0 : 6,
                                                  ],
                                                );
                                              } else {
                                                idVerificationBottomSheet(context);
                                              }
                                            }
                                          } else {
                                            if (authService.isIdentified) {
                                              Get.toNamed(Routes.TRANSFER_FUNDS);
                                            } else {
                                              if (authService.user.value.tenantId != null && authService.user.value.tenantId!.isNotEmpty) {
                                                Get.toNamed(
                                                  Routes.IDENTIFICATION_VIEW,
                                                  arguments: [
                                                    'PayoutMethod',
                                                    false,
                                                    authService.user.value.tenantId!.isEmpty ? 0 : 6,
                                                  ],
                                                );
                                              } else {
                                                idVerificationBottomSheet(context);
                                              }
                                            }
                                          }
                                        },
                                        amount:
                                            '\$ ${authService.user.value.balance == null || authService.user.value.balance!.available.toString() == "0.0" ? 0 : authService.user.value.balance!.available!.toStringAsFixed(2)}',
                                      ),
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(left: 20.w, right: 20.w),
                                      padding: EdgeInsets.only(top: 16.h),
                                      height: kHeight * 0.45,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16.w),
                                        border: Border.all(
                                          color: const Color(0xFF364670),
                                          width: 1,
                                        ),
                                        color: const Color(0xFF1D2335),
                                      ),
                                      child: Column(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                moneyInOutBox(
                                                  statusIcon: Icons.trending_up,
                                                  status: 'moneyIn'.tr,
                                                  amount: authService.user.value.balance == null ||
                                                          authService.user.value.balance!.moneyIn.toString() == '0.0'
                                                      ? '\$0.0'
                                                      : '\$${authService.user.value.balance!.moneyIn!.toStringAsFixed(2)}',
                                                  percentage: '42.9%',
                                                  statusColor: const Color(0xFF22C55E),
                                                ),
                                                moneyInOutBox(
                                                  statusIcon: Icons.trending_down,
                                                  status: 'moneyOut'.tr,
                                                  amount: authService.user.value.balance == null ||
                                                          authService.user.value.balance!.moneyOut.toString() == '0.0'
                                                      ? '\$0.0'
                                                      : '\$${authService.user.value.balance!.moneyOut!.toStringAsFixed(2)}',
                                                  percentage: '13.9%',
                                                  statusColor: const Color(0xFFFE768E),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 20.h),
                                          Padding(
                                            padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.h, bottom: 8.h),
                                            child: graphTab(
                                              controller: _tabController,
                                              tabs: [
                                                Tab(text: 'today'.tr),
                                                Tab(text: 'week'.tr),
                                                Tab(text: 'month'.tr),
                                                Tab(
                                                  child: Image.asset(
                                                    AppImages.calendar,
                                                    height: 22.w,
                                                    width: 22.w,
                                                  ),
                                                ),
                                              ],
                                              onTap: (val) async {
                                                _c.onTabBarChanged(val).then((value) {
                                                  if (_c.tabBarIndex.value == 3) {
                                                    datePickerWidget();
                                                  }
                                                });
                                              },
                                            ),
                                          ),
                                          _c.tabBarIndex.value == 3 && _c.selectedStartDate.value.isNotEmpty && _c.selectedEndDate.value.isNotEmpty
                                              ? selectedRange(date: '${_c.selectedStartDate.value} - ${_c.selectedEndDate.value}')
                                              : const SizedBox(),
                                          Expanded(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(12.w),
                                                color: AppColors.disableButtonColor,
                                              ),
                                              width: kWidth,
                                              margin: EdgeInsets.only(top: 12.h, left: 4.w, right: 4.w, bottom: 4.w),
                                              padding: const EdgeInsets.all(2.0),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12.w),
                                                child: _c.isChartLoading.isTrue
                                                    ? Center(child: SizedBox(height: 35.w, width: 35.w, child: const CircularProgressIndicator()))
                                                    : _c.tabBarIndex.value == 0
                                                        ? mainData(dayGraphData)
                                                        : _c.tabBarIndex.value == 1
                                                            ? mainData(weekGraphData)
                                                            : _c.tabBarIndex.value == 2
                                                                ? mainData(monthGraphData)
                                                                : mainData(dayGraphData),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1D2335),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20.w),
                                          topRight: Radius.circular(20.w),
                                        ),
                                      ),
                                      padding: EdgeInsets.all(20.w),
                                      child: splitAndTransactionsTab(
                                        controller: _typeController,
                                        tabs: [
                                          Tab(text: 'splits'.tr),
                                          Tab(text: 'transactions'.tr),
                                        ],
                                        onTap: (val) async {
                                          _c.onTypeTabBarChanged(val);
                                        },
                                      ),
                                    ),
                                    Container(
                                      height: getHeight(),
                                      color: const Color(0xFF1D2335),
                                      child: TabBarView(
                                        controller: _typeController,
                                        physics: const NeverScrollableScrollPhysics(),
                                        children: [
                                          /// Contracts Tab
                                          Container(
                                            color: Colors.transparent,
                                            child: _c.isContractLoading.isTrue
                                                ? SizedBox(
                                                    height: 200.h,
                                                    child: const Center(
                                                      child: CircularProgressIndicator(),
                                                    ),
                                                  )
                                                : _c.contractListHelper.isEmpty
                                                    ? SizedBox(
                                                        height: 200.h,
                                                        child: Center(
                                                          child: Text(
                                                            'noSplitFound'.tr,
                                                            style: interTextStyle.copyWith(
                                                                color: AppColors.textWhiteColor, fontSize: 20, fontWeight: FontWeight.w600),
                                                          ),
                                                        ),
                                                      )
                                                    : Container(
                                                        color: Colors.transparent,
                                                        child: ListView.builder(
                                                          padding: EdgeInsets.zero,
                                                          itemCount: _c.contractListHelper.length,
                                                          shrinkWrap: true,
                                                          physics: const NeverScrollableScrollPhysics(),
                                                          itemBuilder: (context, index) {
                                                            SimpleContractHelper contract = _c.contractListHelper[index];
                                                            return splitsCard(
                                                              imageUrl: contract.imageUrl,
                                                              title: contract.title!,
                                                              isActive: contract.isActive.value,
                                                              index: index,
                                                            );
                                                          },
                                                        ),
                                                      ),
                                          ),

                                          /// Transactions Tab
                                          Container(
                                            color: Colors.transparent,
                                            child: _c.isTransactionLoading.isTrue
                                                ? SizedBox(
                                                    height: 200.h,
                                                    child: const Center(
                                                      child: CircularProgressIndicator(),
                                                    ),
                                                  )
                                                : _c.tansactionsList.value.transactions == null || _c.tansactionsList.value.transactions!.isEmpty
                                                    ? SizedBox(
                                                        height: 200.h,
                                                        child: Center(
                                                          child: Text(
                                                            'noTransactionFound'.tr,
                                                            style: interTextStyle.copyWith(
                                                                color: AppColors.textWhiteColor, fontSize: 20, fontWeight: FontWeight.w600),
                                                          ),
                                                        ),
                                                      )
                                                    : Container(
                                                        color: Colors.transparent,
                                                        child: ListView.builder(
                                                          padding: EdgeInsets.zero,
                                                          itemCount: _c.tansactionsList.value.transactions!.length,
                                                          shrinkWrap: true,
                                                          physics: const NeverScrollableScrollPhysics(),
                                                          itemBuilder: (context, index) {
                                                            TransactionDetail userTransaction = _c.tansactionsList.value.transactions![index];
                                                            return transactionCard(
                                                              onTap: () {
                                                                _c.setSelectedTransactionIndex(index);
                                                                Get.toNamed('/transaction-detail-view', arguments: [userTransaction]);
                                                              },
                                                              transactionProfileImage: getTransactionProfile(userTransaction),
                                                              userName: getUserNameForTransaction(userTransaction),
                                                              transactionType: checkTransactionType(userTransaction),
                                                              quantity: userTransaction.amount!.quantity!.toStringAsFixed(2),
                                                              transactionDate: userTransaction.transactionDate!,
                                                              transactionTypeBadge: getTransactionTypeImage(userTransaction),
                                                            );
                                                          },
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
                    ],
                  ),
                )),
          ),
          Obx(() => bottomNavController.hideNavBar.isFalse ? bottomNavLine() : const SizedBox())
        ],
      ),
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
          height: kHeight * 0.78,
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
              Padding(
                padding: const EdgeInsets.all(20.0),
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
                  gradientDecoration: false,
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

  void getWeekMonthData(bool isWeek) {
    var random = Random();
    int totalDays = isWeek ? DateTime.now().weekday : DateTime.now().day;
    _values = [];
    for (var i = 0; i < totalDays; i++) {
      _values.add(FlSpot(i.toDouble(), random.nextInt(200) + 50));
    }
  }

  void getDateRangeData() {
    if (_c.selectedStartDate.value.isNotEmpty && _c.selectedEndDate.value.isNotEmpty) {
      DateTime startDate = DateFormat('d/M/y').parse(_c.selectedStartDate.value, true);
      DateTime endDate = DateFormat('d/M/y').parse(_c.selectedEndDate.value, true);
      int diff = endDate.difference(startDate).inDays;
      _values = [];
      var random = Random();
      for (var i = 0; i <= diff; i++) {
        _values.add(FlSpot(i.toDouble(), random.nextInt(200) + 50));
      }
    }
  }

  Widget mainData(List<ChartData> data) {
    double minY = double.maxFinite;
    double maxY = double.minPositive;
    double count = 0;

    if (_c.tabBarIndex.value == 3) {
      getDateRangeData();
    } else if (_c.tabBarIndex.value > 0) {
      getWeekMonthData(_c.tabBarIndex.value == 1);
    } else {
      _values = data.map((datum) {
        double y = datum.close;
        if (minY > datum.close) minY = datum.close;
        if (maxY < datum.close) maxY = datum.close;
        return FlSpot(count++, y);
      }).toList();
    }

    _minX = _values.first.x;
    _maxX = _values.last.x;
    _minY = (minY / _divider).floorToDouble() * _divider;
    _maxY = (maxY / _divider).ceilToDouble() * _divider;
    _leftTitlesInterval = ((_maxY - _minY) / (_leftLabelsCount - 1)).floorToDouble();
    Log.d('_minX $_minX');
    Log.d('_maxX $_maxX');

    return Container(
        padding: const EdgeInsets.only(top: 10.0),
        height: kHeight * 0.299,
        width: kWidth,
        child: LineChart(
          duration: const Duration(milliseconds: 1000),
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
            minX: 0,
            maxX: _values.length - 1,
            minY: 50,
            maxY: 350,
            lineBarsData: [
              LineChartBarData(
                gradient: const LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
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
                      const Color(0xFF311867).withOpacity(0.0),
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
                  tooltipBgColor: Colors.white,
                  getTooltipItems: (List<LineBarSpot> touchedSpots) {
                    return touchedSpots.map((LineBarSpot touchedSpot) {
                      return LineTooltipItem(
                        '\+\$${touchedSpot.y.toStringAsFixed(1)}',
                        TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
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
        ));
  }

  AxisTitles _leftTitles() {
    return AxisTitles(
      sideTitles: SideTitles(
        showTitles: false,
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
        interval: 70,
      ),
    );
  }

  AxisTitles _bottomTitles() {
    double prevValue = -1.0;
    return AxisTitles(
      sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            Widget text;
            if (prevValue > 0.0 && (value - prevValue) == 1.0 && meta.appliedInterval > 1.0) {
              text = const Text('');
            } else {
              prevValue = value;
              if (_c.tabBarIndex.value == 0) {
                final dateLocal = dayGraphData[value.toInt()].date!.toLocal();
                final hour = int.parse(DateFormat.H().format(dateLocal));
                final mins = int.parse(DateFormat.m().format(dateLocal));
                text = Text(
                  "${hour < 10 ? "0" : ""}$hour:${mins < 10 ? "0" : ""}$mins",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14.sp,
                  ),
                  maxLines: 2,
                );
              } else if (_c.tabBarIndex.value == 1) {
                final DateTime date = DateTime.now().subtract(Duration(days: DateTime.now().weekday - value.toInt() - 1));
                text = Text(DateFormat('E').format(date),
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14.sp,
                    ));
              } else if (_c.tabBarIndex.value == 2) {
                text = Text(
                  "${DateTime.now().month < 10 ? "0" : ""}${DateTime.now().month}/${(value.toInt() + 1) < 10 ? "0" : ""}${value.toInt() + 1}",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 14.sp,
                  ),
                );
              } else {
                if (_c.selectedStartDate.value.isNotEmpty) {
                  DateTime startDate = DateFormat('d/M/y').parse(_c.selectedStartDate.value, true).add(Duration(days: value.toInt()));
                  text = Text(
                    "${startDate.month < 10 ? "0" : ""}${startDate.month}/${(startDate.day) < 10 ? "0" : ""}${startDate.day}",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14.sp,
                    ),
                  );
                } else {
                  text = const Text('');
                }
              }
            }
            return SideTitleWidget(
              axisSide: meta.axisSide,
              child: text,
            );
          },
          reservedSize: kIsIPad ? 50.0 : 30.0,
          interval: getInterval()),
    );
  }

  double getInterval() {
    return _c.tabBarIndex.value == 0
        ? (_values.length / 6).ceilToDouble()
        : _c.tabBarIndex.value == 2
            ? (_values.length / 5).ceilToDouble()
            : _c.tabBarIndex.value == 3
                ? (_values.length / 8).ceilToDouble()
                : 1.0;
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

  idVerificationBottomSheet(BuildContext context) {
    return CustomGetBottomSheet().show(
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              bottom: 16.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.0.h),
                Container(
                  height: 5.0.h,
                  width: 40.0.w,
                  decoration: BoxDecoration(
                    color: Color(0xFFD0D5DD).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                SizedBox(height: 24.0.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'idVerification'.tr,
                      style: interTextStyle.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Container(
                        margin: EdgeInsets.only(left: 24.w),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 28.h,
                ),
                Container(
                  height: 100.h,
                  width: 100.h,
                  padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 22.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF991EFF),
                        Color(0xFF56BBFF),
                      ],
                    ),
                    shape: BoxShape.circle,
                    color: const Color(0xFF1D2335),
                  ),
                  child: Image(
                    image: AssetImage(AppImages.union),
                  ),
                ),
                SizedBox(
                  height: 24.h,
                ),
                Text(
                  'verifyYourIdToWithdrawFunds'.tr,
                  style: interTextStyle.copyWith(fontSize: 14.sp, color: AppColors.secondaryTextColor, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 22.h,
                ),
                CustomButton(
                  height: 48.h,
                  onPressed: () {
                    Get.back();
                    Get.toNamed(
                      Routes.IDENTIFICATION_VIEW,
                      arguments: [
                        'PayoutMethod',
                        false,
                        authService.user.value.tenantId == null || authService.user.value.tenantId!.isEmpty ? 0 : 6,
                      ],
                    );
                  },
                  buttonLabel: '',
                  //backgroundColor: Colors.transparent,
                  borderSide: const BorderSide(width: 0),
                  elevation: 0,
                  gradientDecoration: true,
                  child: Text(
                    'verifyID'.tr,
                    style: interTextStyle.copyWith(fontSize: 16.sp, color: AppColors.appWhiteColor, fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(
                  height: 20.h,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
