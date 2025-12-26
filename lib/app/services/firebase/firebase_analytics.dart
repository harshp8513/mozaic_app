import 'dart:io';
import 'package:firebase_analytics/firebase_analytics.dart';

class FireBaseAnalytics {
  static final FirebaseAnalytics firebaseAnalytics = FirebaseAnalytics.instance;

  static Future<void> logEvent({
    required String page,
    Map<String, Object?>? parameters,
  }) async {
    try {
      // Convert the event name to a valid Firebase Analytics event name
      // Firebase Analytics event names must contain only alphanumeric characters and underscores
      String eventName =
          page.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_').toLowerCase();

      // Ensure event name starts with a letter
      if (RegExp(r'^[0-9]').hasMatch(eventName)) {
        eventName = 'event_$eventName';
      }

      // Log the event
      await firebaseAnalytics.logEvent(
        name: eventName,
        parameters: parameters,
      );
      print('logEvent :: Firebase Analytics User Property Logged: ');
    } catch (e) {
      print('logEvent :: Firebase Analytics Error: $e');
    }
  }

  static Future<void> setCurrentScreen(String screenName) async {
    try {
      await firebaseAnalytics.setCurrentScreen(screenName: screenName);
    } catch (e) {
      print('logEvent :: Firebase Analytics Screen Error: $e');
    }
  }

  static Future<void> setUserId(String? userId) async {
    try {
      await firebaseAnalytics.setUserId(id: userId);
    } catch (e) {
      print('logEvent :: Firebase Analytics User ID Error: $e');
    }
  }

  static Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await firebaseAnalytics.setUserProperty(name: name, value: value);
    } catch (e) {
      print('logEvent :: Firebase Analytics User Property Error: $e');
    }
  }
}
