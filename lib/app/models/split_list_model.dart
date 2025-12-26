// To parse this JSON data, do
//
//     final splitListModel = splitListModelFromJson(jsonString);

import 'dart:convert';

import 'package:flutter/material.dart';

SplitListModel splitListModelFromJson(String str) => SplitListModel.fromJson(json.decode(str));

String splitListModelToJson(SplitListModel data) => json.encode(data.toJson());

class SplitListModel {
  List<SimpleSplit>? data;
  int count;
  int page;
  int totalCount;
  String continuationToken;
  String object;

  SplitListModel({
    this.data,
    this.count = 0,
    this.page = 0,
    this.totalCount = 0,
    this.continuationToken = '',
    this.object = '',
  });

  factory SplitListModel.fromJson(Map<String, dynamic> json) => SplitListModel(
        data: json['data'] == null ? [] : List<SimpleSplit>.from(json['data']!.map((x) => SimpleSplit.fromJson(x))),
        count: json['count'] ?? 0,
        page: json['page'] ?? 0,
        totalCount: json['total_count'] ?? 0,
        continuationToken: json['continuation_token'] ?? '',
        object: json['object'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'data': data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        'count': count,
        'page': page,
        'total_count': totalCount,
        'continuation_token': continuationToken,
        'object': object,
      };
}

class CreateSplitListModel {
  SimpleSplit? simpleSplit;
  String expand;
  String avatarBytes;

  CreateSplitListModel({
    this.simpleSplit,
    this.expand = 'contact',
    this.avatarBytes = '',
  });

  factory CreateSplitListModel.fromJson(Map<String, dynamic> json) => CreateSplitListModel(
        simpleSplit: json['simple_split'] == null ? null : SimpleSplit.fromJson(json['simple_split']),
        expand: json['expand'] ?? 'contact',
        avatarBytes: json['avatar_bytes'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'simple_split': simpleSplit?.toJson(),
        'expand': expand,
        if (avatarBytes.isNotEmpty) 'avatar_bytes': avatarBytes,
      };
}

class SimpleSplit {
  String id;
  String contractId;
  String title;
  String description;
  DateTime? startDate;
  DateTime? endDate;
  ActivatedBy? owner;
  bool isActive;
  List<SplitTier>? splitTiers;
  List<Recoupable>? recoupables;
  List<Income>? incomes;
  String activatedAt;
  ActivatedBy? activatedBy;
  bool isArchived;
  List<String>? tags;
  DateTime? lastPaymentDate;
  List<Avatar>? avatar;
  String privateAvatarImage;
  bool hasPrivateAvatarImage;
  String connectorType;
  String shortId;
  String object;
  DateTime? createdAt;

  SimpleSplit({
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
    this.activatedAt = '',
    this.activatedBy,
    this.isArchived = false,
    this.tags,
    this.lastPaymentDate,
    this.avatar,
    this.privateAvatarImage = '',
    this.hasPrivateAvatarImage = false,
    this.connectorType = '',
    this.shortId = '',
    this.object = '',
    this.createdAt,
  });

