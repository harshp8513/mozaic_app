// To parse this JSON data, do
//
//     final notificationSettingModel = notificationSettingModelFromJson(jsonString);

import 'dart:convert';

NotificationSettingModel notificationSettingModelFromJson(String str) => NotificationSettingModel.fromJson(json.decode(str));

String notificationSettingModelToJson(NotificationSettingModel data) => json.encode(data.toJson());

class NotificationSettingModel {
  bool notificationsEnabled;
  bool webNotificationsEnabled;
  bool smsNotificationsEnabled;
  bool emailNotificationsEnabled;
  bool mobileAppNotificationsEnabled;
  String languageCulture;
  Appearance? appearance;
  String object;

  NotificationSettingModel({
    this.notificationsEnabled = false,
    this.webNotificationsEnabled = false,
    this.smsNotificationsEnabled = false,
    this.emailNotificationsEnabled = false,
    this.mobileAppNotificationsEnabled = false,
    this.languageCulture = '',
    this.appearance,
    this.object = '',
  });

  factory NotificationSettingModel.fromJson(Map<String, dynamic> json) => NotificationSettingModel(
    notificationsEnabled: json['notifications_enabled'] ?? false,
    webNotificationsEnabled: json['web_notifications_enabled'] ?? false,
    smsNotificationsEnabled: json['sms_notifications_enabled'] ?? false,
    emailNotificationsEnabled: json['email_notifications_enabled'] ?? false,
    mobileAppNotificationsEnabled: json['mobile_app_notifications_enabled'] ?? false,
    languageCulture: json['language_culture'] ?? '',
    appearance: json['appearance'] == null ? null : Appearance.fromJson(json['appearance']),
    object: json['object'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'notifications_enabled': notificationsEnabled,
    'web_notifications_enabled': webNotificationsEnabled,
    'sms_notifications_enabled': smsNotificationsEnabled,
    'email_notifications_enabled': emailNotificationsEnabled,
    'mobile_app_notifications_enabled': mobileAppNotificationsEnabled,
    'language_culture': languageCulture,
    'appearance': appearance?.toJson(),
    'object': object,
  };
}

class Appearance {
  String colorMode;
  dynamic theme;

  Appearance({
    this.colorMode = '',
    this.theme,
  });

  factory Appearance.fromJson(Map<String, dynamic> json) => Appearance(
    colorMode: json['color_mode'] ?? '',
    theme: json['theme'],
  );

  Map<String, dynamic> toJson() => {
    'color_mode': colorMode,
    'theme': theme,
  };
}