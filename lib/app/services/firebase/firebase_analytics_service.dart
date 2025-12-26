import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

class ScreenNavigationDetails {
  final String screen_name;
  final String screenClass;
  final DateTime timestamp;
  final String previous_screen;

  ScreenNavigationDetails({
    required this.screen_name,
    required this.screenClass,
    required this.timestamp,
    required this.previous_screen,
  });

  Map<String, dynamic> toJson() => {
        'screen_name': screen_name,
        'screen_class': screenClass,
        'timestamp': timestamp.toIso8601String(),
        'previous_screen': previous_screen,
      };
}

enum AnalyticsEventType {
  //Initial events
  openApp, //foreground
  backgroundApp,
  inactiveApp,
  pausedApp,
  resumedApp,
  sessionStart,
  sessionEnd,

  // Navigation events
  dashboardView,
  screenNavigation,

  // Transaction events
  firstPaymentSuccess,
  attemptPayment,
  transactionCompleted,
  transactionFailed,

  //Contact
  acceptedInvite,

  // Custom events
  custom
}

extension AnalyticsEventTypeExtension on AnalyticsEventType {
  String get eventName {
    switch (this) {
      case AnalyticsEventType.openApp:
        return 'app_opened';
      case AnalyticsEventType.backgroundApp:
        return 'background_App';
      case AnalyticsEventType.inactiveApp:
        return 'inactive_App';
      case AnalyticsEventType.pausedApp:
        return 'resumed_App';
      case AnalyticsEventType.resumedApp:
        return 'paused_App';
      case AnalyticsEventType.sessionStart:
        return 'session_start';
      case AnalyticsEventType.sessionEnd:
        return 'session_end';

      case AnalyticsEventType.dashboardView:
        return 'dashboard_View';
      case AnalyticsEventType.screenNavigation:
        return 'screen_navigation';

      case AnalyticsEventType.firstPaymentSuccess:
        return 'first_payment_success';
      case AnalyticsEventType.attemptPayment:
        return 'payment_attempt';
      case AnalyticsEventType.transactionCompleted:
        return 'transaction_completed';
      case AnalyticsEventType.transactionFailed:
        return 'transaction_failed';

      case AnalyticsEventType.acceptedInvite:
        return 'accepted_invite';

      case AnalyticsEventType.custom:
        return 'custom_event';
    }
  }
}

class FirebaseAnalyticsService extends GetxService {
  static FirebaseAnalyticsService get instance =>
      Get.find<FirebaseAnalyticsService>();

  final RxList<ScreenNavigationDetails> _navigationStack =
      <ScreenNavigationDetails>[].obs;
  String? _currentUserId;
  Map<String, dynamic> _userProperties = {};
  List<ScreenNavigationDetails> get navigationHistory =>
      _navigationStack.toList();
  ScreenNavigationDetails? get currentScreen =>
      _navigationStack.isEmpty ? null : _navigationStack.last;
  ScreenNavigationDetails? get previousScreen => _navigationStack.length < 2
      ? null
      : _navigationStack[_navigationStack.length - 2];
  String? get currentUserId => _currentUserId;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> logScreenView({
    required String screen_name,
    required String screenClass,
    required String previous_screen,
  }) async {
    final screenDetails = ScreenNavigationDetails(
      screen_name: screen_name,
      screenClass: screenClass,
      timestamp: DateTime.now(),
      previous_screen: previous_screen,
    );

    _navigationStack.add(screenDetails);

    if (_navigationStack.length > 10) {
      _navigationStack.removeAt(0);
    }

    final previousScreen = _navigationStack.length > 1
        ? _navigationStack[_navigationStack.length - 2]
        : null;

    final storage = Get.find<StorageService>();

    final Map<String, dynamic> parameters = {
      'user_id': await storage.readString(StorageKey.tenantId) ?? '',
      'screen_name': screen_name,
      'screen_class': screenClass,
      'timestamp': screenDetails.timestamp.toIso8601String(),
      'previous_screen': previous_screen,
    };

    if (previousScreen != null) {
      final timeSpentSeconds = screenDetails.timestamp
          .difference(previousScreen.timestamp)
          .inSeconds;
      parameters['time_spent_on_previous_screen'] = timeSpentSeconds;
    }

    Log.d('FireBaseAnalytics :: logScreenView ::: $parameters');

    await FireBaseAnalytics.logEvent(
      page: 'screen_navigation',
      parameters: parameters,
    );
  }

  Future<void> logEvent({
    required AnalyticsEventType eventType,
    Map<String, dynamic>? parameters,
    String? customEventName,
  }) async {
    final Map<String, dynamic> standardParameters = {
      // 'user_id': _currentUserId,
      'timestamp': DateTime.now().toIso8601String(),
      if (currentScreen != null) ...{
        'current_screen': currentScreen!.screen_name,
        'screen_class': currentScreen!.screenClass,
      },
      ..._userProperties,
    };

    if (parameters != null) {
      standardParameters.addAll(parameters);
    }
    Log.d('FireBaseAnalytics :: logEvent ::: $parameters');
    await FireBaseAnalytics.logEvent(
      page: eventType == AnalyticsEventType.custom
          ? (customEventName ?? 'custom_event')
          : eventType.eventName,
      parameters: standardParameters,
    );
  }
}