  factory SimpleSplit.fromJson(Map<String, dynamic> json) => SimpleSplit(
        id: json['id'] ?? '',
        contractId: json['contract_id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        startDate: json['start_date'] == null ? null : DateTime.parse(json['start_date']),
        endDate: json['end_date'] == null ? null : DateTime.parse(json['end_date']),
        owner: json['owner'] == null ? null : ActivatedBy.fromJson(json['owner']),
        isActive: json['is_active'] ?? false,
        splitTiers: json['split_tiers'] == null ? [] : List<SplitTier>.from(json['split_tiers']!.map((x) => SplitTier.fromJson(x))),
        recoupables: json['recoupables'] == null ? [] : List<Recoupable>.from(json['recoupables']!.map((x) => Recoupable.fromJson(x))),
        incomes: json['incomes'] == null ? [] : List<Income>.from(json['incomes']!.map((x) => Income.fromJson(x))),
        activatedAt: json['activated_at'] ?? '',
        activatedBy: json['activated_by'] == null ? null : ActivatedBy.fromJson(json['activated_by']),
        isArchived: json['is_archived'] ?? false,
        tags: json['tags'] == null ? [] : List<String>.from(json['tags']!.map((x) => x)),
        lastPaymentDate: json['last_payment_date'] == null ? null : DateTime.parse(json['last_payment_date']),
        avatar: json['avatar'] == null ? [] : List<Avatar>.from(json['avatar']!.map((x) => Avatar.fromJson(x))),
        privateAvatarImage: json['private_avatar_image'] ?? '',
        hasPrivateAvatarImage: json['has_private_avatar_image'] ?? false,
        connectorType: json['connector_type'] ?? '',
        shortId: json['short_id'] ?? '',
        object: json['object'] ?? '',
        createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'contract_id': contractId,
        'title': title,
        'description': description,
        'start_date': startDate?.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'owner': owner?.toJson(),
        'is_active': isActive,
        'split_tiers': splitTiers == null ? [] : List<dynamic>.from(splitTiers!.map((x) => x.toJson())),
        'recoupables': recoupables == null ? [] : List<dynamic>.from(recoupables!.map((x) => x.toJson())),
        'incomes': incomes == null ? [] : List<dynamic>.from(incomes!.map((x) => x.toJson())),
        'activated_at': activatedAt,
        'activated_by': activatedBy?.toJson(),
        'is_archived': isArchived,
        'tags': tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        'last_payment_date': lastPaymentDate?.toIso8601String(),
        'avatar': avatar == null ? [] : List<dynamic>.from(avatar!.map((x) => x.toJson())),
        'private_avatar_image': privateAvatarImage,
        'has_private_avatar_image': hasPrivateAvatarImage,
        'connector_type': connectorType,
        'short_id': shortId,
        'object': object,
        'created_at': createdAt?.toIso8601String(),
      };
}

class ActivatedBy {
  String contactId;
  String userAccountId;
  String userId;
  String knownName;
  String firstName;
  String lastName;
  String email;
  String mobileNumber;
  String role;
  String avatarUrl;
  List<Avatar>? avatar;
  String? timeZoneId;

  ActivatedBy({
    this.contactId = '',
    this.userAccountId = '',
    this.userId = '',
    this.knownName = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.mobileNumber = '',
    this.role = '',
    this.avatarUrl = '',
    this.avatar,
    this.timeZoneId,
  });

