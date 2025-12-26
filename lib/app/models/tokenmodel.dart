class TokenModel {
  late String scope;
  late int expiresInTimestamp;
  late String expiresIn;
  late String idToken;
  late String accessToken;
  late String tokenType;
  String? refreshToken;

  TokenModel(
      {required this.scope,
      required this.expiresInTimestamp,
      required this.expiresIn,
      required this.idToken,
      required this.accessToken,
      required this.tokenType,
      this.refreshToken});

  TokenModel.fromJson(Map<String, dynamic> json) {
    scope = json['scope'];
    expiresInTimestamp = int.parse(json['expiresInTimestamp']);
    expiresIn = json['expiresIn'];
    idToken = json['idToken'];
    accessToken = json['accessToken'];
    tokenType = json['tokenType'];
    refreshToken = json['refreshToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['scope'] = scope;
    data['expiresInTimestamp'] = expiresInTimestamp;
    data['expiresIn'] = expiresIn;
    data['idToken'] = idToken;
    data['accessToken'] = accessToken;
    data['tokenType'] = tokenType;
    data['refreshToken'] = refreshToken;
    return data;
  }
}
