// To parse this JSON data, do
//
//     final recoupableListModel = recoupableListModelFromJson(jsonString);

import 'dart:convert';

List<RecoupableListModel> recoupableListModelFromJson(String str) => List<RecoupableListModel>.from(json.decode(str).map((x) => RecoupableListModel.fromJson(x)));

String recoupableListModelToJson(List<RecoupableListModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class RecoupableListModel {
  String entity;
  int amount;
  int balance;
  String takeMethod;
  int maximumTake;
  From? from;
  From? to;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;

  RecoupableListModel({
    this.entity = '',
    this.amount = 0,
    this.balance = 0,
    this.takeMethod = '',
    this.maximumTake = 0,
    this.from,
    this.to,
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory RecoupableListModel.fromJson(Map<String, dynamic> json) => RecoupableListModel(
    entity: json['\u0024entity'] ?? '',
    amount: json['amount'] ?? 0,
    balance: json['balance'] ?? 0,
    takeMethod: json['take_method'] ?? '',
    maximumTake: json['maximum_take'] ?? '',
    from: json['from'] == null ? null : From.fromJson(json['from']),
    to: json['to'] == null ? null : From.fromJson(json['to']),
    id: json['id'] ?? '',
    description: json['description'] ?? '',
    header: json['header'] == null ? null : Header.fromJson(json['header']),
    scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
    payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
    metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
    descendents: json['descendents'] == null ? [] : List<dynamic>.from(json['descendents']!.map((x) => x)),
    previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
  );

  Map<String, dynamic> toJson() => {
    '\u0024entity': entity,
    'amount': amount,
    'balance': balance,
    'take_method': takeMethod,
    'maximum_take': maximumTake,
    'from': from?.toJson(),
    'to': to?.toJson(),
    'id': id,
    'description': description,
    'header': header?.toJson(),
    'scope': scope?.toJson(),
    'payout': payout?.toJson(),
    'meta_data': metaData?.toJson(),
    'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x)),
    'previous_balance': previousBalance?.toJson(),
  };
}

class From {
  dynamic contactId;
  String userAccountId;
  String userId;
  String knownName;
  dynamic firstName;
  dynamic lastName;
  String email;
  dynamic mobileNumber;
  String role;
  dynamic timeZoneId;

  From({
    this.contactId,
    this.userAccountId = '',
    this.userId = '',
    this.knownName = '',
    this.firstName,
    this.lastName,
    this.email = '',
    this.mobileNumber,
    this.role = '',
    this.timeZoneId,
  });

  factory From.fromJson(Map<String, dynamic> json) => From(
    contactId: json['contact_id'],
    userAccountId: json['user_account_id'] ?? '',
    userId: json['user_id'] ?? '',
    knownName: json['known_name'] ?? '',
    firstName: json['first_name'],
    lastName: json['last_name'],
    email: json['email'] ?? '',
    mobileNumber: json['mobile_number'],
    role: json['role'] ?? '',
    timeZoneId: json['time_zone_id'],
  );

  Map<String, dynamic> toJson() => {
    'contact_id': contactId,
    'user_account_id': userAccountId,
    'user_id': userId,
    'known_name': knownName,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'mobile_number': mobileNumber,
    'role': role,
    'time_zone_id': timeZoneId,
  };
}

class Header {
  String operatesOn;
  bool accumulates;
  String chartOfAccountIId;
  String systemDescription;
  int revision;
  String guid;
  bool enabled;
  DateTime? updatedAt;
  From? initiatedBy;
  String partnerAccountId;
  int priority;
  bool accrues;
  String systemVersion;

  Header({
    this.operatesOn = '',
    this.accumulates = false,
    this.chartOfAccountIId = '',
    this.systemDescription = '',
    this.revision = 0,
    this.guid = '',
    this.enabled = false,
    this.updatedAt,
    this.initiatedBy,
    this.partnerAccountId = '',
    this.priority = 0,
    this.accrues = false,
    this.systemVersion = '',
  });

  factory Header.fromJson(Map<String, dynamic> json) => Header(
    operatesOn: json['operates_on'] ?? '',
    accumulates: json['accumulates'] ?? false,
    chartOfAccountIId: json['chart_of_accountI_id'] ?? '',
    systemDescription: json['system_description'] ?? '',
    revision: json['revision'] ?? 0,
    guid: json['guid'] ?? '',
    enabled: json['enabled'] ?? false,
    updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at']),
    initiatedBy: json['initiated_by'] == null ? null : From.fromJson(json['initiated_by']),
    partnerAccountId: json['partner_account_id'] ?? '',
    priority: json['priority'] ?? 0,
    accrues: json['accrues'] ?? false,
    systemVersion: json['system_version'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'operates_on': operatesOn,
    'accumulates': accumulates,
    'chart_of_accountI_id': chartOfAccountIId,
    'system_description': systemDescription,
    'revision': revision,
    'guid': guid,
    'enabled': enabled,
    'updated_at': updatedAt?.toIso8601String(),
    'initiated_by': initiatedBy?.toJson(),
    'partner_account_id': partnerAccountId,
    'priority': priority,
    'accrues': accrues,
    'system_version': systemVersion,
  };
}

class MetaData {
  MetaData();

  factory MetaData.fromJson(Map<String, dynamic> json) => MetaData(
  );

  Map<String, dynamic> toJson() => {
  };
}

class Payout {
  String strategy;

  Payout({
    this.strategy = '',
  });

  factory Payout.fromJson(Map<String, dynamic> json) => Payout(
    strategy: json['strategy'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'strategy': strategy,
  };
}

class PreviousBalance {
  int itemGross;
  int lineItemGross;
  int previousBalanceIn;
  int left;
  int take;

  PreviousBalance({
    this.itemGross = 0,
    this.lineItemGross = 0,
    this.previousBalanceIn = 0,
    this.left = 0,
    this.take = 0,
  });

  factory PreviousBalance.fromJson(Map<String, dynamic> json) => PreviousBalance(
    itemGross: json['item_gross'] ?? 0,
    lineItemGross: json['line_item_gross'] ?? 0,
    previousBalanceIn: json['in'] ?? 0,
    left: json['left'] ?? 0,
    take: json['take'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'item_gross': itemGross,
    'line_item_gross': lineItemGross,
    'in': previousBalanceIn,
    'left': left,
    'take': take,
  };
}

class Scope {
  bool isDateLimited;
  DateTime? startAt;
  dynamic endAt;
  List<dynamic>? territories;
  List<dynamic>? royaltyTypes;
  List<dynamic>? itemIds;
  int catalogId;

  Scope({
    this.isDateLimited = false,
    this.startAt,
    this.endAt,
    this.territories,
    this.royaltyTypes,
    this.itemIds,
    this.catalogId = 0,
  });

  factory Scope.fromJson(Map<String, dynamic> json) => Scope(
    isDateLimited: json['is_date_limited'] ?? false,
    startAt: json['start_at'] == null ? null : DateTime.parse(json['start_at']),
    endAt: json['end_at'],
    territories: json['territories'] == null ? [] : List<dynamic>.from(json['territories']!.map((x) => x)),
    royaltyTypes: json['royalty_types'] == null ? [] : List<dynamic>.from(json['royalty_types']!.map((x) => x)),
    itemIds: json['item_ids'] == null ? [] : List<dynamic>.from(json['item_ids']!.map((x) => x)),
    catalogId: json['catalog_id'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'is_date_limited': isDateLimited,
    'start_at': startAt?.toIso8601String(),
    'end_at': endAt,
    'territories': territories == null ? [] : List<dynamic>.from(territories!.map((x) => x)),
    'royalty_types': royaltyTypes == null ? [] : List<dynamic>.from(royaltyTypes!.map((x) => x)),
    'item_ids': itemIds == null ? [] : List<dynamic>.from(itemIds!.map((x) => x)),
    'catalog_id': catalogId,
  };
}
