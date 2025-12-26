import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/over_and_loading.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/analytics.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/requestcontactmodel.dart';
import 'package:mozaic/app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:mozaic/app/modules/home/widget/extensions.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

import '../../../data/storage_key.dart';
import '../../../models/notificationunreadmodel.dart';

class DashboardController extends GetxController {
  RxInt tabBarIndex = 3.obs;
  RxInt maxXAxisCount = 4.obs;

  RxBool isLoading = true.obs;
  RxBool isChartLoading = false.obs;

  final _apiServices = Get.find<ApiServices>();

  RxBool isContractLoading = false.obs;
  Rx<SimpleContract> contractList = SimpleContract().obs;
  RxList<SimpleContractHelper> contractListHelper = RxList.empty();

  Rx<NotificationUnreadCount> unRead = NotificationUnreadCount().obs;
  RxString selectedStartDate = ''.obs;
  final storage = Get.find<StorageService>();

  final nativeChannel = GlobalConstant.nativeChannel;
  final eventChannel = const EventChannel('notificationHandlerEvent');

  final authService = Get.find<AuthenticationService>();

  RxBool isVerificationCompleted = false.obs;
  RxBool isHidePaymentView = false.obs;
  RxBool isHideVerificationView = false.obs;
  Rx<Analytics> moneyIn = Analytics([]).obs;
  Rx<Analytics> moneyOut = Analytics([]).obs;

  Rx<RequestContact> impUpdates = RequestContact().obs;

  PagingController<int, UserRequestData> impUpdatesController =
      PagingController(firstPageKey: 1);
  RxList<UserRequestData> userRequestData = <UserRequestData>[].obs;

  PagingController<int, SimpleContractHelper> projectListController =
      PagingController(firstPageKey: 1);
  RxList<SimpleContractHelper> projectList = <SimpleContractHelper>[].obs;

  final bottomNavController = Get.put(BottomNavBarController());
  RxDouble maxAmount = 10.0.obs;

  List<double> totalIns = [];
  List<double> totalOuts = [];
  RxInt selectedDataPointIndex = 0.obs;

  RxBool doItLater = false.obs;
  RxBool isGridView = true.obs;

  RxBool isUserOnBoarded = true.obs;
  RxBool isTasksLoading = true.obs;
  Timer? _payoutStepsTimer;

  @override
  Future<void> onInit() async {
    selectedDataPointIndex.value = -1;
    super.onInit();

    // Start watching for payoutSteps changes
    ever(authService.user, (_) {
      if (authService.user.value.payoutSteps.tasks.isNotEmpty) {
        _payoutStepsTimer?.cancel(); // Cancel any existing timer
        updatePayoutSteps();
      }
    });

    // Set up a timer to check for payoutSteps periodically
    _payoutStepsTimer = Timer.periodic(Duration(seconds: 2), (_) {
      if (authService.user.value.payoutSteps.tasks.isNotEmpty) {
        _payoutStepsTimer?.cancel();
        updatePayoutSteps();
      }
    });

    await authService.getBalance();

    if (authService.user.value.tenantId?.isEmpty == false) {
      isLoading.value = true;
      // await getContracts(1);
      await getUnReadCount().then((value) {
        isLoading.value = false;
      });
      await getAnalytics();
    } else {
      isLoading.value = false;
    }
    if (Platform.isIOS) {
      listenToNotificationData();
    }
    getRequestContact(1);

    SystemChannels.lifecycle.setMessageHandler((msg) async {
      if (msg == AppLifecycleState.resumed.toString() &&
          await authService.getShouldRefreshProfile()) {
        await refreshDashboard();
      }
      return null;
    });
  }

  void updatePayoutSteps() {
    isTasksLoading.value = false;
    final count = authService.user.value.payoutSteps.tasks
        .where((item) => item.status == true)
        .length;

    if (count == getTotalSteps()) {
      isUserOnBoarded.value = true;
    } else {
      isUserOnBoarded.value = false;
    }

    getPaymentCompletedCount(needTimer: authService.justFinishedSteps.isTrue);
  }

  @override
  void onClose() {
    _payoutStepsTimer?.cancel();
    super.onClose();
  }

