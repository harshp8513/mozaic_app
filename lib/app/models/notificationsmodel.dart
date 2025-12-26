// To parse this JSON data, do
//
//     final notificationsModel = notificationsModelFromJson(jsonString);

import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:mozaic/app/models/transactionmodel.dart';

// List<NotificationsModel> notificationsModelFromJson(String str) => List<NotificationsModel>.from(json.decode(str).map((x) => NotificationsModel.fromJson(x)));

List<NotificationsModel> mapNotifications(List<dynamic> data) {
  return data.map((item) => NotificationsModel.fromJson(item as Map<String, dynamic>)).toList();
}

String notificationsModelToJson(List<NotificationsModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class NotificationsModel {
  String? title;
  String? message;
  bool? isRead;
  DateTime? createdAt;
  String? avatar_url;
  String? iconUrl;
  bool? isUrgent;
  String? toPersonaId;
  dynamic actionUri;
  dynamic fromPersonaId;
  String? styleType;
  String? id;
  String? dataId;
  String? dataType;

  NotificationsModel({
    this.title,
    this.message,
    this.isRead,
    this.createdAt,
    this.avatar_url,
    this.iconUrl,
    this.isUrgent,
    this.toPersonaId,
    this.actionUri,
    this.fromPersonaId,
    this.styleType,
    this.id,
    this.dataId,
    this.dataType,
  });

  factory NotificationsModel.fromJson(Map<String, dynamic> json) => NotificationsModel(
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        isRead: json['is_read'] ?? false,
        avatar_url: json['avatar_url'] ?? '',
        iconUrl: json['icon_url'] ?? '',
        isUrgent: json['is_urgent'] ?? false,
        toPersonaId: json['to_persona_id'] ?? '',
        actionUri: json['action_uri'] ?? '',
        fromPersonaId: json['from_persona_id'] ?? '',
        styleType: json['style_type'] ?? '',
        id: json['id'] ?? '',
        dataId: json['data_id'] ?? '',
        dataType: json['data_type'] ?? '',
        createdAt: json['created_at'] == null ? null : json['created_at'].contains('0001-01-01') == false ? DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ').parse(json['created_at'], true) : json['created_at'],
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'message': message,
        'is_read': isRead,
        'created_at': createdAt?.toIso8601String(),
        'avatar_url': avatar_url,
        'icon_url': iconUrl,
        'is_urgent': isUrgent,
        'to_persona_id': toPersonaId,
        'action_uri': actionUri,
        'from_persona_id': fromPersonaId,
        'style_type': styleType,
        'id': id,
        'data_id': dataId,
        'data_type': dataType,
      };
}
