import 'portfolio_item.dart';

class PortfolioResponse {
  final List<PortfolioItem>? data;
  final int? count;
  final int? page;
  final int? totalCount;
  final String? continuationToken;
  final String? object;

  PortfolioResponse({
    this.data,
    this.count,
    this.page,
    this.totalCount,
    this.continuationToken,
    this.object,
  });

  factory PortfolioResponse.fromJson(Map<String, dynamic> json) {
    return PortfolioResponse(
      data: json['data'] != null
          ? List<PortfolioItem>.from(
              json['data'].map((x) => PortfolioItem.fromJson(x)))
          : null,
      count: json['count'],
      page: json['page'],
      totalCount: json['total_count'],
      continuationToken: json['continuation_token'],
      object: json['object'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data?.map((x) => x.toJson()).toList(),
      'count': count,
      'page': page,
      'total_count': totalCount,
      'continuation_token': continuationToken,
      'object': object,
    };
  }
}