  factory ActivatedBy.fromJson(Map<String, dynamic> json) => ActivatedBy(
        contactId: json['contact_id'] ?? '',
        userAccountId: json['user_account_id'] ?? '',
        userId: json['user_id'] ?? '',
        knownName: json['known_name'] ?? '',
        firstName: json['first_name'] ?? '',
        lastName: json['last_name'] ?? '',
        email: json['email'] ?? '',
        mobileNumber: json['mobile_number'] ?? '',
        role: json['role'] ?? '',
        avatarUrl: json['avatar_url'] ?? '',
        avatar: json['avatar'] == null ? [] : List<Avatar>.from(json['avatar']!.map((x) => Avatar.fromJson(x))),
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
        'avatar_url': avatarUrl,
        'avatar': avatar == null ? [] : List<dynamic>.from(avatar!.map((x) => x.toJson())),
        'time_zone_id': timeZoneId,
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
  String id;
  String description;
  List<IncomeDescendent>? descendents;
  PreviousBalance? previousBalance;
  String fundingSourceId;
  List<String>? portfolioItemIds;
  List<PortfolioItemData>? portfolioItems;

  // Header? header;
  // Scope? scope;
  // Payout? payout;
  // MetaData? metaData;
  // List<String>? portfolioCatalogIds;

  Income({
    this.entity = '',
    this.id = '',
    this.description = '',
    this.descendents,
    this.previousBalance,
    this.fundingSourceId = '',
    this.portfolioItemIds,
    this.portfolioItems,
    // this.header,
    // this.scope,
    // this.payout,
    // this.metaData,
    // this.portfolioCatalogIds,
  });

  factory Income.fromJson(Map<String, dynamic> json) => Income(
        entity: json['\u0024entity'] ?? '',
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        descendents: json['descendents'] == null ? [] : List<IncomeDescendent>.from(json['descendents']!.map((x) => IncomeDescendent.fromJson(x))),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
        fundingSourceId: json['funding_source_id'] ?? '',
        portfolioItemIds: json['portfolio_item_ids'] == null ? [] : List<String>.from(json['portfolio_item_ids']!.map((x) => x!)),
        portfolioItems:
            json['portfolio_items'] == null ? [] : List<PortfolioItemData>.from(json['portfolio_items']!.map((x) => PortfolioItemData.fromJson(x))),
        // header: json['header'] == null ? null : Header.fromJson(json['header']),
        // scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        // payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        // metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
        // portfolioCatalogIds: json['portfolio_catalog_ids'] == null ? [] : List<String>.from(json['portfolio_catalog_ids']!.map((x) => x!)),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'id': id,
        'description': description,
        'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x.toJson())),
        'previous_balance': previousBalance?.toJson(),
        'funding_source_id': fundingSourceId,
        'portfolio_item_ids': portfolioItemIds == null ? [] : List<dynamic>.from(portfolioItemIds!.map((x) => x)),
        'portfolio_items': portfolioItems == null ? [] : List<dynamic>.from(portfolioItems!.map((x) => x.toJson())),
        // 'header': header?.toJson(),
        // 'scope': scope?.toJson(),
        // 'payout': payout?.toJson(),
        // 'meta_data': metaData?.toJson(),
        // 'portfolio_catalog_ids': portfolioCatalogIds == null ? [] : List<dynamic>.from(portfolioCatalogIds!.map((x) => x)),
      };
}

class PortfolioItemData {
  String externalId;
  String title;
  dynamic address;
  String description;
  dynamic details;
  String href;
  dynamic type;
  dynamic subType;
  bool explicit;
  int durationMilliseconds;
  String duration;
  int viewCount;
  int minAgeYears;
  dynamic catalogs;
  dynamic externalUrls;
  List<ExternalImage>? externalImages;
  String thumbnailUrl;
  dynamic status;
  dynamic attributions;
  String accountId;
  DateTime? updatedAt;
  String connectorId;
  String connectorSubId;
  dynamic playlistId;
  DateTime? publishedAt;
  String assetUrl;
  String platformUrl;
  List<ParentPortfolioItemId>? parentPortfolioItemIds;
  bool isParent;

  PortfolioItemData({
    this.externalId = '',
    this.title = '',
    this.address,
    this.description = '',
    this.details,
    this.href = '',
    this.type,
    this.subType,
    this.explicit = false,
    this.durationMilliseconds = 0,
    this.duration = '',
    this.viewCount = 0,
    this.minAgeYears = 0,
    this.catalogs,
    this.externalUrls,
    this.externalImages,
    this.thumbnailUrl = '',
    this.status,
    this.attributions,
    this.accountId = '',
    this.updatedAt,
    this.connectorId = '',
    this.connectorSubId = '',
    this.playlistId,
    this.publishedAt,
    this.assetUrl = '',
    this.platformUrl = '',
    this.parentPortfolioItemIds,
    this.isParent = false,
  });

