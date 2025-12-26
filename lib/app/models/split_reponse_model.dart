// To parse this JSON data, do
//
//     final splitResponseModel = splitResponseModelFromJson(jsonString);

import 'dart:convert';

SplitResponseModel splitResponseModelFromJson(String str) => SplitResponseModel.fromJson(json.decode(str));

String splitResponseModelToJson(SplitResponseModel data) => json.encode(data.toJson());

class SplitResponseModel {
  String id;
  String contractId;
  String title;
  String description;
  DateTime? startDate;
  dynamic endDate;
  Map<String, String?>? owner;
  bool isActive;
  List<SplitTier>? splitTiers;
  List<Recoupable>? recoupables;
  List<Income>? incomes;
  dynamic activatedAt;
  dynamic activatedBy;
  bool isArchived;
  List<dynamic>? tags;
  dynamic lastPaymentDate;
  List<Avatar>? avatar;
  String privateAvatarImage;
  bool hasPrivateAvatarImage;
  dynamic connectorType;
  dynamic shortId;
  String object;
  DateTime? createdAt;

  SplitResponseModel({
    this.id = '',
    this.contractId = '',
    this.title = '',
    this.description = '',
    this.startDate,
    this.endDate,
    this.owner,
    this.isActive = false,
    this.splitTiers,
    this.recoupables,
    this.incomes,
    this.activatedAt,
    this.activatedBy,
    this.isArchived = false,
    this.tags,
    this.lastPaymentDate,
    this.avatar,
    this.privateAvatarImage = '',
    this.hasPrivateAvatarImage = false,
    this.connectorType,
    this.shortId,
    this.object = '',
    this.createdAt,
  });

  factory SplitResponseModel.fromJson(Map<String, dynamic> json) => SplitResponseModel(
    id: json['id'] ?? '',
    contractId: json['contract_id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    startDate: json['start_date'] == null ? null : DateTime.parse(json['start_date']),
    endDate: json['end_date'],
    owner: Map.from(json['owner']!).map((k, v) => MapEntry<String, String?>(k, v)),
    isActive: json['is_active'] ?? false,
    splitTiers: json['split_tiers'] == null ? [] : List<SplitTier>.from(json['split_tiers']!.map((x) => SplitTier.fromJson(x))),
    recoupables: json['recoupables'] == null ? [] : List<Recoupable>.from(json['recoupables']!.map((x) => Recoupable.fromJson(x))),
    incomes: json['incomes'] == null ? [] : List<Income>.from(json['incomes']!.map((x) => Income.fromJson(x))),
    activatedAt: json['activated_at'],
    activatedBy: json['activated_by'],
    isArchived: json['is_archived'] ?? false,
    tags: json['tags'] == null ? [] : List<dynamic>.from(json['tags']!.map((x) => x)),
    lastPaymentDate: json['last_payment_date'],
    avatar: json['avatar'] == null ? [] : List<Avatar>.from(json['avatar']!.map((x) => Avatar.fromJson(x))),
    privateAvatarImage: json['private_avatar_image'] ?? '',
    hasPrivateAvatarImage: json['has_private_avatar_image'] ?? false,
    connectorType: json['connector_type'],
    shortId: json['short_id'],
    object: json['object'],
    createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'contract_id': contractId,
    'title': title,
    'description': description,
    'start_date': startDate?.toIso8601String(),
    'end_date': endDate,
    'owner': Map.from(owner!).map((k, v) => MapEntry<String, dynamic>(k, v)),
    'is_active': isActive,
    'split_tiers': splitTiers == null ? [] : List<dynamic>.from(splitTiers!.map((x) => x.toJson())),
    'recoupables': recoupables == null ? [] : List<dynamic>.from(recoupables!.map((x) => x.toJson())),
    'incomes': incomes == null ? [] : List<dynamic>.from(incomes!.map((x) => x.toJson())),
    'activated_at': activatedAt,
    'activated_by': activatedBy,
    'is_archived': isArchived,
    'tags': tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
    'last_payment_date': lastPaymentDate,
    'avatar': avatar == null ? [] : List<dynamic>.from(avatar!.map((x) => x.toJson())),
    'private_avatar_image': privateAvatarImage,
    'has_private_avatar_image': hasPrivateAvatarImage,
    'connector_type': connectorType,
    'short_id': shortId,
    'object': object,
    'created_at': createdAt?.toIso8601String(),
  };
}

class Avatar {
  String small;
  String medium;
  String large;

  Avatar({
    this.small = '',
    this.medium = '',
    this.large = '',
  });

  factory Avatar.fromJson(Map<String, dynamic> json) => Avatar(
    small: json['small'] ?? '',
    medium: json['medium'] ?? '',
    large: json['large'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'small': small,
    'medium': medium,
    'large': large,
  };
}

class Income {
  String entity;
  String fundingSourceId;
  List<String>? portfolioCatalogIds;
  List<dynamic>? portfolioItemIds;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;
  double rate;
  Map<String, String?>? from;
  Map<String, String?>? to;

  Income({
    this.entity = '',
    this.fundingSourceId = '',
    this.portfolioCatalogIds,
    this.portfolioItemIds,
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
    this.rate = 0.0,
    this.from,
    this.to,
  });

