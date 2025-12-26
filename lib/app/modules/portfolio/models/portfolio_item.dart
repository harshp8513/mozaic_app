import 'package:get/get.dart';

class PortfolioItem {
  final String? externalId;
  final String? title;
  final Map<String, dynamic>? address;
  final String? description;
  final Map<String, dynamic>? details;
  final String? href;
  final String? type;
  final String? subType;
  final bool? explicit;
  final int? durationMilliseconds;
  final String? duration;
  final int? viewCount;
  final int? minAgeYears;
  final List<String>? externalUrls;
  final List<ExternalImage>? externalImages;
  final String? thumbnailUrl;
  final String? status;
  final List<String>? attributions;
  final String? accountId;
  final DateTime? updatedAt;
  final String? connectorId;
  final String? connectorSubId;
  final String? playlistId;
  final DateTime? publishedAt;
  final String? assetUrl;
  final String? platformUrl;
  final List<ParentPortfolioItem>? parentPortfolioItemIds;
  final bool? isParent;
  final String? shortId;
  final String? id;
  final String? object;
  final DateTime? createdAt;

  PortfolioItem({
    this.externalId,
    this.title,
    this.address,
    this.description,
    this.details,
    this.href,
    this.type,
    this.subType,
    this.explicit,
    this.durationMilliseconds,
    this.duration,
    this.viewCount,
    this.minAgeYears,
    this.externalUrls,
    this.externalImages,
    this.thumbnailUrl,
    this.status,
    this.attributions,
    this.accountId,
    this.updatedAt,
    this.connectorId,
    this.connectorSubId,
    this.playlistId,
    this.publishedAt,
    this.assetUrl,
    this.platformUrl,
    this.parentPortfolioItemIds,
    this.isParent,
    this.shortId,
    this.id,
    this.object,
    this.createdAt,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      externalId: json['external_id'],
      title: json['title'],
      address: json['address'],
      description: json['description'],
      details: json['details'],
      href: json['href'],
      type: json['type'],
      subType: json['sub_type'],
      explicit: json['explicit'],
      durationMilliseconds: json['duration_milliseconds'],
      duration: json['duration'],
      viewCount: json['view_count'],
      minAgeYears: json['min_age_years'],
      externalUrls: json['external_urls'] != null 
          ? List<String>.from(json['external_urls']) 
          : null,
      externalImages: json['external_images'] != null 
          ? List<ExternalImage>.from(
              json['external_images'].map((x) => ExternalImage.fromJson(x)))
          : null,
      thumbnailUrl: json['thumbnail_url'],
      status: json['status'],
      attributions: json['attributions'] != null 
          ? List<String>.from(json['attributions']) 
          : null,
      accountId: json['account_id'],
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      connectorId: json['connector_id'],
      connectorSubId: json['connector_sub_id'],
      playlistId: json['playlist_id'],
      publishedAt: json['published_at'] != null 
          ? DateTime.parse(json['published_at']) 
          : null,
      assetUrl: json['asset_url'],
      platformUrl: json['platform_url'],
      parentPortfolioItemIds: json['parent_portfolio_item_ids'] != null 
          ? List<ParentPortfolioItem>.from(
              json['parent_portfolio_item_ids'].map((x) => ParentPortfolioItem.fromJson(x)))
          : null,
      isParent: json['is_parent'],
      shortId: json['short_id'],
      id: json['id'],
      object: json['object'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
      'min_age_years': minAgeYears,
      'external_urls': externalUrls,
      'external_images': externalImages?.map((x) => x.toJson()).toList(),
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
      'parent_portfolio_item_ids': parentPortfolioItemIds?.map((x) => x.toJson()).toList(),
      'is_parent': isParent,
      'short_id': shortId,
      'id': id,
      'object': object,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class ParentPortfolioItem {
  final String? type;
  final String? id;
  final String? title;

  ParentPortfolioItem({
    this.type,
    this.id,
    this.title,
  });

  factory ParentPortfolioItem.fromJson(Map<String, dynamic> json) {
    return ParentPortfolioItem(
      type: json['type'],
      id: json['id'],
      title: json['title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'title': title,
    };
  }
}

class ExternalImage {
  final String? url;
  final int? width;
  final int? height;
  final String? ext;
  final bool? isImported;
  final DateTime? lastImportedAt;

  ExternalImage({
    this.url,
    this.width,
    this.height,
    this.ext,
    this.isImported,
    this.lastImportedAt,
  });

  factory ExternalImage.fromJson(Map<String, dynamic> json) {
    return ExternalImage(
      url: json['url'],
      width: json['width'],
      height: json['height'],
      ext: json['ext'],
      isImported: json['is_imported'],
      lastImportedAt: json['last_imported_at'] != null 
          ? DateTime.parse(json['last_imported_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'width': width,
      'height': height,
      'ext': ext,
      'is_imported': isImported,
      'last_imported_at': lastImportedAt?.toIso8601String(),
    };
  }
}