  Future<void> refreshDashboard() async {
    isLoading.value = true;
    await authService.getBalance();
    if (authService.user.value.tenantId?.isEmpty == false) {
      // await getContracts(1);
      await getUnReadCount();
    }
    isLoading.value = false;
  }

  int getPaymentCompletedCount({bool needTimer = false}) {
    Log.d('getPaymentCompletedCount :: ${needTimer}');

    if (authService.user.value.payoutSteps.tasks.length == 0) {
      return 0;
    }
    final count = authService.user.value.payoutSteps.tasks
        .where((item) => item.status == true)
        .length;

    if (count == getTotalSteps() && isIdentityVerified() == true) {
      isHideVerificationView.value = true;
      // isVerificationCompleted.value = true;
      isHidePaymentView.value = false;
      if (needTimer) {
        Timer(Duration(seconds: 2), () {
          isVerificationCompleted.value = false;
          isHidePaymentView.value = true;
          authService.justFinishedSteps.value = false;
          refresh();
        });
      } else {
        isVerificationCompleted.value = false;
        isHidePaymentView.value = true;
        refresh();
      }
    }
    return count;
  }

  int getTotalSteps() {
    return authService.user.value.payoutSteps.tasks.length;
  }

  bool isIdentityVerified() {
    Log.d(
        'authService.user.value.verify.currentlyDue ==== ${authService.user.value.verify.currentlyDue}');
    if (authService.user.value.verify.currentlyDue != null &&
        authService.user.value.verify.currentlyDue!.length > 0 &&
        authService.user.value.verify.currentlyDue!
            .contains('individual.id_number') &&
        authService.user.value.payoutSteps.tasks.length > 0) {
      if (authService.user.value.payoutSteps.tasks[0].isInProgress == false) {
        makeFirstStepInProgress();
      }
      Log.d('return false');
      return false;
    } else if (authService.user.value.payoutSteps.tasks.length > 0 &&
        authService.user.value.payoutSteps.tasks[0].isInProgress) {
      return false;
    }
    Log.d('return true');
    return true;
  }

  Future<void> makeFirstStepInProgress() async {
    await authService.updateTaskStatus(0, newStatus: 'inProgress');
  }

  bool isCompleted(int index) {
    return authService.user.value.payoutSteps.tasks[index].status ?? false;
  }

  bool isInProgress(int index) {
    if (index == 0) {
      return isIdentityVerified() == false;
    }
    return false;
  }

  bool needToDisableStep(int index) {
    switch (index) {
      case 1:
        return authService.user.value.payoutSteps.tasks[0].status == false &&
            authService.user.value.payoutSteps.tasks[0].isInProgress == false;
      case 3:
        return authService.user.value.payoutSteps.tasks[1].status == false;
      default:
        return false;
    }
  }

  void getVerificationCompleted(int index) async {
    switch (index) {
      case 0: // Go to identification flow
        if (authService.user.value.payoutSteps.tasks[0].isInProgress == false &&
            authService.user.value.payoutSteps.tasks[0].status == false) {
          Get.toNamed(Routes.IDENTIFICATION_VIEW);
        } else {
          if (isIdentityVerified() == false) {
            final selectedType =
                authService.user.value.entityType ?? 'individual';
            final selectedIcon = selectedType == 'individual'
                ? AppImages.userRound
                : AppImages.building;
            Get.toNamed(Routes.IDENTIFICATION_VIEW,
                arguments: ['firstPayout', 4, selectedType, selectedIcon]);
          }
        }
        break;
      case 1: // Go to add payment flow
        Get.toNamed(Routes.ADD_PAYMENT_METHOD_VIEW, arguments: [true]);
        break;
      case 2: // Go to add contact flow
        if (authService.user.value.payoutSteps.tasks[2].title ==
            'task_accept_payment_request') {
          bottomNavController.navBarController.jumpToTab(1);
        } else {
          Get.toNamed(Routes.INVITATION_VIEW);
        }
        break;
      case 3: // Go to withdrawal flow
        Get.toNamed(Routes.TRANSFER_FUNDS);
        break;
      default:
    }
  }

