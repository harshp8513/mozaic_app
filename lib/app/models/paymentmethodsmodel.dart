class PaymentWallet {
  String? key;
  String? userId;
  String? accountId;
  bool? enabled;
  bool? supportsPayouts;
  bool? supportsPayments;
  String? externalAccountId;
  String? authToken;
  List<PayoutMethods>? payoutMethods;
  List<PaymentMethods>? paymentMethods;
  String? id;
  String? createdAt;

  PaymentWallet(
      {this.key,
      this.userId,
      this.accountId,
      this.enabled,
      this.supportsPayouts,
      this.supportsPayments,
      this.externalAccountId,
      this.authToken,
      this.payoutMethods,
      this.paymentMethods,
      this.id,
      this.createdAt});

  PaymentWallet.fromJson(Map<String, dynamic> json) {
    key = json['key'] ?? '';
    userId = json['user_id'] ?? '';
    accountId = json['account_id'] ?? '';
    enabled = json['enabled'] ?? false;
    supportsPayouts = json['supports_payouts'] ?? false;
    supportsPayments = json['supports_payments'] ?? false;
    externalAccountId = json['external_account_id'] ?? '';
    authToken = json['auth_token'] ?? '';
    if (json['payout_methods'] != null) {
      payoutMethods = <PayoutMethods>[];
      json['payout_methods'].forEach((v) {
        payoutMethods!.add(PayoutMethods.fromJson(v));
      });
    }
    if (json['payment_methods'] != null) {
      paymentMethods = <PaymentMethods>[];
      json['payment_methods'].forEach((v) {
        paymentMethods!.add(PaymentMethods.fromJson(v));
      });
    }
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['user_id'] = userId;
    data['account_id'] = accountId;
    data['enabled'] = enabled;
    data['supports_payouts'] = supportsPayouts;
    data['supports_payments'] = supportsPayments;
    data['external_account_id'] = externalAccountId;
    data['auth_token'] = authToken;
    if (payoutMethods != null) {
      data['payout_methods'] = payoutMethods!.map((v) => v.toJson()).toList();
    }
    if (paymentMethods != null) {
      data['payment_methods'] = paymentMethods!.map((v) => v.toJson()).toList();
    }
    data['id'] = id;
    data['created_at'] = createdAt;
    return data;
  }
}

class PayoutMethods {
  String? externalId;
  String? payoutMethodType;
  bool? defaultForCurrency;
  String? lastFour;
  String? brand;
  String? accountNumber;
  String? routingNumber;
  String? cvv;
  Exp? exp;
  String? accountHolderName;
  String? accountBankName;
  String? verificationStatus;

  PayoutMethods({
    this.externalId,
    this.payoutMethodType,
    this.defaultForCurrency,
    this.lastFour,
    this.brand,
    this.accountNumber,
    this.routingNumber,
    this.cvv,
    this.exp,
    this.accountHolderName,
    this.accountBankName,
    this.verificationStatus,
  });

  PayoutMethods.fromJson(Map<String, dynamic> json) {
    externalId = json['external_id'] ?? '';
    payoutMethodType = json['payout_method_type'] ?? '';
    defaultForCurrency = json['default_for_currency'] ?? false;
    lastFour = json['last_four'] ?? '';
    brand = json['brand'] ?? '';
    accountNumber = json['account_number'] ?? '';
    routingNumber = json['routing_number'] ?? '';
    cvv = json['cvv'] ?? '';
    exp = json['exp'] != null ? Exp.fromJson(json['exp']) : null;
    accountHolderName = json['account_holder_name'] ?? '';
    accountBankName = json['account_bank_name'] ?? '';
    verificationStatus = json['verification_status'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['external_id'] = externalId;
    data['payout_method_type'] = payoutMethodType;
    data['default_for_currency'] = defaultForCurrency;
    data['last_four'] = lastFour;
    data['brand'] = brand;
    data['account_number'] = accountNumber;
    data['routing_number'] = routingNumber;
    data['cvv'] = cvv;
    if (exp != null) {
      data['exp'] = exp!.toJson();
    }
    data['account_holder_name'] = accountHolderName;
    data['account_bank_name'] = accountBankName;
    data['verification_status'] = verificationStatus;
    return data;
  }
}

class Exp {
  int? month;
  int? year;

