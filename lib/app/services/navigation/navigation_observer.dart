import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics_service.dart';

class AnalyticsNavigationObserver extends NavigatorObserver {
  final analytics = FirebaseAnalyticsService.instance;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _sendScreenView(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _sendScreenView(newRoute, oldRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _sendScreenView(previousRoute, route);
  }

  void _sendScreenView(
      Route<dynamic>? currentRoute, Route<dynamic>? previousRoute) {
    if (currentRoute == null) return;

    final String? currentRouteName = _getRouteName(currentRoute);
    final String? previousRouteName = _getRouteName(previousRoute);

    if (currentRouteName != null) {
      analytics.logScreenView(
        screen_name: currentRouteName,
        screenClass: _getWidgetName(currentRoute),
        previous_screen: previousRouteName ?? 'none',
      );
    }
  }

  String? _getRouteName(Route<dynamic>? route) {
    if (route == null) return null;

    // For named routes
    if (route.settings.name != null) {
      return route.settings.name!.replaceAll('/', '');
    }

    // For widget-based routes
    return _getWidgetName(route);
  }

  String _getWidgetName(Route<dynamic>? route) {
    if (route == null) return 'Unknown';

    // Get the route name or description
    final content = route.settings.name ?? route.runtimeType.toString();

    // Extract widget name from route
    final RegExp widgetNameRegex = RegExp(r'([A-Za-z]+)(View|Screen|Page)?');
    final match = widgetNameRegex.firstMatch(content);

    if (match != null) {
      return '${match.group(1)}View';
    }

    return 'Unknown';
  }

  String _getNavigationMethod(
      Route<dynamic>? currentRoute, Route<dynamic>? previousRoute) {
    if (previousRoute == null) return 'initial';
    if (currentRoute is MaterialPageRoute) {
      return 'push';
    }
    return 'navigation';
  }
}