  factory PortfolioItemData.fromJson(Map<String, dynamic> json) => PortfolioItemData(
        externalId: json['external_id'] ?? '',
        title: json['title'] ?? '',
        address: json['address'],
        description: json['description'] ?? '',
        details: json['details'],
        href: json['href'] ?? '',
        type: json['type'],
        subType: json['sub_type'],
        explicit: json['explicit'] ?? false,
        durationMilliseconds: json['duration_milliseconds'] ?? 0,
        duration: json['duration'] ?? '',
        viewCount: json['view_count'] ?? 0,
        minAgeYears: json['min_age_years'] ?? 0,
        catalogs: json['Catalogs'],
        externalUrls: json['external_urls'],
        externalImages:
            json['external_images'] == null ? [] : List<ExternalImage>.from(json['external_images']!.map((x) => ExternalImage.fromJson(x))),
        thumbnailUrl: json['thumbnail_url'] ?? '',
        status: json['status'],
        attributions: json['attributions'],
        accountId: json['account_id'] ?? '',
        updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at']),
        connectorId: json['connector_id'] ?? '',
        connectorSubId: json['connector_sub_id'] ?? '',
        playlistId: json['playlist_id'],
        publishedAt: json['published_at'] == null ? null : DateTime.parse(json['published_at']),
        assetUrl: json['asset_url'] ?? '',
        platformUrl: json['platform_url'] ?? '',
        parentPortfolioItemIds: json['parent_portfolio_item_ids'] == null
            ? []
            : List<ParentPortfolioItemId>.from(json['parent_portfolio_item_ids']!.map((x) => ParentPortfolioItemId.fromJson(x))),
        isParent: json['is_parent'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'external_id': externalId,
        'title': title,
        'address': address,
        'description': description,
        'details': details,
        'href': href,
        'type': type,
        'sub_type': subType,
        'explicit': explicit,
        'duration_milliseconds': durationMilliseconds,
        'duration': duration,
        'view_count': viewCount,
        'min_age_years': minAgeYears,
        'Catalogs': catalogs,
        'external_urls': externalUrls,
        'external_images': externalImages == null ? [] : List<dynamic>.from(externalImages!.map((x) => x.toJson())),
        'thumbnail_url': thumbnailUrl,
        'status': status,
        'attributions': attributions,
        'account_id': accountId,
        'updated_at': updatedAt?.toIso8601String(),
        'connector_id': connectorId,
        'connector_sub_id': connectorSubId,
        'playlist_id': playlistId,
        'published_at': publishedAt?.toIso8601String(),
        'asset_url': assetUrl,
        'platform_url': platformUrl,
        'parent_portfolio_item_ids': parentPortfolioItemIds == null ? [] : List<dynamic>.from(parentPortfolioItemIds!.map((x) => x.toJson())),
        'is_parent': isParent,
      };
}

class ExternalImage {
  String url;
  int width;
  int height;
  dynamic ext;
  bool isImported;
  DateTime? lastImportedAt;

  ExternalImage({
    this.url = '',
    this.width = 0,
    this.height = 0,
    this.ext,
    this.isImported = false,
    this.lastImportedAt,
  });

  factory ExternalImage.fromJson(Map<String, dynamic> json) => ExternalImage(
        url: json['url'] ?? '',
        width: json['width'] ?? 0,
        height: json['height'] ?? 0,
        ext: json['ext'],
        isImported: json['is_imported'] ?? false,
        lastImportedAt: json['last_imported_at'] == null ? null : DateTime.parse(json['last_imported_at']),
      );

  Map<String, dynamic> toJson() => {
        'url': url,
        'width': width,
        'height': height,
        'ext': ext,
        'is_imported': isImported,
        'last_imported_at': lastImportedAt?.toIso8601String(),
      };
}

class ParentPortfolioItemId {
  String type;
  String id;
  String title;

  ParentPortfolioItemId({
    this.type = '',
    this.id = '',
    this.title = '',
  });

  factory ParentPortfolioItemId.fromJson(Map<String, dynamic> json) => ParentPortfolioItemId(
        type: json['type'] ?? '',
        id: json['id'] ?? '',
        title: json['title'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'type': type,
        'id': id,
        'title': title,
      };
}

class IncomeDescendent {
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<ChildTermElement>? descendents;
  PreviousBalance? previousBalance;

