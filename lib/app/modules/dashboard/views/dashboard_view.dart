import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/account/views/select_language_view.dart';
import 'package:mozaic/app/modules/ai_split/view/ai_split_generation_view.dart';
import 'package:mozaic/app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/dashboard/widget/extensions.dart';
import 'package:mozaic/app/modules/home/controllers/home_controller.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';
import 'package:mozaic/app/widgets/gradient_progress_bar/src/linear/animated_progress_bar.dart';
import 'package:mozaic/app/widgets/shimmer/home_view_shimmer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_data.dart';
import '../../../data/global_constant.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView>
    with TickerProviderStateMixin {
  final _c = Get.put(DashboardController());
  final bottomNavController = Get.put(BottomNavBarController());
  final _paymentController = Get.put(PaymentTabController());
  final _homeController = Get.put(HomeController());

  late TabController _tabController;

  final authService = Get.find<AuthenticationService>();

  final storage = Get.find<StorageService>();
  final analytics = FirebaseAnalyticsService.instance;

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'DashboardView');
    logEvent();

    if (Platform.isAndroid) {
      Timer(Duration(seconds: 3), () async {
        final isPermanentlyDenied =
            await Permission.notification.isPermanentlyDenied;
        authService.notificationService.isNotificationGranted =
            await Permission.notification.isGranted;

        if (isPermanentlyDenied) {
          authService.notificationService.openPermissionAlert(false);
        } else if (authService.notificationService.isNotificationGranted ==
            false) {
          authService.notificationService
              .requestNotificationPermission((isGranted) {});
        }
      });
      authService.notificationService.forGroundMessage();
      authService.notificationService.firebaseInit(context);
      authService.notificationService.setupInteractMessage(context);
      authService.notificationService.isTokenRefresh();

      authService.notificationService.getDeviceToken().then((value) async {
        Log.d('device token: $value');
        var isDeviceTokenRegistered =
            await storage.readBool(StorageKey.isDeviceTokenRegistered);
        if (isDeviceTokenRegistered == null) {
          storage.writeBool(
              key: StorageKey.isDeviceTokenRegistered, value: false);
          await _c.registerDeviceToken(token: await sendFCMMessage());
        } else if (!isDeviceTokenRegistered) {
          await _c.registerDeviceToken(token: await sendFCMMessage());
        } else {
          Log.d(
              '${StorageKey.isDeviceTokenRegistered} ---- $isDeviceTokenRegistered');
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
          var isDeviceTokenRegistered = false;
          if (!isDeviceTokenRegistered) {
            await _c.registerDeviceToken(token: value);
          }
        }
      }).catchError((err) {
        Log.e('Error while getting token from native channel: $err');
      });
    }

    _tabController = TabController(length: 4, vsync: this, initialIndex: 3);
    // _paymentController.getTransaction(isForContract: false, contractId: '');
    _paymentController.getTransferPaymentData();
    _c.setDoItLater();
  }

  Future<void> logEvent() async {
    print('tenantId :: ${await storage.readString(StorageKey.tenantId)}');
    print('tenantId :: ${await storage.readString(StorageKey.accountId)}');

    await analytics
        .logEvent(eventType: AnalyticsEventType.dashboardView, parameters: {
      'tenantId': authService.user.value.tenantId,
      'timestamp': DateTime.now().toIso8601String(),
      'current_screen': 'DashboardView',
      'screen_class': 'DashboardView',
    });
  }

  Future<String> getAccessToken() async {
    final serviceAccountJson = {
      'type': 'service_account',
      'project_id': 'mozaic-payments',
      'private_key_id': 'f718fd2c1dc66266fc23ebc8f6bb51ddd6b0be40',
      'private_key':
          '-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDW6hRBbC9oNuFS\n8k/SHH4lPiLStVHG0UEI/2UOvZrYkw6QLpxOjgPva18BMCQz49eR+n5BxLM+mmP/\n4zDniFIicl30PQaXXjNrHwttsbtbDjz0eRn6q7BhxEys6HkSOIGztwKzj2i4hekg\n+EP/xH4YWOZgSkyobbZqirOUcD+2rCIiYjLQrGAvXRrTf7QMN+/zusUSyIh5oMDe\npOqxt1fzpqhzjWR1Gqa30qyb6M5z48KyM3DfJqeeWz758Hx14v43U91NspLFEQ3P\n/iVSu72x+mcZo396b4gFNlgEFOGkVDM6P30p7jlsFe1CEz3O0UqgaA2TCllawOvr\nM+Hi3LdpAgMBAAECggEAGm22OHZgnRD0pBHiwXyaAaPyvdUo3YlxlTTs/UNRRbVN\n2uq0c4+QydI7IGcGaLAp3AyBFr7k6Pus9PSAGNThftVwGt8fTqF5ssBiVCbBWrj1\nQ34Z9QLEgb1VTYUYEGbNAmfsx96ImvpyuQh2uj70X7Oc/vXcF/FH97GfVE96clDe\nbPDqyLGQtGhsnx+CuZ98HZleZvwoMm+bsz66VmeSS7VpwJRsp+UvZG9vT+bNmw3d\nRuODq2MXzflXpns7yRmymUqlOqbqCxLhfyXd0VbDNJksqczYQZjzT1s4CsNV2pOo\nDvAoNG3gxaM433p+4ZzEC0232HiMRB7Xd6KywfUmYQKBgQD22Kw6Q5JgFMEN6Dmq\nu7aRFTWowku9JgTTDoGxOQRCzLUnKARMTlvxPiuZwzEpc4nUu1RnBt5WO0aNq73s\ngwxNr87QJTKU722kJ1ABnDkD+XrvDGlSnColaKyDsqS9wg8lvExKpuDxpBkKV7U0\nFe5SEGYd49U/iOHyMcEoUC0pmQKBgQDe4kYgxxfHtNzt0+oTB73VyzMWB5Xj+yR9\nPEp3m2fJL4+VYvDGYPV6YYpuClaSPaqHroie4VXFqu2SA8zb50LLZxaOnSjMj1JQ\nqsXqoArgLSRR1OBXwKLK2H5RYGEakldkfhwjNN5HL2PkI9eEzJmS02dthbnetU2Z\n8k1A+yu+UQKBgQCG0ZxvTgyaMXunbthgKZny75SZEVVwf11PMLMg6jUrjsa6Fh8S\n1hFdV0lU98jYDOSQrafRhWzVyBYmtlBK5uBHZegcwtQ3h/VoHJiT6JEzXIUKHss/\ndU+Hkv32CBH2GhFP2OIKO87L64ZJodG0Gu5JH+/GD3Oe+dH+B7Kpo/CmsQKBgCBi\n+tO6el8fjdbVKzc2scQGMdcqpQIqtSOphhyZLVyTl6aaaOg6oJD26XmR8QBxC32J\nw/pqPd9qNfk4qiTuFsudoC568bm/vbNRDU9JkCsBBD0L1MmLiVw2VyyV96Y3y5Ej\nrg0DmqT3Yul8t81pOYuXQnksrFSLPcp35ffiR3nxAoGAThvvQDr4ebkJMJ1QNxmb\nNRQSCAWRHgLxlyuhls3JXsjktN2vvm2Bw6tTTBxNrlVgtUYZMaLnWIh0iODOmuGx\nprH8RG7Qx6G29l+h8wGZM8dxatfZewmjd2Eyq0vcfQi6JDZAfBzhU+eP1et4sdxS\nTWy4RMiusQmnw5TNH1K21eo=\n-----END PRIVATE KEY-----\n',
      'client_email':
          'firebase-adminsdk-hspig@mozaic-payments.iam.gserviceaccount.com',
      'client_id': '106936551071746615077',
      'auth_uri': 'https://accounts.google.com/o/oauth2/auth',
      'token_uri': 'https://oauth2.googleapis.com/token',
      'auth_provider_x509_cert_url':
          'https://www.googleapis.com/oauth2/v1/certs',
      'client_x509_cert_url':
          'https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-hspig%40mozaic-payments.iam.gserviceaccount.com',
      'universe_domain': 'googleapis.com'
    };

    List<String> scopes = [
      'https://www.googleapis.com/auth/userinfo.email',
      'https://www.googleapis.com/auth/firebase.database',
      'https://www.googleapis.com/auth/firebase.messaging'
    ];

    http.Client client = await auth.clientViaServiceAccount(
      auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
      scopes,
    );

    // Obtain the access token
    auth.AccessCredentials credentials =
        await auth.obtainAccessCredentialsViaServiceAccount(
            auth.ServiceAccountCredentials.fromJson(serviceAccountJson),
            scopes,
            client);

    Log.d('FCM :: getAccessToken :: ${credentials.accessToken.data}');

    // Close the HTTP client
    client.close();

    // Return the access token
    return credentials.accessToken.data;
  }

  Future<String> sendFCMMessage() async {
    final String serverKey = await getAccessToken(); // Your FCM server key
    final String fcmEndpoint =
        'https://fcm.googleapis.com/v1/projects/flutterproject-82c7e/messages:send';
    final currentFCMToken = await FirebaseMessaging.instance.getToken();
    Log.d('FCM :: currentFCMToken :: ${currentFCMToken}');

    return currentFCMToken != null ? currentFCMToken : '';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
                      await _c.getAnalytics();
                      await _c.getUnReadCount();
                      await _c.getRequestContact(1);
                      await _paymentController.getTransferPaymentData();
                      await _paymentController.getPendingPayment().then((e) {
                        _paymentController.pendingPaymentLoading.value = false;
                        _paymentController.update();
                      });
                    }
                  },
                  child: Column(
                    children: [
                      Container(
                        color: Colors.transparent,
                        padding: EdgeInsets.only(
                            left: 20.w, top: 16.h, right: 20.w, bottom: 16.h),
                        width: Get.mediaQuery.size.width,
                        child: SafeArea(
                          bottom: true,
                          child: Obx(
                            () => Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      height: kIsIPad ? 38.h : 28.h,
                                      width: kIsIPad ? 126.w : 116.w,
                                      child: Image.asset(
                                        AppImages.gradientLogo,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5.0),
                                          child: GestureDetector(
                                            onTap: () {
                                              // Get.toNamed('/notification-view')!
                                              //     .then((value) {
                                              //   _c.getUnReadCount();
                                              // });

                                              Get.to(SelectLanguage());
                                            },
                                            child: SizedBox(
                                              height: 40.w,
                                              width: 40.w,
                                              child: Badge(
                                                isLabelVisible: _c.unRead.value
                                                                .unreadCount !=
                                                            null &&
                                                        _c.unRead.value
                                                                .unreadCount !=
                                                            0
                                                    ? true
                                                    : false,
                                                backgroundColor:
                                                    AppColors.fontGradientStart,
                                                alignment: Alignment.topRight,
                                                label: _c.unRead.value
                                                            .unreadCount !=
                                                        null
                                                    ? Text(
                                                        _c.unRead.value
                                                            .unreadCount
                                                            .toString(),
                                                        style: interTextStyle
                                                            .copyWith(
                                                                color: Colors
                                                                    .black,
                                                                fontSize:
                                                                    12.sp),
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
                                        SizedBox(width: 12.0),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 5.0),
                                          child: GestureDetector(
                                            onTap: () {
                                              Get.toNamed('/account');
                                            },
                                            child: SizedBox(
                                              height: 26.h,
                                              width: 26.w,
                                              child: SvgPicture.asset(
                                                AppImages.userGrey,
                                                width: 12.0,
                                                height: 6.0,
                                                colorFilter: ColorFilter.mode(
                                                    AppColors
                                                        .secondaryTextColor,
                                                    BlendMode.srcIn),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _c.isLoading.value
                          ? const HomeViewShimmer()
                          : Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                physics: BouncingScrollPhysics(),
                                child: Column(
                                  children: [
                                    Container(
                                      color: Colors.transparent,
                                      padding: EdgeInsets.only(
                                        left: 20.w,
                                        right: 20.w,
                                      ),
                                      // height: 45.h,
                                      width: kWidth,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            DateFormat('EEEE, MMMM dd')
                                                .format(DateTime.now()),
                                            style: interTextStyle.copyWith(
                                                color: AppColors
                                                    .secondaryTextColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                height: 1.3),
                                          ),
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: greetings() + ', ',
                                                  style:
                                                      interTextStyle.copyWith(
                                                          fontSize: 18.sp,
                                                          color: AppColors
                                                              .textWhiteColor,
                                                          fontWeight:
                                                              FontWeight.w600),
                                                ),
                                                TextSpan(
                                                  text: authService.user.value
                                                              .entityType ==
                                                          'organization'
                                                      ? '${authService.user.value.representativeFirstname ?? ''} ${authService.user.value.representativeLastName ?? ''}'
                                                      : authService.user.value
                                                                  .firstName !=
                                                              null
                                                          ? '${authService.user.value.firstName ?? ''} ${authService.user.value.lastName ?? ''}'
                                                          : 'N/A'
                                                              '',
                                                  style:
                                                      interTextStyle.copyWith(
                                                          fontSize: 18.sp,
                                                          color: AppColors
                                                              .lightPurpleColor,
                                                          fontWeight:
                                                              FontWeight.w600),
                                                ),
                                              ],
                                            ),
                                            textScaler:
                                                const TextScaler.linear(1.1),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Container(
                                      color: Colors.transparent,
                                      // padding: EdgeInsets.only(bottom: 20.h),
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            height: 20.0,
                                          ),
                                          currentBalanceBox(
                                              onTap: () async {
                                                bottomNavController
                                                    .superTooltipController
                                                    .hideTooltip();
                                                if (authService
                                                            .user
                                                            .value
                                                            .payoutSteps
                                                            .tasks[0]
                                                            .isInProgress ==
                                                        false &&
                                                    authService
                                                            .user
                                                            .value
                                                            .payoutSteps
                                                            .tasks[0]
                                                            .status ==
                                                        false) {
                                                  showVerifyBottomSheet();
                                                } else {
                                                  if (_c.isIdentityVerified() ==
                                                      false) {
                                                    showVerifyBottomSheet();
                                                  } else {
                                                    if (authService
                                                            .user
                                                            .value
                                                            .payoutSteps
                                                            .tasks[1]
                                                            .status ==
                                                        false) {
                                                      Get.toNamed(
                                                          Routes
                                                              .ADD_PAYMENT_METHOD_VIEW,
                                                          arguments: [true]);
                                                    } else {
                                                      Get.toNamed(Routes
                                                          .TRANSFER_FUNDS);
                                                      // LoadingOverlay.of().show();
                                                      // bool getPermission = await authService.getPermission(true);
                                                      // LoadingOverlay.of().hide();
                                                      // if (getPermission == true) {
                                                      //   Get.toNamed(Routes.TRANSFER_FUNDS);
                                                      // } else {
                                                      //   Get.toNamed('/payment-waiting-list-view');
                                                      // }
                                                    }
                                                  }
                                                }
                                              },
                                              title: 'availableBalance'.tr,
                                              availableBalance: authService
                                                      .user
                                                      .value
                                                      .balance!
                                                      .available ??
                                                  0.00,
                                              pendingBalance: authService
                                                      .user
                                                      .value
                                                      .balance!
                                                      .pendingBalances ??
                                                  0.00,
                                              processingBalance: authService
                                                      .user
                                                      .value
                                                      .balance!
                                                      .processingBalance ??
                                                  0.00,
                                              superTooltipController:
                                                  bottomNavController
                                                      .superTooltipController),
                                          // UserOnBoarding
                                          // Obx(
                                          //   () =>
                                          // _c.isUserOnBoarded.isFalse
                                          //     ?
                                          _c.isUserOnBoarded.isFalse &&
                                                  _c.isHidePaymentView.isFalse
                                              ? _c.doItLater.isFalse
                                                  ? Column(
                                                      children: [
                                                        SizedBox(height: 16.h),
                                                        SizedBox(
                                                          width: kWidth - 40.w,
                                                          child: Text(
                                                            'completeToActivatePayments'
                                                                .tr,
                                                            style:
                                                                interTextStyle
                                                                    .copyWith(
                                                              fontSize: 18.0.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: AppColors
                                                                  .whiteColor,
                                                              height: 1.35,
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  top: 20.h,
                                                                  bottom: 20.h),
                                                          child: Column(
                                                            children: [
                                                              AnimatedProgressBar(
                                                                duration:
                                                                    const Duration(
                                                                        milliseconds:
                                                                            200),
                                                                curve: Curves
                                                                    .easeInOut,
                                                                value: 1 /
                                                                    _c
                                                                        .getTotalSteps() *
                                                                    _c.getPaymentCompletedCount(
                                                                        needTimer:
                                                                            true),
                                                                width: kWidth -
                                                                    40.w,
                                                                height: 9.0.h,
                                                                backgroundColor:
                                                                    Color(
                                                                        0xFF364670),
                                                                color: Color(
                                                                    0xFF5DFE98),
                                                                radius: 10.0.w,
                                                              ),
                                                              Obx(
                                                                () => Container(
                                                                  margin: EdgeInsets
                                                                      .only(
                                                                          right:
                                                                              20,
                                                                          top:
                                                                              5),
                                                                  child: Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child: Text(
                                                                      _c.getPaymentCompletedCount(needTimer: true).toString() +
                                                                          ' ' +
                                                                          'of'
                                                                              .tr +
                                                                          ' ' +
                                                                          _c
                                                                              .getTotalSteps()
                                                                              .toString() +
                                                                          ' ' +
                                                                          'complete'
                                                                              .tr,
                                                                      style: interTextStyle
                                                                          .copyWith(
                                                                        fontSize:
                                                                            14.0.sp,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                        color: AppColors
                                                                            .secondaryTextColor,
                                                                        decorationColor:
                                                                            AppColors.secondaryTextColor,
                                                                        height:
                                                                            1.45,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                        _c.isVerificationCompleted
                                                                .isTrue
                                                            ? Container(
                                                                child: Stack(
                                                                  children: [
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          left:
                                                                              20,
                                                                          right:
                                                                              20),
                                                                      child: Image.asset(
                                                                          AppImages
                                                                              .verificacionBackground),
                                                                    ),
                                                                    Container(
                                                                      height:
                                                                          280.h,
                                                                      child:
                                                                          Center(
                                                                        child:
                                                                            Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          children: [
                                                                            Image.asset(
                                                                              AppImages.verificacionImage,
                                                                              height: 150.h,
                                                                              width: 260.w,
                                                                            ),
                                                                            Padding(
                                                                              padding: const EdgeInsets.only(top: 15),
                                                                              child: Text(
                                                                                'setupComplete'.tr,
                                                                                style: interTextStyle.copyWith(
                                                                                  fontWeight: FontWeight.w600,
                                                                                  fontSize: 14.sp,
                                                                                  color: AppColors.whiteColor,
                                                                                  height: 1.4,
                                                                                ),
                                                                              ),
                                                                            )
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                              )
                                                            : ListView.builder(
                                                                itemCount:
                                                                    authService
                                                                        .user
                                                                        .value
                                                                        .payoutSteps
                                                                        .tasks
                                                                        .length,
                                                                shrinkWrap:
                                                                    true,
                                                                physics:
                                                                    const NeverScrollableScrollPhysics(),
                                                                itemBuilder:
                                                                    (BuildContext
                                                                            context,
                                                                        int index) {
                                                                  return identitySteps(
                                                                      '${index + 1}',
                                                                      getFirstPayoutStepsTitle(authService
                                                                          .user
                                                                          .value
                                                                          .payoutSteps
                                                                          .tasks[
                                                                              index]
                                                                          .title
                                                                          .toString()),
                                                                      _c.isCompleted(
                                                                          index),
                                                                      onTap:
                                                                          () =>
                                                                              {
                                                                                _c.getVerificationCompleted(index)
                                                                              },
                                                                      isInProgress:
                                                                          _c.isInProgress(
                                                                              index),
                                                                      disabled:
                                                                          _c.needToDisableStep(
                                                                              index));
                                                                },
                                                              ),
                                                        SizedBox(height: 10.h),
                                                        /////
                                                        _c.isHidePaymentView
                                                                .isFalse
                                                            ? _c.doItLater
                                                                        .isFalse &&
                                                                    _c.isVerificationCompleted
                                                                        .isFalse
                                                                ? GestureDetector(
                                                                    onTap: () {
                                                                      _c.doItLater
                                                                              .value =
                                                                          true;
                                                                      Log.d(
                                                                          'doItLater :: TAP ${_c.doItLater.value}');
                                                                      storage.writeBool(
                                                                          key: StorageKey
                                                                              .doItLater,
                                                                          value:
                                                                              true);
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      height:
                                                                          48.h,
                                                                      width: kWidth -
                                                                          40.0.w,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(50),
                                                                        border:
                                                                            Border.all(
                                                                          color:
                                                                              Colors.white,
                                                                          width:
                                                                              1.0,
                                                                        ),
                                                                      ),
                                                                      child:
                                                                          Center(
                                                                        child:
                                                                            Text(
                                                                          'doItLater'
                                                                              .tr,
                                                                          style:
                                                                              interTextStyle.copyWith(
                                                                            fontSize:
                                                                                16.sp,
                                                                            color:
                                                                                AppColors.appWhiteColor,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  )
                                                                : SizedBox()
                                                            : SizedBox(),
                                                        /////
                                                        SizedBox(height: 32.h),
                                                        //////
                                                      ],
                                                    )
                                                  : SizedBox()
                                              : SizedBox(),
                                          // : SizedBox(),
                                          // ),
                                          Container(
                                            margin: EdgeInsets.only(
                                                left: 8.w,
                                                right: 8.w,
                                                top: 12.h),
                                            padding: EdgeInsets.only(top: 10.h),
                                            height: kHeight * 0.45,
                                            child: Column(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    bottom: 16.h,
                                                    left: 12.w,
                                                    right: 12.w,
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceAround,
                                                    children: [
                                                      Obx(() => moneyInOutBox(
                                                          statusIcon:
                                                              Icons.trending_up,
                                                          status:
                                                              'youReceived'.tr,
                                                          amount: _c
                                                              .getMoneyInOut(),
                                                          percentage: '42.9%',
                                                          statusColor:
                                                              const Color(
                                                                  0xFF6154FD),
                                                          payment: _c
                                                              .getMoneyInOutAmount())),
                                                      Obx(() => moneyInOutBox(
                                                          statusIcon: Icons
                                                              .trending_down,
                                                          status: 'youSent'.tr,
                                                          amount:
                                                              _c.getMoneyInOut(
                                                                  isMoneyIn:
                                                                      false),
                                                          percentage: '13.9%',
                                                          statusColor:
                                                              const Color(
                                                                  0xFF00E1FF),
                                                          payment: _c
                                                              .getMoneyInOutAmount(
                                                                  isMoneyIn:
                                                                      false))),
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                      left: 24.w,
                                                      right: 24.w,
                                                      bottom: 8.h),
                                                  child: graphTab(
                                                    controller: _tabController,
                                                    tabs: [
                                                      Tab(text: '1W'.tr),
                                                      Tab(text: '4W'.tr),
                                                      Tab(text: '3M'.tr),
                                                      Tab(text: '12M'.tr),
                                                    ],
                                                    onTap: (val) async {
                                                      if (_c.tabBarIndex
                                                              .value !=
                                                          val) {
                                                        _c.onTabBarChanged(val);
                                                      }
                                                    },
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFF1D2335),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12.w),
                                                    ),
                                                    width: kWidth,
                                                    margin: EdgeInsets.only(
                                                      top: 12.h,
                                                      bottom: 4.w,
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12.0),
                                                    child: Stack(
                                                      children: [
                                                        ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12.w),
                                                            child: _c
                                                                    .isChartLoading
                                                                    .isTrue
                                                                ? Center(
                                                                    child: SizedBox(
                                                                        height: 35
                                                                            .w,
                                                                        width: 35
                                                                            .w,
                                                                        child:
                                                                            const CircularProgressIndicator()))
                                                                : renderBarChart()),
                                                        Positioned(
                                                            child: Container(
                                                                color: Colors
                                                                    .transparent,
                                                                child: renderLineChart(
                                                                    dayGraphData)))
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    // Recent Transactions
                                    Container(
                                      color: Colors.transparent,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                            left: 20.w,
                                            right: 20.w,
                                            bottom: 0.h),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'recentTransactions'.tr,
                                              style: interTextStyle.copyWith(
                                                fontSize: 18.0.sp,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                            _paymentController
                                                        .recentTransactionList
                                                        .length >
                                                    3
                                                ? TextButton(
                                                    onPressed: () {
                                                      Get.toNamed(
                                                          '/transaction-history-view');
                                                    },
                                                    child: Text(
                                                      'viewAll'.tr,
                                                      style: interTextStyle
                                                          .copyWith(
                                                        fontSize: 14.0.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            Color(0xFFC3B8FA),
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                        decorationColor:
                                                            Color(0xFFC3B8FA),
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
                                          padding: EdgeInsets.only(
                                              left: 20.w,
                                              right: 20.w,
                                              bottom: 10.h),
                                          child: _paymentController
                                                  .recentTransactionList.isEmpty
                                              ? SizedBox(
                                                  height: 100.h,
                                                  child: Center(
                                                    child: Text(
                                                      'noTransactionFound'.tr,
                                                      style: interTextStyle
                                                          .copyWith(
                                                        color: Colors.white,
                                                        fontSize: 16.0.sp,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ))
                                              : // Projects / Splits / Simple Contract
                                              Container(
                                                  color: Colors.transparent,
                                                  child: ListView.builder(
                                                    itemCount: _paymentController
                                                                .recentTransactionList
                                                                .length >
                                                            3
                                                        ? 3
                                                        : _paymentController
                                                            .recentTransactionList
                                                            .length,
                                                    padding: EdgeInsets.zero,
                                                    shrinkWrap: true,
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) {
                                                      TransactionDetail
                                                          userTransaction =
                                                          _paymentController
                                                                  .recentTransactionList[
                                                              index];
                                                      return transactionBox(
                                                        image:
                                                            getTransactionProfile(
                                                                userTransaction),
                                                        userName: userTransaction
                                                                    .direction ==
                                                                'transfer'
                                                            ? 'balanceTransfer'
                                                                .tr
                                                            : userTransaction
                                                                            .direction ==
                                                                        'payout' &&
                                                                    userTransaction
                                                                            .status ==
                                                                        'PayoutFailed'
                                                                ? getCardNumForTransaction(
                                                                    userTransaction)
                                                                : userTransaction
                                                                            .object ==
                                                                        'payment-transfer'
                                                                    ? getCardNumForTransaction(
                                                                        userTransaction)
                                                                    : getUserNameForTransaction(
                                                                        userTransaction),
                                                        transactionType:
                                                            checkTransactionType(
                                                                userTransaction),
                                                        quantity: userTransaction
                                                            .amount!
                                                            .formattedQuantity!,
                                                        transactionDate:
                                                            userTransaction
                                                                .transactionDate!,
                                                        status: userTransaction
                                                            .paymentDisplayStatus!,
                                                        memo: userTransaction
                                                                .memo ??
                                                            '',
                                                        isTransferred: userTransaction
                                                                    .direction ==
                                                                'transfer'
                                                            ? true
                                                            : userTransaction
                                                                            .direction ==
                                                                        'payout' &&
                                                                    userTransaction
                                                                            .status ==
                                                                        'PayoutFailed'
                                                                ? true
                                                                : userTransaction
                                                                            .object ==
                                                                        'payment-transfer'
                                                                    ? true
                                                                    : false,
                                                        onTap: () {
                                                          _homeController
                                                              .setSelectedTransactionIndex(
                                                                  index);
                                                          Get.toNamed(
                                                            Routes
                                                                .TRANSACTION_DETAIL_VIEW,
                                                            arguments: [
                                                              userTransaction
                                                            ],
                                                          );
                                                        },
                                                      );
                                                    },
                                                  ),
                                                )),
                                    ),

                                    SizedBox(height: 10.h),
                                    Container(
                                      color: Colors.transparent,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          left: 20.w,
                                          right: 20.w,
                                        ),
                                        child: Align(
                                          alignment: Alignment.topLeft,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                'projects'.tr,
                                                style: interTextStyle.copyWith(
                                                  fontSize: 18.sp,
                                                  height: 1.4,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.textWhiteColor,
                                                ),
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: Color(0xFF1e2333),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0),
                                                ),
                                                child: Row(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        _c.isGridView.value =
                                                            true;
                                                      },
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.all(6.0),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: _c.isGridView
                                                                  .value
                                                              ? Color(
                                                                  0xFF292e3e)
                                                              : Color(
                                                                  0xFF1e2333),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      6.0),
                                                        ),
                                                        child: SizedBox(
                                                          height: 24.w,
                                                          width: 24.w,
                                                          child: Image.asset(
                                                            color: _c.isGridView
                                                                    .value
                                                                ? Color(
                                                                    0xFFFFFFFF)
                                                                : Color(
                                                                    0xFF747C91),
                                                            AppImages.slidView,
                                                            fit: BoxFit.fill,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 4.w),
                                                    GestureDetector(
                                                      onTap: () {
                                                        _c.isGridView.value =
                                                            false;
                                                      },
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.all(6.0),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: !_c.isGridView
                                                                  .value
                                                              ? Color(
                                                                  0xFF292e3e)
                                                              : Color(
                                                                  0xFF1e2333),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      6.0),
                                                        ),
                                                        child: SizedBox(
                                                          height: 24.w,
                                                          width: 24.w,
                                                          child: Image.asset(
                                                            color: !_c
                                                                    .isGridView
                                                                    .value
                                                                ? Color(
                                                                    0xFFFFFFFF)
                                                                : Color(
                                                                    0xFF747C91),
                                                            AppImages
                                                                .UnionViewImg,
                                                            fit: BoxFit.fill,
                                                          ),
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
                                    ),

                                    Container(
                                      color: Colors.transparent,
                                      child: _c.isContractLoading.isTrue
                                          ? SizedBox(
                                              height: 200.h,
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            )
                                          : _c.contractListHelper.isEmpty
                                              ? SizedBox(
                                                  height: 100.h,
                                                  child: Center(
                                                      child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        'noProject'.tr,
                                                        style: interTextStyle
                                                            .copyWith(
                                                                color: AppColors
                                                                    .whiteColor,
                                                                fontSize: 16.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                height: 1.5),
                                                      ),
                                                      Text(
                                                        'thereAreNoProjectsHereYet'
                                                            .tr,
                                                        style: interTextStyle
                                                            .copyWith(
                                                                color: AppColors
                                                                    .secondaryTextColor,
                                                                fontSize: 14.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                height: 1.4),
                                                      ),
                                                      SizedBox(height: 8.h)
                                                    ],
                                                  )),
                                                )
                                              : !_c.isGridView.value
                                                  ? Container(
                                                      color: Colors.transparent,
                                                      child: ListView.separated(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        itemCount: _c
                                                            .contractListHelper
                                                            .length,
                                                        shrinkWrap: true,
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemBuilder:
                                                            (context, index) {
                                                          SimpleContractHelper
                                                              contract =
                                                              _c.contractListHelper[
                                                                  index];
                                                          return splitsCards(
                                                            imageUrl: contract
                                                                .imageUrl,
                                                            title:
                                                                contract.title!,
                                                            isActive: contract
                                                                .isActive.value,
                                                            index: index,
                                                            splitList: contract
                                                                .splitList,
                                                            recoupmentList:
                                                                contract
                                                                    .recoupables,
                                                            earning: contract
                                                                .earnings,
                                                            paymentDate: contract
                                                                            .lastPaymentDate !=
                                                                        null &&
                                                                    contract.lastPaymentDate !=
                                                                        ''
                                                                ? '${DateFormat('yyyy-MM-ddTHH:mm:ss').parse(contract.lastPaymentDate!, true).format('MMMM dd, yyyy')}'
                                                                : 'N/A',
                                                            collabIds: contract
                                                                .collabIds,
                                                            initiativeUser:
                                                                contract
                                                                    .incomes,
                                                            primaryUser: contract
                                                                        .contractOwner ==
                                                                    null
                                                                ? 'N/A'
                                                                : '${contract.contractOwner?.firstName} ${contract.contractOwner?.lastName}',
                                                          );
                                                        },
                                                        separatorBuilder:
                                                            (context, index) {
                                                          return separatorLineForList();
                                                        },
                                                      ),
                                                    )
                                                  : Container(
                                                      margin: EdgeInsets.only(
                                                          top: 24.h),
                                                      color: Colors.transparent,
                                                      child: ListView.separated(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        itemCount: _c
                                                            .contractListHelper
                                                            .length,
                                                        shrinkWrap: true,
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemBuilder:
                                                            (context, index) {
                                                          SimpleContractHelper
                                                              contract =
                                                              _c.contractListHelper[
                                                                  index];
                                                          return gridCards(
                                                            imageUrl: contract
                                                                .imageUrl,
                                                            title:
                                                                contract.title!,
                                                            isActive: contract
                                                                .isActive.value,
                                                            index: index,
                                                            startDate: contract
                                                                        .incomes!
                                                                        .length >
                                                                    0
                                                                ? contract.incomes![0].scope!.startAt !=
                                                                            null &&
                                                                        contract.incomes![0].scope!.startAt !=
                                                                            ''
                                                                    ? '${DateFormat('yyyy-MM-ddTHH:mm:ss').parse(contract.incomes![0].scope!.startAt!, true).format('MMMM dd, yyyy')}'
                                                                    : ''
                                                                : '',
                                                            endDate: contract
                                                                        .incomes!
                                                                        .length >
                                                                    0
                                                                ? contract.incomes![0].scope!.endAt !=
                                                                            null &&
                                                                        contract.incomes![0].scope!.endAt !=
                                                                            ''
                                                                    ? '${DateFormat('yyyy-MM-ddTHH:mm:ss').parse(contract.incomes![0].scope!.endAt!, true).format('MMMM dd, yyyy')}'
                                                                    : 'Present'
                                                                : '',
                                                            splitList: contract
                                                                .splitList,
                                                            recoupmentList:
                                                                contract
                                                                    .recoupables,
                                                            earning: contract
                                                                .earnings,
                                                            paymentDate: contract
                                                                            .lastPaymentDate !=
                                                                        null &&
                                                                    contract.lastPaymentDate !=
                                                                        ''
                                                                ? '${DateFormat('yyyy-MM-ddTHH:mm:ss').parse(contract.lastPaymentDate!, true).format('MMMM dd, yyyy')}'
                                                                : 'N/A',
                                                            primaryUser: contract
                                                                        .contractOwner ==
                                                                    null
                                                                ? 'N/A'
                                                                : '${contract.contractOwner?.firstName} ${contract.contractOwner?.lastName}',
                                                            collabIds: contract
                                                                .collabIds,
                                                            initiativeUser:
                                                                contract
                                                                    .incomes,
                                                          );
                                                        },
                                                        separatorBuilder:
                                                            (context, index) {
                                                          return separatorLineForList();
                                                        },
                                                      ),
                                                    ),
                                    ),

                                    SizedBox(height: 20.h),
                                  ],
                                ),
                              ),
                            ),
                    ],
                  ),
                )),
          ),
          Obx(() => bottomNavController.hideNavBar.isFalse
              ? bottomNavLine()
              : const SizedBox())
        ],
      ),
    );
  }

  Widget renderBarChart() {
    final List<BarChartGroupData>? items = _c.getGroupChartData();
    final List<String> tooltipText = _c.getTooltipText();

    return Container(
      padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
      height: kHeight * 0.299,
      width: kWidth,
      child: BarChart(
        BarChartData(
          maxY: _c.getMaxAmount(),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: Colors.transparent,
              getTooltipItem: (
                BarChartGroupData group,
                int groupIndex,
                BarChartRodData rod,
                int rodIndex,
              ) {
                return BarTooltipItem(
                  tooltipText[groupIndex],
                  interTextStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                getTitlesWidget: (value, meta) {
                  if (value == meta.max) {
                    return const SizedBox.shrink();
                  }
                  var _formattedNumber = NumberFormat.compactCurrency(
                    decimalDigits: 0,
                    symbol: '',
                  ).format(value);
                  return Text(
                    _formattedNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(color: Color(0xFF3b425a), width: 1.0),
              top: BorderSide.none,
              left: BorderSide.none,
              right: BorderSide.none,
            ),
          ),
          barGroups: items,
          gridData: FlGridData(
            show: true,
            drawHorizontalLine: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Color(0xFF46506D),
              strokeWidth: 1.0,
              dashArray: [8, 4],
            ),
          ),
        ),
      ),
    );
  }

  final int _leftLabelsCount = 6;
  double _minX = 0;
  double _maxX = 0;
  double _minY = 0;
  double _maxY = 0;
  double _leftTitlesInterval = 0;
  List<FlSpot> _moneyInValues = const [];
  List<FlSpot> _moneyOutValues = const [];
  List<FlSpot> _zerosValues = const [];

  Widget renderLineChart(List<ChartData> data) {
    final result = _c.getLineChartData(_c.getMaxAmount());

    Log.d('renderLineChart() result ==== $result');

    _moneyInValues = result[0];
    _moneyOutValues = result[1];
    _zerosValues = result[2];

    _minX = _moneyInValues.length == 0 ? 0 : _moneyInValues.first.x;
    _maxX = _moneyInValues.length == 0 ? 10 : _moneyInValues.last.x;
    _minY = 0;
    _maxY = _c.getMaxAmount();
    _leftTitlesInterval =
        ((_maxY - _minY) / (_leftLabelsCount - 1)).floorToDouble();

    final List<String> tooltipText = _c.getTooltipText();
    double rightPadding = _c.getRightPadding();
    double leftPadding = _c.getLeftPadding();

    return Container(
        padding: EdgeInsets.only(
            top: 10.0, left: leftPadding, right: rightPadding, bottom: 10.0),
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
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            minY: 0,
            maxY: _maxY + (_maxY * 0.25),
            lineBarsData: [
              LineChartBarData(
                color: Colors.transparent,
                spots: _moneyInValues,
                isCurved: true,
                barWidth: 2.w,
                isStrokeCapRound: false,
                dotData: const FlDotData(
                  show: false,
                ),
                belowBarData:
                    BarAreaData(show: true, color: Colors.transparent),
                preventCurveOverShooting: true,
              ),
              LineChartBarData(
                color: Colors.transparent,
                spots: _moneyOutValues,
                isCurved: true,
                barWidth: 3.w,
                isStrokeCapRound: false,
                dotData: const FlDotData(
                  show: false,
                ),
                belowBarData:
                    BarAreaData(show: true, color: Colors.transparent),
                preventCurveOverShooting: true,
              ),
              LineChartBarData(
                color: Colors.transparent,
                spots: _zerosValues,
                isCurved: true,
                barWidth: 4.w,
                isStrokeCapRound: false,
                dotData: const FlDotData(
                  show: false,
                ),
                belowBarData: BarAreaData(show: false),
                preventCurveOverShooting: true,
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                  fitInsideVertically: true,
                  tooltipHorizontalOffset:
                      (_c.tabBarIndex.value == 1 || _c.tabBarIndex.value == 2)
                          ? 0.0
                          : _c.selectedDataPointIndex.value == 0
                              ? 15.0
                              : _c.selectedDataPointIndex.value ==
                                      _c.totalIns.length - 1
                                  ? -38.0
                                  : 0.0,
                  tooltipMargin: 0.0,
                  maxContentWidth: 160.0,
                  tooltipPadding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  tooltipBgColor: Colors.transparent,
                  getTooltipItems: (List<LineBarSpot> touchedSpots) {
                    return touchedSpots.map((LineBarSpot touchedSpot) {
                      return LineTooltipItem(
                          touchedSpot.barIndex == 0
                              ? tooltipText[touchedSpot.spotIndex]
                              : touchedSpot.barIndex == 2
                                  ? (_c.totalIns[touchedSpot.spotIndex] <=
                                              0.0 &&
                                          _c.totalOuts[touchedSpot.spotIndex] <=
                                              0.0
                                      ? ''
                                      : '')
                                  : '',
                          textAlign: touchedSpot.spotIndex == 0
                              ? TextAlign.left
                              : touchedSpot.spotIndex == tooltipText.length - 1
                                  ? TextAlign.right
                                  : TextAlign.center,
                          TextStyle(
                              color: Colors
                                  .white, //touchedSpot.barIndex == 0 ? Color(0xFF6154FD) : Color(0xFF00E1FF),
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp));
                    }).toList();
                  }),
              getTouchedSpotIndicator:
                  (LineChartBarData barData, List<int> spotIndexes) {
                return spotIndexes.map((spotIndex) {
                  return TouchedSpotIndicatorData(
                    barData.barWidth > 3.w
                        ? FlLine(
                            color: Colors.transparent,
                            strokeWidth: kIsIPad ? 3.w : 2.w,
                            dashArray: [5, 5],
                          )
                        : barData.barWidth > 2.w
                            ? FlLine(
                                color: const Color(0xFF95D4FF),
                                strokeWidth: kIsIPad ? 3.w : 2.w,
                                dashArray: [5, 5],
                              )
                            : FlLine(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFFFFFFFF).withOpacity(0.01),
                                    const Color(0xFFFFFFFF).withOpacity(0.15),
                                  ],
                                  stops: const [0.4, 1.0],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                strokeWidth: _c.getTooltipGradientWidth(),
                              ),
                    FlDotData(
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 0.w,
                          color: barData.color!,
                          strokeWidth: 0.w,
                          strokeColor: Colors.transparent,
                        );
                      },
                    ),
                  );
                }).toList();
              },
              touchCallback:
                  (FlTouchEvent event, LineTouchResponse? lineTouch) {
                if (!event.isInterestedForInteractions) {
                  _c.selectedDataPointIndex.value = -1;
                }
                if (!event.isInterestedForInteractions ||
                    lineTouch == null ||
                    lineTouch.lineBarSpots == null) {
                  return;
                }
                final value = lineTouch.lineBarSpots![0].x;
                if (_c.selectedDataPointIndex.value != value.toInt()) {
                  HapticFeedback.mediumImpact();
                }
                _c.selectedDataPointIndex.value = value.toInt();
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
        interval: _c.getMaxAmount() / 5,
      ),
    );
  }

  AxisTitles _bottomTitles() {
    double prevValue = -1.0;
    return AxisTitles(
      // axisNameSize: 20,
      sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            Widget text;
            if (prevValue > 0.0 &&
                (value - prevValue) == 1.0 &&
                meta.appliedInterval > 1.0) {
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
                final DateTime date = DateTime.now().subtract(
                    Duration(days: DateTime.now().weekday - value.toInt() - 1));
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
                  DateTime startDate = DateFormat('d/M/y')
                      .parse(_c.selectedStartDate.value, true)
                      .add(Duration(days: value.toInt()));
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
    return 1.0;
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

  showVerifyBottomSheet() {
    return Get.bottomSheet(
      isScrollControlled: true,
      barrierColor: Color(0xFF4A567B).withOpacity(0.4),
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          height: kHeight * 0.40,
          decoration: BoxDecoration(
            color: Color(0xFF1D2335),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 14.0.h),
                Container(
                  height: 5.0.h,
                  width: 40.0.w,
                  decoration: BoxDecoration(
                    color: Color(0xFFD0D5DD).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                Padding(
                    padding:
                        const EdgeInsets.only(top: 16.0, left: 16, right: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('verifyYourID'.tr,
                            textAlign: TextAlign.center,
                            style: interTextStyle.copyWith(
                              color: AppColors.textWhiteColor,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w600,
                            )),
                        SizedBox.shrink(),
                        GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 24.0,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )),
                SizedBox(height: kHeight * 0.05),
                Center(
                  child: Container(
                    width: 100, // Set the size for the circle
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF991EFF), // Blue color
                          Color(0xFF42E9FF), // Purple color
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(
                          20.0), // Adjust padding as needed
                      child: SvgPicture.asset(
                        AppImages.copyIdVerification,
                        // color: Colors.white, // Color for the SVG
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 30),
                  child: Text(
                    'verifyYourIdToWithdrawFunds'.tr,
                    textAlign: TextAlign.center,
                    style: interTextStyle.copyWith(
                      color: AppColors.textWhiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 20.0.w),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      if (authService.user.value.payoutSteps.tasks[0]
                                  .isInProgress ==
                              false &&
                          authService.user.value.payoutSteps.tasks[0].status ==
                              false) {
                        Get.toNamed(Routes.IDENTIFICATION_VIEW);
                      } else {
                        if (_c.isIdentityVerified() == false) {
                          final selectedType =
                              authService.user.value.entityType ?? 'individual';
                          final selectedIcon = selectedType == 'individual'
                              ? AppImages.userRound
                              : AppImages.building;
                          Get.toNamed(Routes.IDENTIFICATION_VIEW, arguments: [
                            'firstPayout',
                            4,
                            selectedType,
                            selectedIcon
                          ]);
                        } else {
                          if (authService
                                  .user.value.payoutSteps.tasks[1].status ==
                              false) {
                            Get.toNamed(Routes.ADD_PAYMENT_METHOD_VIEW,
                                arguments: [true]);
                          } else {
                            Get.toNamed('/payment-method-view');
                          }
                        }
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: AppColors.buttonColor,
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: Text(
                          'beginIdVerification'.tr,
                          style: interTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16.0.sp,
                            // height: 1.5
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.0.w),
              ],
            ),
          ),
        ),
      ),
    );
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
