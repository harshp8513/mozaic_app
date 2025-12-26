class SearchContactModel {
  final String avatar;
  final String displayName;
  final String emailAddress;
  final bool lastPaymentAt;

  SearchContactModel({
    this.avatar = '',
    this.displayName = '',
    this.emailAddress = '',
    this.lastPaymentAt = false,
  });
}