  IncomeDescendent({
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory IncomeDescendent.fromJson(Map<String, dynamic> json) => IncomeDescendent(
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        header: json['header'] == null ? null : Header.fromJson(json['header']),
        scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
        descendents: json['descendents'] == null ? [] : List<ChildTermElement>.from(json['descendents']!.map((x) => ChildTermElement.fromJson(x))),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
      );

  Map<String, dynamic> toJson() => {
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

class ChildTermElement {
  String entity;
  double rate;
  ActivatedBy? from;
  ActivatedBy? to;

  ChildTermElement({
    this.entity = '',
    this.rate = 0.0,
    this.from,
    this.to,
  });

  factory ChildTermElement.fromJson(Map<String, dynamic> json) => ChildTermElement(
        entity: json['\u0024entity'] ?? '',
        rate: json['rate'] ?? 0.0,
        from: json['from'] == null ? null : ActivatedBy.fromJson(json['from']),
        to: json['to'] == null ? null : ActivatedBy.fromJson(json['to']),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'rate': rate,
        'from': from?.toJson(),
        'to': to?.toJson(),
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
  ActivatedBy? initiatedBy;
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
        initiatedBy: json['initiated_by'] == null ? null : ActivatedBy.fromJson(json['initiated_by']),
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
  String additionalProp1;
  String additionalProp2;
  String additionalProp3;

  MetaData({
    this.additionalProp1 = '',
    this.additionalProp2 = '',
    this.additionalProp3 = '',
  });

  factory MetaData.fromJson(Map<String, dynamic> json) => MetaData(
        additionalProp1: json['additionalProp1'] ?? '',
        additionalProp2: json['additionalProp2'] ?? '',
        additionalProp3: json['additionalProp3'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'additionalProp1': additionalProp1,
        'additionalProp2': additionalProp2,
        'additionalProp3': additionalProp3,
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
  double itemGross;
  double lineItemGross;
  double previousBalanceIn;
  double left;
  double take;

  PreviousBalance({
    this.itemGross = 0.0,
    this.lineItemGross = 0.0,
    this.previousBalanceIn = 0.0,
    this.left = 0.0,
    this.take = 0.0,
  });

  factory PreviousBalance.fromJson(Map<String, dynamic> json) => PreviousBalance(
        itemGross: json['item_gross'] ?? 0.0,
        lineItemGross: json['line_item_gross'] ?? 0.0,
        previousBalanceIn: json['in'] ?? 0.0,
        left: json['left'] ?? 0.0,
        take: json['take'] ?? 0.0,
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
  DateTime? endAt;
  List<String>? territories;
  List<String>? royaltyTypes;
  List<String>? itemIds;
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
        endAt: json['end_at'] == null ? null : DateTime.parse(json['end_at']),
        territories: json['territories'] == null ? [] : List<String>.from(json['territories']!.map((x) => x!)),
        royaltyTypes: json['royalty_types'] == null ? [] : List<String>.from(json['royalty_types']!.map((x) => x!)),
        itemIds: json['item_ids'] == null ? [] : List<String>.from(json['item_ids']!.map((x) => x!)),
        catalogId: json['catalog_id'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'is_date_limited': isDateLimited,
        'start_at': startAt?.toIso8601String(),
        'end_at': endAt?.toIso8601String(),
        'territories': territories == null ? [] : List<dynamic>.from(territories!.map((x) => x)),
        'royalty_types': royaltyTypes == null ? [] : List<dynamic>.from(royaltyTypes!.map((x) => x)),
        'item_ids': itemIds == null ? [] : List<dynamic>.from(itemIds!.map((x) => x)),
        'catalog_id': catalogId,
      };
}

class Recoupable {
  String entity;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;
  double amount;
  double balance;
  String takeMethod;
  double maximumTake;
  ActivatedBy? from;
  ActivatedBy? to;
  bool isOpen;
  TextEditingController amountController;
  TextEditingController percentageController;
  TextEditingController descriptionController;

  Recoupable({
    this.entity = '',
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
    this.amount = 0.0,
    this.balance = 0.0,
    this.takeMethod = '',
    this.maximumTake = 0.0,
    this.from,
    this.to,
    this.isOpen = false,
    required this.amountController,
    required this.percentageController,
    required this.descriptionController,
  });

  factory Recoupable.fromJson(Map<String, dynamic> json) => Recoupable(
        entity: json['\u0024entity'] ?? '',
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        header: json['header'] == null ? null : Header.fromJson(json['header']),
        scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        metaData: json['meta_data'] == null ? null : MetaData.fromJson(json['meta_data']),
        descendents: json['descendents'] == null ? [] : List<dynamic>.from(json['descendents']!.map((x) => x)),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
        amount: json['amount'] ?? 0.0,
        balance: json['balance'] ?? 0.0,
        takeMethod: json['take_method'] ?? '',
        maximumTake: json['maximum_take'] ?? 0.0,
        from: json['from'] == null ? null : ActivatedBy.fromJson(json['from']),
        to: json['to'] == null ? null : ActivatedBy.fromJson(json['to']),
        amountController: TextEditingController(),
        descriptionController: TextEditingController(),
        percentageController: TextEditingController(),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'id': id,
        'description': description,
        'header': header?.toJson(),
        'scope': scope?.toJson(),
        'payout': payout?.toJson(),
        'meta_data': metaData?.toJson(),
        'descendents': descendents == null ? [] : List<dynamic>.from(descendents!.map((x) => x)),
        'previous_balance': previousBalance?.toJson(),
        'amount': amount,
        'balance': balance,
        'take_method': takeMethod,
        'maximum_take': maximumTake,
        'from': from?.toJson(),
        'to': to?.toJson(),
      };
}

class PurpleDescendent {
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  MetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;

  PurpleDescendent({
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory PurpleDescendent.fromJson(Map<String, dynamic> json) => PurpleDescendent(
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

class FluffyDescendent {
  String entity;
  double rate;
  ActivatedBy? from;
  ActivatedBy? to;
  List<dynamic>? childTerms;
  double ceiling;

  FluffyDescendent({
    this.entity = '',
    this.rate = 0.0,
    this.from,
    this.to,
    this.childTerms,
    this.ceiling = 0.0,
  });

  factory FluffyDescendent.fromJson(Map<String, dynamic> json) => FluffyDescendent(
        entity: json['\u0024entity'] ?? '',
        rate: json['rate'] ?? 0.0,
        from: json['from'] == null ? null : ActivatedBy.fromJson(json['from']),
        to: json['to'] == null ? null : ActivatedBy.fromJson(json['to']),
        childTerms: json['child_terms'] == null ? [] : List<dynamic>.from(json['child_terms']!.map((x) => x)),
        ceiling: json['ceiling'] ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'rate': rate,
        'from': from?.toJson(),
        'to': to?.toJson(),
        'child_terms': childTerms == null ? [] : List<dynamic>.from(childTerms!.map((x) => x)),
        'ceiling': ceiling,
      };
}

class SplitTier {
  String entity;
  double ceiling;
  List<Tier>? tiers;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  SplitTierMetaData? metaData;
  List<SplitTierDescendent>? descendents;
  PreviousBalance? previousBalance;

  SplitTier({
    this.entity = '',
    this.ceiling = 0.0,
    this.tiers,
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory SplitTier.fromJson(Map<String, dynamic> json) => SplitTier(
        entity: json['\u0024entity'] ?? '',
        ceiling: json['ceiling'] ?? 0.0,
        tiers: json['tiers'] == null ? [] : List<Tier>.from(json['tiers']!.map((x) => Tier.fromJson(x))),
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        header: json['header'] == null ? null : Header.fromJson(json['header']),
        scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        metaData: json['meta_data'] == null ? null : SplitTierMetaData.fromJson(json['meta_data']),
        descendents:
            json['descendents'] == null ? [] : List<SplitTierDescendent>.from(json['descendents']!.map((x) => SplitTierDescendent.fromJson(x))),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'ceiling': ceiling,
        'tiers': tiers == null ? [] : List<dynamic>.from(tiers!.map((x) => x.toJson())),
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

class SplitTierDescendent {
  String entity;
  List<ChildTermElement>? childTerms;
  double ceiling;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  SplitTierMetaData? metaData;
  List<TentacledDescendent>? descendents;
  PreviousBalance? previousBalance;

  SplitTierDescendent({
    this.entity = '',
    this.childTerms,
    this.ceiling = 0.0,
    this.id = '',
    this.description = '',
    this.header,
    this.scope,
    this.payout,
    this.metaData,
    this.descendents,
    this.previousBalance,
  });

  factory SplitTierDescendent.fromJson(Map<String, dynamic> json) => SplitTierDescendent(
        entity: json['\u0024entity'] ?? '',
        childTerms: json['child_terms'] == null ? [] : List<ChildTermElement>.from(json['child_terms']!.map((x) => ChildTermElement.fromJson(x))),
        ceiling: json['ceiling'] ?? 0.0,
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        header: json['header'] == null ? null : Header.fromJson(json['header']),
        scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        metaData: json['meta_data'] == null ? null : SplitTierMetaData.fromJson(json['meta_data']),
        descendents:
            json['descendents'] == null ? [] : List<TentacledDescendent>.from(json['descendents']!.map((x) => TentacledDescendent.fromJson(x))),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'child_terms': childTerms == null ? [] : List<dynamic>.from(childTerms!.map((x) => x.toJson())),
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

class TentacledDescendent {
  String entity;
  double rate;
  ActivatedBy? from;
  ActivatedBy? to;
  String id;
  String description;
  Header? header;
  Scope? scope;
  Payout? payout;
  SplitTierMetaData? metaData;
  List<dynamic>? descendents;
  PreviousBalance? previousBalance;
  bool isAdded;

  TentacledDescendent({
    this.entity = '',
    this.rate = 0.0,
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
    this.isAdded = false,
  });

  factory TentacledDescendent.fromJson(Map<String, dynamic> json) => TentacledDescendent(
        entity: json['\u0024entity'] ?? '',
        rate: json['rate'] ?? 0.0,
        from: json['from'] == null ? null : ActivatedBy.fromJson(json['from']),
        to: json['to'] == null ? null : ActivatedBy.fromJson(json['to']),
        id: json['id'] ?? '',
        description: json['description'] ?? '',
        header: json['header'] == null ? null : Header.fromJson(json['header']),
        scope: json['scope'] == null ? null : Scope.fromJson(json['scope']),
        payout: json['payout'] == null ? null : Payout.fromJson(json['payout']),
        metaData: json['meta_data'] == null ? null : SplitTierMetaData.fromJson(json['meta_data']),
        descendents: json['descendents'] == null ? [] : List<dynamic>.from(json['descendents']!.map((x) => x)),
        previousBalance: json['previous_balance'] == null ? null : PreviousBalance.fromJson(json['previous_balance']),
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'rate': rate,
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

class SplitTierMetaData {
  SplitTierMetaData();

  factory SplitTierMetaData.fromJson(Map<String, dynamic> json) => SplitTierMetaData();

  Map<String, dynamic> toJson() => {};
}

class Tier {
  String entity;
  List<ChildTermElement>? childTerms;
  int ceiling;

  Tier({
    this.entity = '',
    this.childTerms,
    this.ceiling = 0,
  });

  factory Tier.fromJson(Map<String, dynamic> json) => Tier(
        entity: json['\u0024entity'] ?? '',
        childTerms: json['child_terms'] == null ? [] : List<ChildTermElement>.from(json['child_terms']!.map((x) => ChildTermElement.fromJson(x))),
        ceiling: json['ceiling'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        '\u0024entity': entity,
        'child_terms': childTerms == null ? [] : List<dynamic>.from(childTerms!.map((x) => x.toJson())),
        'ceiling': ceiling,
      };
}