  void listenToNotificationData() {
    // For iOS
    nativeChannel.invokeMethod('GetInitialNotification').then((value) async {
      Log.d('Got payload from native channel: $value');
      if (value!['notification_type'] == 'contract_create') {
        if (value!['contract_id'] != null) {
          Get.toNamed(
            Routes.CONTRACT_REVIEW_VIEW,
            arguments: {'contractId': value!['contract_id']},
          );
        }
      } else if (value!['notification_type'] == 'contact_create') {
        authService.isFromNotification = true;
        bottomNavController.navBarController.jumpToTab(2);
      } else if (value!['notification_type'] == 'payment_received' ||
          value!['notification_type'] == 'payment_success') {
        Log.d(
            'Notification :: 1 notification_type :: iOS :: ${value!['notification_type']}');
        Log.d('Notification :: 1 payment_id :: iOS :: ${value!['payment_id']}');

        if (value!['payment_id'] != null) {
          Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [value!]);
        }
      }
    }).catchError((err) {
      Log.d('Error while getting payload from native channel: $err');
    });

    eventChannel.receiveBroadcastStream().map((value) {
      if (value!['notification_type'] == 'contract_create') {
        if (value!['contract_id'] != null) {
          Get.toNamed(
            Routes.CONTRACT_REVIEW_VIEW,
            arguments: {'contractId': value!['contract_id']},
          );
        }
      } else if (value!['notification_type'] == 'contact_create') {
        authService.isFromNotification = true;
        bottomNavController.navBarController.jumpToTab(2);
      } else if (value!['notification_type'] == 'payment_received' ||
          value!['notification_type'] == 'payment_success') {
        Log.d(
            'Notification :: 2 notification_type :: iOS :: ${value!['notification_type']}');
        Log.d('Notification :: 2 payment_id :: iOS :: ${value!['payment_id']}');

        if (value!['payment_id'] != null) {
          Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [value!]);
        }
      }
    }).listen((event) {
      Log.d('Start listening to notification data');
    });
  }

  Future<void> getUnReadCount() async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.unReadCount,
        queryParameters: {
          'Limit': 10,
          // "Page": 1,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          unRead.value = NotificationUnreadCount.fromJson(data);
        } else {}
      } else {}
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      Log.e('dioErr.toString() ==== 22 ${err.toString()}');
      Log.e('dioErr.toString() ==== 22 ${err.toString() != ''}');
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  Map<String, String> getParamsForAnalytics() {
    DateTime startDate = DateTime.now(), endDate = DateTime.now();
    switch (tabBarIndex.value) {
      case 0:
        startDate = DateTime.utc(
            startDate.year, startDate.month, startDate.day - 6, 0, 0, 0);
        break;
      case 1:
        startDate = DateTime.utc(
            startDate.year, startDate.month, startDate.day - 27, 0, 0, 0);
        break;
      case 2:
        startDate =
            DateTime.utc(startDate.year, startDate.month - 2, 1, 0, 0, 0);
        break;
      case 3:
        startDate =
            DateTime.utc(startDate.year, startDate.month - 11, 1, 0, 0, 0);
      default:
        return {};
    }
    return {
      'fromDate': startDate.toUtc().format("yyyy-MM-dd'T'00:00:00.000'Z'"),
      'toDate': endDate.toUtc().format("yyyy-MM-dd'T'23:59:59.000'Z'"),
    };
  }

  Future<void> getAnalytics() async {
    try {
      isChartLoading.value = true;
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.analytics,
        queryParameters: getParamsForAnalytics(),
      );
      Log.d('getAnalytics() response ===== $response');
      if (response != null) {
        if (response.statusCode == 200) {
          moneyIn.value =
              Analytics.fromJson(response.data['series'][0]['data']);
          moneyOut.value =
              Analytics.fromJson(response.data['series'][1]['data']);
        }
      }
      isChartLoading.value = false;
    } on DioException catch (dioErr) {
      isChartLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      isChartLoading.value = false;
      Log.e('dioErr.toString() ==== ${err.toString()}');
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  Future<void> onTabBarChanged(int value) async {
    FireBaseAnalytics.logEvent(page: 'HomeView');
    selectedDataPointIndex.value = -1;
    tabBarIndex.value = value;
    getAnalytics();
    if (value == 0) {
      maxXAxisCount.value = 4; // weeks
    } else if (value == 1) {
      maxXAxisCount.value = 8; // weeks
    } else if (value == 2) {
      maxXAxisCount.value = 3; // months
    } else if (value == 3) {
      maxXAxisCount.value = 12; // months
    } else if (value == 4) {
      maxXAxisCount.value = 4;
    }
  }

  String getMoneyInOut({bool isMoneyIn = true}) {
    double amount = 0.0;
    if (selectedDataPointIndex.value == -1) {
      if (authService.user.value.balance == null) {
        amount = 0.0;
      } else {
        var datapoints = isMoneyIn ? totalIns : totalOuts;
        datapoints.forEach((d) {
          amount += d;
        });
      }
    } else {
      amount = isMoneyIn
          ? totalIns[selectedDataPointIndex.value]
          : totalOuts[selectedDataPointIndex.value];
    }
    return '\$${formatTotal(amount)}';
  }

  double getMoneyInOutAmount({bool isMoneyIn = true}) {
    double amount = 0.0;
    if (selectedDataPointIndex.value == -1) {
      if (authService.user.value.balance == null) {
        amount = 0.0;
      } else {
        var datapoints = isMoneyIn ? totalIns : totalOuts;
        datapoints.forEach((d) {
          amount += d;
        });
      }
    } else {
      amount = isMoneyIn
          ? totalIns[selectedDataPointIndex.value]
          : totalOuts[selectedDataPointIndex.value];
    }
    return amount;
  }

  double getMaxAmount() {
    Log.d('getMaxAmount() result === ${maxAmount.value}');
    return maxAmount.value + (maxAmount.value * 0.25);
  }

  List<BarChartGroupData> getGroupChartData() {
    DateTime startDate = DateTime.now(), endDate = DateTime.now();
    List<BarChartGroupData> bars = [];
    double totalIn = 0.0, totalOut = 0.0;

    totalIns.clear();
    totalOuts.clear();

    if (tabBarIndex.value == 0) {
      for (var i = 0; i < 7; i++) {
        startDate = DateTime.now().subtract(Duration(days: i));
        DateFormat format = DateFormat('yyyy-MM-dd');
        String date = format.format(startDate);
        DateTime parsedDate = format.parse(date, true);

        totalIn = moneyIn.value.getTotalMoney(parsedDate, parsedDate);
        totalOut = moneyOut.value.getTotalMoney(parsedDate, parsedDate);

        totalIns.add(totalIn);
        totalOuts.add(totalOut);
      }
    } else if (tabBarIndex.value == 1) {
      for (var i = 1; i <= 4; i++) {
        endDate = i == 1 ? startDate : startDate.subtract(Duration(days: 1));
        startDate = endDate.subtract(Duration(days: 6));
        DateFormat format = DateFormat('yyyy-MM-dd');
        String sDate = format.format(startDate);
        String eDate = format.format(endDate);

        DateTime parsedStartDate = format.parse(sDate, true);
        DateTime parsedEndDate = format.parse(eDate, true);

        totalIn = moneyIn.value.getTotalMoney(parsedStartDate, parsedEndDate);
        totalOut = moneyOut.value.getTotalMoney(parsedStartDate, parsedEndDate);

        totalIns.add(totalIn);
        totalOuts.add(totalOut);
      }
    } else {
      for (var i = 0; i < (tabBarIndex.value == 2 ? 3 : 12); i++) {
        startDate = DateTime(
            DateTime.now().year, DateTime.now().month - i, startDate.day);

        DateTime firstDayMonth =
            DateTime.utc(startDate.year, startDate.month, 1);
        DateTime lastDayMonth =
            DateTime.utc(startDate.year, startDate.month + 1, 1)
                .subtract(Duration(days: 1));

        DateFormat format = DateFormat('yyyy-MM-dd');
        String sDate = format.format(firstDayMonth);
        String eDate = format.format(lastDayMonth);

        Log.d('first date of month === $sDate');
        Log.d('last date of month === $eDate');

        DateTime parsedStartDate = format.parse(sDate, true);
        DateTime parsedEndDate = format.parse(eDate, true);

        totalIn = moneyIn.value.getTotalMoney(parsedStartDate, parsedEndDate);
        totalOut = moneyOut.value.getTotalMoney(parsedStartDate, parsedEndDate);

        totalIns.add(totalIn);
        totalOuts.add(totalOut);
      }
    }
    if (totalIns.length > 0) {
      maxAmount.value = max(totalIns.reduce(max), totalOuts.reduce(max));
      if (maxAmount.value <= 0.0) {
        maxAmount.value = 10.0;
      }
    } else {
      maxAmount.value = 10.0; // TEMP fix for crash
    }

    for (var i = 0; i < totalIns.length; i++) {
      bars.add(makeGroupData(
          i,
          totalIns[i] <= 0.0 ? maxAmount.value * 0.03 : totalIns[i],
          totalOuts[i] <= 0.0 ? maxAmount.value * 0.03 : totalOuts[i]));
    }

    Log.d('bars ===== $bars');
    totalIns = totalIns.reversed.toList();
    totalOuts = totalOuts.reversed.toList();

    return bars.reversed.toList();
  }

  List getLineChartData(double max) {
    List<FlSpot> _moneyInValues = [];
    List<FlSpot> _moneyOutValues = [];
    List<FlSpot> _zerosValues = [];
    int n = 0;
    if (tabBarIndex.value == 0) {
      n = 7;
    } else if (tabBarIndex.value == 1) {
      n = 4;
    } else if (tabBarIndex.value == 2) {
      n = 3;
    } else if (tabBarIndex.value == 3) {
      n = 12;
    }
    for (var i = 0; i < n; i++) {
      _moneyInValues.add(FlSpot(i.toDouble(), max));
      _moneyOutValues.add(FlSpot(i.toDouble(), max));
      _zerosValues.add(FlSpot(i.toDouble(), maxAmount.value * 0.03));
    }
    return [_moneyInValues, _moneyOutValues, _zerosValues];
  }

  double getRightPadding() {
    if (tabBarIndex.value == 0) {
      return kIsIPad ? 70.w : 35.w;
    } else if (tabBarIndex.value == 1) {
      return kIsIPad ? 115.w : 63.w;
    } else if (tabBarIndex.value == 2) {
      return kIsIPad ? 145.w : 80.w;
    } else {
      return kIsIPad ? 40.w : 19.w;
    }
  }

  double getLeftPadding() {
    if (tabBarIndex.value == 0) {
      return kIsIPad ? 70.w : 74.w;
    } else if (tabBarIndex.value == 1) {
      return kIsIPad ? 115.w : 100.w;
    } else if (tabBarIndex.value == 2) {
      return kIsIPad ? 145.w : 117.w;
    } else {
      return kIsIPad ? 40.w : 57.w;
    }
  }

  double getTooltipGradientWidth() {
    if (tabBarIndex.value == 3) {
      return kIsIPad ? 50.w : 30.w;
    }
    return kIsIPad ? 70.w : 50.w;
  }

  List<String> getTooltipText() {
    List<String> tooltipText = [];
    DateTime startDate = DateTime.now(), endDate = DateTime.now();

    if (tabBarIndex.value == 0) {
      for (var i = 0; i < 7; i++) {
        startDate = DateTime.now().subtract(Duration(days: i));
        String startD = DateFormat('d').format(startDate);
        String startM = DateFormat('MMM').format(startDate);
        String startY = DateFormat('y').format(startDate);
        tooltipText.add('${startD} ${startM} ${startY}');
      }
    } else if (tabBarIndex.value == 1) {
      for (var i = 1; i <= 4; i++) {
        endDate = i == 1 ? startDate : startDate.subtract(Duration(days: 1));
        startDate = endDate.subtract(Duration(days: 6));
        String startD = DateFormat('d').format(startDate);
        String endD = DateFormat('d').format(endDate);
        String startM = DateFormat('MMM').format(startDate);
        String endM = DateFormat('MMM').format(endDate);
        String startY = DateFormat('y').format(startDate);
        String endY = DateFormat('y').format(endDate);
        if (startM == endM && startY == endY) {
          tooltipText.add('${startD}-${endD} ${endM} ${startY}');
        } else if (startY != endY) {
          tooltipText
              .add('${startD} ${startM} ${startY}-${endD} ${endM} ${endY}');
        } else {
          tooltipText.add('${startD} ${startM}-${endD} ${endM} ${startY}');
        }
      }
    } else {
      for (var i = 1; i <= (tabBarIndex.value == 2 ? 3 : 12); i++) {
        String startM = DateFormat('MMMM').format(startDate);
        String startY = DateFormat('y').format(startDate);
        startDate =
            DateTime(startDate.year, startDate.month - 1, startDate.day);
        tooltipText.add('${startM} ${startY}');
      }
    }
    Log.d('tooltipText ==== $tooltipText');
    return tooltipText.reversed.toList();
  }

  BarChartGroupData makeGroupData(int x, double y1, double y2) {
    return BarChartGroupData(
      barsSpace: 0,
      x: x,
      barRods: [
        BarChartRodData(
            toY: y1,
            color: Color(0xFF6154FD),
            width: 10.w,
            borderRadius: BorderRadius.all(Radius.zero)),
        BarChartRodData(
            toY: y2,
            color: Color(0xFF00E1FF),
            width: 10.w,
            borderRadius: BorderRadius.all(Radius.zero)),
      ],
    );
  }

  Future<void> setDoItLater() async {
    bool? isDoItLater = await storage.readBool(StorageKey.doItLater);
    if(isDoItLater != null)
      {
        doItLater.value = (isDoItLater)!;
      }
  }

  Future<Map<String, String>> getEarnings(String? contractId) async {
    try {
      final response = await _apiServices.get(
          endPoint: ApiEndpoints.getEarnings.replaceFirst('!@id', contractId!));
      if (response != null) {
        if (response.statusCode == 200) {
          Log.d('getEarnings ::: ${response.data}');
          if (response.data[''] != null) {
            isContractLoading.value = false;
            return {'user_earning': '0.00', 'last_payment_date': ''};
          } else {
            return {
              'user_earning': response.data['user_earning']
                  ['localized_formatted_quantity'],
              'last_payment_date':
                  response.data.containsKey('last_payment_date')
                      ? response.data['last_payment_date']
                      : ''
            };
          }
        } else {
          Log.e('getEarnings ::: failed ====');
          return {'user_earning': '0.00', 'last_payment_date': ''};
        }
      } else {
        Log.e('getEarnings ::: null ====');
        return {'user_earning': '0.00', 'last_payment_date': ''};
      }
    } on DioException catch (dioErr) {
      Log.e('getEarnings ::: DioException ==== ${dioErr}');
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('getEarnings ::: DATA - $data');
      } else {}
      Log.e('getEarnings ::: dioErr.toString() ==== ${dioErr.toString()}');
      return {'user_earning': '0.00', 'last_payment_date': ''};
    } catch (err) {
      Log.e('getEarnings ::: err.toString() ==== ${err.toString()}');
      return {'user_earning': '0.00', 'last_payment_date': ''};
    }
  }

  Future<void> registerDeviceToken({
    required String token,
  }) async {
    var storedToken = await storage.readString(StorageKey.deviceToken);
    storage.writeString(key: 'DeviceToken', value: token);
    try {
      Map<String, dynamic> data = {
        'Platform': Platform.isIOS ? 'apns' : 'fcm',
        'Handle': token,
      };
      Log.d('Payload Data ---- $data');
      final response = await _apiServices.put(
          endPoint: ApiEndpoints.registerDeviceToken, reqData: data);
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          storage.writeString(key: StorageKey.registeredId, value: '$data');
          storage.writeBool(
              key: StorageKey.isDeviceTokenRegistered, value: true);
          Log.d('DEVICE TOKEN REGISTER SUCCESSFULLY!');
          Log.d('Response Data of Registered device token ---- $data');
          // Toast.successToast(
          //   message: 'Response Data of Registered device token ---- $data',
          // );
        }
      }
    } on DioException catch (dioErr) {
      isLoading.value = false;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Toast.errorToast(
          message: data[0]['ErrorMessage'] ?? 'somethingWentWrong'.tr,
        );
      } else {
        Toast.errorToast(
          message: 'somethingWentWrong'.tr,
        );
      }
    } catch (error) {
      Log.e('Error while register device token ---- $error');
      if (error != null && error.toString() != '') {
        Toast.errorToast(message: error.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    }
  }

  void setUserRequestData(List<UserRequestData> value) =>
      userRequestData.value = value;

  Future<void> getRequestContact(int pageKey,
      {bool isFromDetail = false}) async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.getRequestContacts,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': pageKey,
          'ContactStatus': 'invited'
        },
        header: authService.user.value.tenantId!,
      );
      if (response != null) {
        if (response.statusCode == 200) {
          if (isFromDetail) {
            RequestContact cData = RequestContact.fromJson(response.data);
            if (pageKey == 1) {
              userRequestData.clear();
            }
            setUserRequestData(cData.data!);
            final isLastPage = cData.data!.length < GlobalConstant.pageLimit;
            if (isLastPage) {
              impUpdatesController.appendLastPage(userRequestData);
            } else {
              impUpdatesController.appendPage(userRequestData, pageKey + 1);
            }
          } else {
            impUpdates.value = RequestContact.fromJson(response.data);
            impUpdates.refresh();
          }
        }
      }
    } catch (error) {
      Log.d(error.toString());
    }
  }

  String getInviterName(InvitingContact? contact) {
    String name = contact != null && contact.displayName!.isNotEmpty
        ? contact.displayName ?? ''
        : contact!.email ?? '';
    name = name.isNotEmpty ? name + ' ' + 'invitedYouToTheirNetwork'.tr : '';
    return name;
  }

  Future<bool> acceptContact({required String id, required int index}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.acceptInvitation}/${id}/accept-request',
        reqData: {
          'contact_status': 'accepted' // accepted or rejected
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          LoadingOverlay.of().hide();
          impUpdatesController.itemList!.removeAt(index);
          Toast.successToast(message: 'requestAccept'.tr);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  Future<bool> declineContact({required String id, required int index}) async {
    try {
      LoadingOverlay.of().show();
      final response = await _apiServices.post(
        endPoint: '${ApiEndpoints.declineInvitation}/${id}/reject-request',
        reqData: {
          'contact_status': 'rejected' // accepted or rejected
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA - $data');
          LoadingOverlay.of().hide();
          impUpdatesController.itemList!.removeAt(index);
          Toast.successToast(message: 'requestRejected'.tr);
        } else {
          LoadingOverlay.of().hide();
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        LoadingOverlay.of().hide();
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      LoadingOverlay.of().hide();
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  void setProjectListData(List<SimpleContractHelper> value) =>
      projectList.value = value;

  Future<void> getContracts(int pageKey) async {
    try {
      isContractLoading.value = true;
      final response = await _apiServices
          .get(endPoint: ApiEndpoints.getContractsAPI, queryParameters: {
        'Limit': GlobalConstant.pageLimit,
        'Page': 1,
      });

      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          contractList.value = SimpleContract.fromJson(data);
          contractListHelper = RxList.empty();

          for (var contract in contractList.value.contracts!) {
            var helper = SimpleContractHelper.fromSimpleContract(contract);
            if (helper.contractId != null) {
              var earningsData = await getEarnings(helper.contractId);
              helper.earnings = earningsData['user_earning'];
              Log.d(
                  'contractListHelper ==== ${earningsData['last_payment_date']}');
              if (earningsData['last_payment_date'] == '0001-01-01T00:00:00') {
                helper.lastPaymentDate = '';
              } else {
                helper.lastPaymentDate = earningsData['last_payment_date'];
              }
            }
            contractListHelper.add(helper);
          }

          Log.d('contractListHelper ==== $contractListHelper');

          if (pageKey == 1) {
            projectList.clear();
          }
          setProjectListData(contractListHelper);
          final isLastPage =
              contractListHelper.length < GlobalConstant.pageLimit;
          if (isLastPage) {
            projectListController.appendLastPage(projectList);
          } else {
            projectListController.appendPage(projectList, pageKey + 1);
          }
          isContractLoading.value = false;
        } else {
          isContractLoading.value = false;
        }
      } else {
        isContractLoading.value = false;
      }
    } on DioException catch (dioErr) {
      isContractLoading.value = false;
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      Toast.errorToast(message: 'somethingWentWrong'.tr);
    } catch (err) {
      isContractLoading.value = false;
      Log.e('err.toString() ==== getContracts === ${err.toString()}');
      Toast.errorToast(message: 'somethingWentWrong'.tr);
    }
  }
}
