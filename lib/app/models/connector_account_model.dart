import 'package:get/get.dart';

class ExternalImage {
  final String? url;
  final int width;
  final int height;
  final String? ext;
  final bool isImported;
  final DateTime lastImportedAt;

  ExternalImage({
    this.url,
    this.width = 0,
    this.height = 0,
    this.ext,
    this.isImported = false,
    required this.lastImportedAt,
  });

  factory ExternalImage.fromJson(Map<String, dynamic> json) {
    return ExternalImage(
      url: json['url'],
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      ext: json['ext'],
      isImported: json['is_imported'] ?? false,
      lastImportedAt: json['last_imported_at'] != null
          ? DateTime.parse(json['last_imported_at'])
          : DateTime(1, 1, 1),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'width': width,
      'height': height,
      'ext': ext,
      'is_imported': isImported,
      'last_imported_at': lastImportedAt.toIso8601String(),
    };
  }
}

class ConnectorAccount {
  final String accountId;
  final String? remoteAccountId;
  final String? redirectUri;
  final String? channelId;
  final String provider;
  final String title;
  final List<ExternalImage> externalImages;
  final String? shortId;
  final String id;
  final String object;
  final DateTime createdAt;
  
  // Observable properties for reactive UI
  final RxBool isConnected = true.obs;
  final RxBool isLoading = false.obs;

  ConnectorAccount({
    required this.accountId,
    this.remoteAccountId,
    this.redirectUri,
    this.channelId,
    required this.provider,
    required this.title,
    required this.externalImages,
    this.shortId,
    required this.id,
    required this.object,
    required this.createdAt,
  });

  factory ConnectorAccount.fromJson(Map<String, dynamic> json) {
    return ConnectorAccount(
      accountId: json['account_id'] ?? '',
      remoteAccountId: json['remote_account_id'],
      redirectUri: json['redirect_uri'],
      channelId: json['channel_id'],
      provider: json['provider'] ?? '',
      title: json['title'] ?? '',
      externalImages: (json['external_images'] as List?)
          ?.map((e) => ExternalImage.fromJson(e))
          .toList() ?? [],
      shortId: json['short_id'],
      id: json['id'] ?? '',
      object: json['object'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_id': accountId,
      'remote_account_id': remoteAccountId,
      'redirect_uri': redirectUri,
      'channel_id': channelId,
      'provider': provider,
      'title': title,
      'external_images': externalImages.map((e) => e.toJson()).toList(),
      'short_id': shortId,
      'id': id,
      'object': object,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper method to get the primary image URL
  String? get primaryImageUrl {
    return externalImages.isNotEmpty && externalImages.first.url != null
        ? externalImages.first.url
        : null;
  }
  
  // Helper method to check if this is a YouTube account
  bool get isYouTube => provider.toLowerCase() == 'youtube';
}

class ConnectorAccountResponse {
  final List<ConnectorAccount> accounts;
  
  ConnectorAccountResponse({
    required this.accounts,
  });
  
  factory ConnectorAccountResponse.fromJson(Map<String, dynamic> json) {
    return ConnectorAccountResponse(
      accounts: (json['data'] as List?)
          ?.map((e) => ConnectorAccount.fromJson(e))
          .toList() ?? [],
    );
  }
  
  factory ConnectorAccountResponse.fromJsonList(List<dynamic> jsonList) {
    return ConnectorAccountResponse(
      accounts: jsonList.map((e) => ConnectorAccount.fromJson(e)).toList(),
    );
  }
}