  Exp({this.month, this.year});

  Exp.fromJson(Map<String, dynamic> json) {
    month = json['month'] ?? 0;
    year = json['year'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['month'] = month;
    data['year'] = year;
    return data;
  }
}

class PaymentMethods {
  String? externalId;
  String? name;
  String? paymentMethodType;
  String? lastFour;
  String? brand;
  String? accountHolderType;
  Exp? exp;
  bool? defaultForCurrency;
  String? id;
  String? createdAt;
  String? accountBankName;
  String? verificationStatus;

  PaymentMethods(
      {this.externalId,
      this.name,
      this.paymentMethodType,
      this.lastFour,
      this.brand,
      this.accountHolderType,
      this.exp,
      this.defaultForCurrency,
      this.id,
      this.createdAt,
      this.verificationStatus,
      this.accountBankName});

  PaymentMethods.fromJson(Map<String, dynamic> json) {
    externalId = json['external_id'] ?? '';
    name = json['name'] ?? '';
    paymentMethodType = json['payment_method_type'] ?? '';
    lastFour = json['last_four'] ?? '';
    brand = json['brand'] ?? '';
    accountHolderType = json['account_holder_type'] ?? '';
    exp = json['exp'] != null ? Exp.fromJson(json['exp']) : null;
    defaultForCurrency = json['default_for_currency'] ?? false;
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
    accountBankName = json['account_bank_name'] ?? '';
    verificationStatus = json['verification_status'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['external_id'] = externalId;
    data['name'] = name;
    data['payment_method_type'] = paymentMethodType;
    data['last_four'] = lastFour;
    data['brand'] = brand;
    data['account_holder_type'] = accountHolderType;
    if (exp != null) {
      data['exp'] = exp!.toJson();
    }
    data['default_for_currency'] = defaultForCurrency;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['account_bank_name'] = accountBankName;
    data['verification_status'] = verificationStatus;
    return data;
  }
}

// class PaymentMethods {
//   String? externalId;
//   String? name;
//   String? paymentMethodType;
//   String? lastFour;
//   String? brand;
//   String? accountHolderType;
//   int? expMonth;
//   int? expYear;
//   bool? defaultForCurrency;
//   String? id;
//   String? createdAt;
//
//   // "external_id": "string",
//   // "name": "string",
//   // "payment_method_type": "string",
//   // "last_four": "string",
//   // "brand": "string",
//   // "account_holder_type": "string",
//   // "exp": {
//   //   "month": 0,
//   //   "year": 0
//   // },
//   // "default_for_currency": true,
//   // "id": "string",
//   // "created_at": "2024-04-29T05:24:57.927Z"
//
//   PaymentMethods({
//     this.externalId,
//     this.name,
//     this.paymentMethodType,
//     this.lastFour,
//     this.brand,
//     this.accountHolderType,
//     this.expMonth,
//     this.expYear,
//     this.defaultForCurrency,
//     this.id,
//     this.createdAt,
//   });
//
//   PaymentMethods.fromJson(Map<String, dynamic> json) {
//     externalId = json['external_id'];
//     name = json['name'];
//     paymentMethodType = json['payment_method_type'];
//     lastFour = json['last_four'];
//     brand = json['brand'];
//     accountHolderType = json['account_holder_type'];
//     expMonth = json['exp']['month'];
//     expYear = json['exp']['year'];
//     defaultForCurrency = json['default_for_currency'];
//     id = json['id'];
//     createdAt = json['created_at'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['external_id'] = externalId;
//     data['name'] = name;
//     data['payment_method_type'] = paymentMethodType;
//     data['last_four'] = lastFour;
//     data['brand'] = brand;
//     data['account_holder_type'] = accountHolderType;
//     data['exp']['month'] = expMonth;
//     data['exp']['year'] = expYear;
//     data['default_for_currency'] = defaultForCurrency;
//     data['id'] = id;
//     data['created_at'] = createdAt;
//     return data;
//   }
// }
