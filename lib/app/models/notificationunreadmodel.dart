class NotificationUnreadCount {
  int? unreadCount;
  int? totalCount;
  String? id;
  String? createdAt;

  NotificationUnreadCount(
      {this.unreadCount, this.totalCount, this.id, this.createdAt});

  NotificationUnreadCount.fromJson(Map<String, dynamic> json) {
    unreadCount = json['unread_count'] ?? 0;
    totalCount = json['total_count'] ?? 0;
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['unread_count'] = unreadCount;
    data['total_count'] = totalCount;
    data['id'] = id;
    data['created_at'] = createdAt;
    return data;
  }
}
