import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/modules/force_upgrade/force_upgrade_view.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/navigation/navigation_observer.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';

import '/app/routes/app_pages.dart';
import '/flavors/build_config.dart';
import '/flavors/env_config.dart';
import 'app/data/app_colors.dart';
import 'app/data/global_constant.dart';
import 'app/data/storage_key.dart';
import 'app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'app/services/deeplink/deep_link_service.dart';
import 'app/services/storage_services/storage_services.dart';
import 'app/services/translation/app_translation.dart';
import 'app/services/translation/translation_service.dart';
import 'app/widgets/no_network_connection.dart';
import 'app/widgets/scroll_behaviour.dart';

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final EnvConfig _envConfig = BuildConfig.instance.config;
  final translationService = Get.find<TranslationService>();
  final authService = Get.find<AuthenticationService>();
  final _deepLinkService = DeepLinkService();
  final analytics = FirebaseAnalyticsService.instance;

  Timer? _timer;
  static DateTime? _sessionStartTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initializeDateFormatting();

    if (Platform.isAndroid) {
      final appLinks = AppLinks();

      appLinks.uriLinkStream.listen((uri) {
        _handleNavigation(uri);
      });
    } else if (Platform.isIOS) {
      WidgetsBinding.instance.addPostFrameCallback(
        (timeStamp) async {
          await _deepLinkService.initDeepLink();

          _deepLinkService.deepLinkStream.listen(
            (event) {
              _handleNavigation(Uri.parse(event));
            },
          );
        },
      );
    }
  }

  /// Calls the /api/version endpoint with client type and version, then logs the response.
  Future<void> _checkVersion() async {
    try {
      // Get installed version from package_info_plus
      final info = await PackageInfo.fromPlatform();
      final installedVersion = info.version; // e.g. "0.0.1"

      // Call the new getVersion method in ApiServices
      final apiServices = Get.find<ApiServices>();
      final response = await apiServices.getVersion(installedVersion);

      if (response != null && response.statusCode == 200) {
        // The logs from the method itself will show the response data
        // and the x-upgrade-status header.
        // If you want to do additional logic, you can handle it here.
        log('Successfully fetched version info.');

        // 1) Read x-upgrade-status from headers
        final upgradeStatus =
            response.headers.value('x-upgrade-status') ?? 'none';
        log('x-upgrade-status: $upgradeStatus');

        // 2) If "required", navigate to ForceUpgradeView
        if (upgradeStatus == 'required') {
          // If you want to be sure we don't push it multiple times, check current route
          if (Get.currentRoute != '/ForceUpgradeView') {
            Get.offAll(() => const ForceUpgradeView());
          }
        } else if (upgradeStatus == 'recommended') {
          // Optional: show a soft upgrade prompt e.g. a dialog or banner
          _showRecommendedUpgradeDialog();
        } else {
          // "none" means no upgrade required
        }
      } else {
        log('Failed to fetch version info or got a non-200 response.');
      }
    } catch (e) {
      log('Error calling version endpoint: $e');
    }
  }

  void _showRecommendedUpgradeDialog() {
    Get.defaultDialog(
      title: 'upgradeAvailable'.tr,
      middleText: 'updateSoon'.tr,
      textConfirm: 'upgrade'.tr,
      textCancel: 'later'.tr,
      onConfirm: () {
        // Launch your store link
        // ...
        Get.back();
      },
      onCancel: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: MediaQuery.of(context).size.shortestSide >= 600
          ? const Size(650, 1200)
          : const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return FGBGNotifier(
          onEvent: (event) async {
            if (event.name == 'background') {
              await analytics.logEvent(
                eventType: AnalyticsEventType.backgroundApp,
              );

              startTimer();
            } else if (event.name == 'foreground') {
              _sessionStartTime ??= DateTime.now();
              await analytics.logEvent(
                eventType: AnalyticsEventType.openApp,
                parameters: {
                  'session_start_time': _sessionStartTime?.toIso8601String(),
                },
              );

              await analytics.logEvent(
                eventType: AnalyticsEventType.sessionStart,
                parameters: {
                  'session_start_time': _sessionStartTime?.toIso8601String(),
                },
              );

              cancelTimer();
              _checkVersion();
            } else if (event.name == 'inactive') {
              await analytics.logEvent(
                eventType: AnalyticsEventType.inactiveApp,
                parameters: {
                  'session_duration': DateTime.now()
                      .difference(_sessionStartTime ?? DateTime.now())
                      .inSeconds,
                },
              );

              await analytics.logEvent(
                eventType: AnalyticsEventType.sessionEnd,
                parameters: {
                  'session_duration': DateTime.now()
                      .difference(_sessionStartTime ?? DateTime.now())
                      .inSeconds,
                },
              );
            } else if (event.name == 'paused') {
              await analytics.logEvent(
                eventType: AnalyticsEventType.pausedApp,
                parameters: {
                  'session_duration': DateTime.now()
                      .difference(_sessionStartTime ?? DateTime.now())
                      .inSeconds,
                },
              );

              await analytics.logEvent(
                eventType: AnalyticsEventType.sessionEnd,
                parameters: {
                  'session_duration': DateTime.now()
                      .difference(_sessionStartTime ?? DateTime.now())
                      .inSeconds,
                },
              );
            } else if (event.name == 'resumed') {
              await analytics.logEvent(
                eventType: AnalyticsEventType.resumedApp,
                parameters: {
                  'session_duration': DateTime.now()
                      .difference(_sessionStartTime ?? DateTime.now())
                      .inSeconds,
                },
              );
            }
          },
          child: GetMaterialApp(
            title: _envConfig.appName,
            initialRoute: AppPages.SPLASH_VIEW,
            getPages: AppPages.routes,
            translations: AppTranslation(),
            locale: Locale(translationService.langCode.value),
            fallbackLocale: const Locale('en_US'),
            navigatorObservers: [
              AnalyticsNavigationObserver(),
            ],
            builder: (context, widget) {
              return Scaffold(
                resizeToAvoidBottomInset: false,
                body: Stack(
                  children: [
                    ScrollConfiguration(
                        behavior: const ScrollBehaviorModified(),
                        child: widget!),
                    const NoInternetConnection()
                  ],
                ),
              );
            },
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.surfaceBackground,
              appBarTheme: const AppBarTheme(
                  backgroundColor: AppColors.surfaceBackground),
              textTheme: const TextTheme(
                labelLarge: TextStyle(
                  color: AppColors.textWhiteColor,
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              fontFamily: 'Poppins',
            ),
            debugShowCheckedModeBanner: false,
          ),
        );
      },
    );
  }

  _handleNavigation(Uri uri) {
    Timer(const Duration(seconds: 1), () async {
      final authService = Get.put(AuthenticationService());
      await authService.checkLoggedIn();

      if (authService.isLoggedIn.value) {
        if (uri.toString().contains('payments')) {
          var data = {
            'notification_type': 'payment_received',
            'payment_id': uri.toString().split('/').last.toString(),
            // 'payment_transaction_id': 'push_56rLGqC7ZkG-7EQ9xKlKBw',
          };
          Timer(const Duration(seconds: 1), () async {
            Get.toNamed(Routes.TRANSACTION_DETAIL_VIEW, arguments: [data]);
          });
        } else if (uri.toString().contains('welcome?token=')) {
          final getDetails = await authService.decryptToken(
              uri.toString().split('welcome?token=').last.toString());
          if (getDetails['email'].toString() ==
              authService.user.value.email.toString()) {
            if (getDetails['object'].toString() == 'invite') {
              Log.d(
                  'User Invited :: ${getDetails['email'].toString()} ${getDetails['object'].toString()} ${getDetails['invited_datetime_utc'].toString()}');

              bool invited_datetime_utc_is_Not_Null =
                  getDetails['invited_datetime_utc'].toString() != null;
              String invited_datetime_utc =
                  getDetails['invited_datetime_utc'].toString();

              await analytics.logEvent(
                eventType: AnalyticsEventType.acceptedInvite,
                parameters: {
                  'user_email': getDetails['email'].toString(),
                  'time_to_accept': invited_datetime_utc_is_Not_Null
                      ? DateTime.parse(invited_datetime_utc)
                          .difference(DateTime.now())
                          .inSeconds
                          .abs()
                          .toString()
                      : '-',
                  'invite_sent': invited_datetime_utc_is_Not_Null
                      ? invited_datetime_utc
                      : '-',
                  'invite_accepted': DateTime.now().toUtc().toIso8601String(),
                },
              );
            }

            final bottomNavController = Get.find<BottomNavBarController>();
            bottomNavController.tabIndex.value = 3;
            bottomNavController.navBarController.jumpToTab(3);
            bottomNavController.update();
          }
        } else if(uri.toString().contains('connectors/auth-success?code=')){
          print('Code :: ${uri}');
          String rawURL = uri.toString().split('connectors/auth-success?code=').last.toString();
          String code = rawURL.toString().split('&scope=').first.toString();
          print('Code :: ${code}');
          final getDetails = await authService.youtubeConnect(code);
        }
      }
    });
  }

  void startTimer() async {
    final authService = Get.find<AuthenticationService>();
    final storage = Get.find<StorageService>();
    var token = await storage.readString(StorageKey.auth0TokenData);
    authService.isLoggedIn.value =
        (token != null && token.contains('accessToken'));
    if (authService.isLoggedIn.value == true &&
        authService.isSessionTimeout.value == false) {
      _timer?.cancel();
      _timer = Timer(
          const Duration(minutes: GlobalConstant.backgroundTimeLimit), () {
        cancelTimer();
        authService.isSessionTimeout.value = true;
        showSessionExpiredDialog(Get.context!);
      });
    }
  }

  void cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void showSessionExpiredDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            alignment: Alignment.center,
            title: Text('reAuthenticate'.tr,
                style: TextStyle(color: Colors.white)),
            content: Text('forSecurityReason'.tr,
                style: TextStyle(color: Colors.white)),
            actions: [
              TextButton(
                child: Text('ok'.tr),
                onPressed: () {
                  final authService = Get.find<AuthenticationService>();
                  authService.isSessionTimeout.value = false;
                  authService.isSessionTimeout.refresh();
                  Get.back();
                  authService.logout();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