  factory Income.fromJson(Map<String, dynamic> json) => Income(
    entity: json['\u0024entity'] ?? '',
    fundingSourceId: json['funding_source_id'] ?? '',
    portfolioCatalogIds: json['portfolio_catalog_ids'] == null ? [] : List<String>.from(json['portfolio_catalog_ids']!.map((x) => x)),
    portfolioItemIds: json['portfolio_item_ids'] == null ? [] : List<dynamic>.from(json['portfolio_item_ids']!.map((x) => x)),
    id: json['id'] ?? '',
    description: json['description'] ?? '',
    header: json['header'] == null ? null : Header.fromJson(json['header']),
    scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
    payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
    metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
    descendents: json['descendents'] == null ? [] : List<dynamic>.from(json['descendents']!.map((x) => x)),
    previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
    rate: json['rate'] ?? 0.0,
    from: Map.from(json['from']!).map((k, v) => MapEntry<String, String?>(k, v)),
    to: Map.from(json['to']!).map((k, v) => MapEntry<String, String?>(k, v)),
  );

  Map<String, dynamic> toJson() => {
    '\u0024entity': entity,
    'funding_source_id': fundingSourceId,
    'portfolio_catalog_ids': portfolioCatalogIds == null ? [] : List<dynamic>.from(portfolioCatalogIds!.map((x) => x)),
    'portfolio_item_ids': portfolioItemIds == null ? [] : List<dynamic>.from(portfolioItemIds!.map((x) => x)),
    'id': id,
    'description': description,
    'header': header?.toJson(),
    'scope': scope?.toJson(),
    'payout': payout?.toJson(),
    'meta_data': metaData?.toJson(),
    'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x)),
    'previous_balance': previousBalance?.toJson(),
    'rate': rate,
    'from': Map.from(from!).map((k, v) => MapEntry<String, dynamic>(k, v)),
    'to': Map.from(to!).map((k, v) => MapEntry<String, dynamic>(k, v)),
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
  Map<String, String?>? initiatedBy;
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
    initiatedBy: Map.from(json['initiated_by']!).map((k, v) => MapEntry<String, String?>(k, v)),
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
    'initiated_by': Map.from(initiatedBy!).map((k, v) => MapEntry<String, dynamic>(k, v)),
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

class Recoupable {
  String entity;
  int amount;
  int balance;
  String takeMethod;
  int maximumTake;
  Map<String, String?>? from;
  Map<String, String?>? to;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;

  Recoupable({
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

  factory Recoupable.fromJson(Map<String, dynamic> json) => Recoupable(
    entity: json['\u0024entity'] ?? '',
    amount: json['amount'] ?? 0,
    balance: json['balance'] ?? 0,
    takeMethod: json['take_method'] ?? '',
    maximumTake: json['maximum_take'] ?? 0,
    from: Map.from(json['from']!).map((k, v) => MapEntry<String, String?>(k, v)),
    to: Map.from(json['to']!).map((k, v) => MapEntry<String, String?>(k, v)),
    id: json['id'],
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
    'from': Map.from(from!).map((k, v) => MapEntry<String, dynamic>(k, v)),
    'to': Map.from(to!).map((k, v) => MapEntry<String, dynamic>(k, v)),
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

class SplitTier {
  String entity;
  int ceiling;
  dynamic tiers;
  dynamic id;
  dynamic description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<Descendent>? descendents;
  PreviousBalance? previousBalance;

  SplitTier({
    this.entity = '',
    this.ceiling = 0,
    this.tiers,
    this.id,
    this.description,
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory SplitTier.fromJson(Map<String, dynamic> json) => SplitTier(
    entity: json['\u0024entity'] ?? '',
    ceiling: json['ceiling'] ?? 0,
    tiers: json['tiers'],
    id: json['id'],
    description: json['description'],
    header: json['header'] == null ? null : Header.fromJson(json['header']),
    scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
    payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
    metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
    descendents: json['descendents'] == null ? [] : List<Descendent>.from(json['descendents']!.map((x) => Descendent.fromJson(x))),
    previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
  );

  Map<String, dynamic> toJson() => {
    '\u0024entity': entity,
    'ceiling': ceiling,
    'tiers': tiers,
    'id': id,
    'description': description,
    'header': header?.toJson(),
    'scope': scope?.toJson(),
    'payout': payout?.toJson(),
    'meta_data': metaData?.toJson(),
    'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x.toJson())),
    'previous_balance': previousBalance?.toJson(),
  };
}

class Descendent {
  String entity;
  dynamic childTerms;
  int ceiling;
  dynamic id;
  dynamic description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<Income>? descendents;
  PreviousBalance? previousBalance;

  Descendent({
    this.entity = '',
    this.childTerms,
    this.ceiling = 0,
    this.id,
    this.description,
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory Descendent.fromJson(Map<String, dynamic> json) => Descendent(
    entity: json['\u0024entity'] ?? '',
    childTerms: json['child_terms'],
    ceiling: json['ceiling'] ?? 0,
    id: json['id'],
    description: json['description'],
    header: json['header'] == null ? null : Header.fromJson(json['header']),
    scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
    payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
    metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
    descendents: json['descendents'] == null ? [] : List<Income>.from(json['descendents']!.map((x) => Income.fromJson(x))),
    previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
  );

  Map<String, dynamic> toJson() => {
    '\u0024entity': entity,
    'child_terms': childTerms,
    'ceiling': ceiling,
    'id': id,
    'description': description,
    'header': header?.toJson(),
    'scope': scope?.toJson(),
    'payout': payout?.toJson(),
    'meta_data': metaData?.toJson(),
    'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x.toJson())),
    'previous_balance': previousBalance?.toJson(),
  };
}
