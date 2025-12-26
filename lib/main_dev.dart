import 'dart:io';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mozaic/app/data/log.dart';

import '/flavors/build_config.dart';
import '/flavors/env_config.dart';
import '/flavors/environment.dart';
import 'app/data/global_constant.dart';
import 'init_all_services.dart';
import 'my_app.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  GlobalConstant.instance.isDevEnv = true;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    name: 'mozaic-28473',
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);

  Log.d(
      'FirebaseAnalytics appInstanceId: ${await FirebaseAnalytics.instance.appInstanceId}');

  if (Platform.isAndroid) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  EnvConfig devConfig = EnvConfig(
    appName: GlobalConstant.appNameDev,
    baseUrl: GlobalConstant.baseUrlDev,
    auth0BaseUrl: GlobalConstant.auth0BaseUrlDev,
  );

  BuildConfig.instantiate(
    envType: Environment.DEVELOPMENT,
    envConfig: devConfig,
  );
  initAllServices();

  Stripe.publishableKey = GlobalConstant.publishableTestKey;
  await Stripe.instance.applySettings();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then(
    (value) => runApp(
      const MyApp(),
    ),
  );
}
