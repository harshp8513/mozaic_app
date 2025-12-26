class FundingSourceModel {
  DateTime? chargedAt;
  DateTime? estimatedCompletedAt;
  double riskScore;
  bool hasAdminHold;
  int status;
  String statusDesc;
  String statementDesc;
  String memo;
  String mspExtId;
  String mspName;
  String orchestrationId;
  FundingSourceDetails? fundingSource;
  String balanceId;
  double amount;
  double fees;
  String balanceType;
  String externalId;
  String fundingLink;
  String shortId;
  String id;
  String object;
  DateTime? createdAt;

  FundingSourceModel({
    this.chargedAt,
    this.estimatedCompletedAt,
    this.riskScore = 0.0,
    this.hasAdminHold = false,
    this.status = 0,
    this.statusDesc = '',
    this.statementDesc = '',
    this.memo = '',
    this.mspExtId = '',
    this.mspName = '',
    this.orchestrationId = '',
    this.fundingSource,
    this.balanceId = '',
    this.amount = 0.0,
    this.fees = 0.0,
    this.balanceType = '',
    this.externalId = '',
    this.fundingLink = '',
    this.shortId = '',
    this.id = '',
    this.object = '',
    this.createdAt,
  });

  factory FundingSourceModel.fromJson(Map<String, dynamic> json) {
    return FundingSourceModel(
      chargedAt: json['charged_at'] != null && json['charged_at'] != "0001-01-01T00:00:00"
          ? DateTime.parse(json['charged_at'])
          : null,
      estimatedCompletedAt: json['estimated_completed_at'] != null && json['estimated_completed_at'] != "0001-01-01T00:00:00"
          ? DateTime.parse(json['estimated_completed_at'])
          : null,
      riskScore: json['risk_score'] ?? 0.0,
      hasAdminHold: json['has_admin_hold'] ?? false,
      status: json['status'] ?? 0,
      statusDesc: json['status_desc'] ?? '',
      statementDesc: json['statement_desc'] ?? '',
      memo: json['memo'] ?? '',
      mspExtId: json['msp_ext_id'] ?? '',
      mspName: json['msp_name'] ?? '',
      orchestrationId: json['orchestration_id'] ?? '',
      fundingSource: json['funding_source'] != null
          ? FundingSourceDetails.fromJson(json['funding_source'])
          : null,
      balanceId: json['balance_id'] ?? '',
      amount: json['amount'] ?? 0.0,
      fees: json['fees'] ?? 0.0,
      balanceType: json['balance_type'] ?? '',
      externalId: json['external_id'] ?? '',
      fundingLink: json['funding_link'] ?? '',
      shortId: json['short_id'] ?? '',
      id: json['id'] ?? '',
      object: json['object'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}

class FundingSourceDetails {
  String fundingType;
  String fundingTypeId;
  String paymentMethodId;
  String balanceId;
  ReceivingAccountInfo? receivingAccountInfo;
  String tipLink;
  String invoiceId;

  FundingSourceDetails({
    this.fundingType = '',
    this.fundingTypeId = '',
    this.paymentMethodId = '',
    this.balanceId = '',
    this.receivingAccountInfo,
    this.tipLink = '',
    this.invoiceId = '',
  });

  factory FundingSourceDetails.fromJson(Map<String, dynamic> json) {
    return FundingSourceDetails(
      fundingType: json['funding_type'] ?? '',
      fundingTypeId: json['funding_type_id'] ?? '',
      paymentMethodId: json['payment_method_id'] ?? '',
      balanceId: json['balance_id'] ?? '',
      receivingAccountInfo: json['receiving_account_info'] != null
          ? ReceivingAccountInfo.fromJson(json['receiving_account_info'])
          : null,
      tipLink: json['tip_link'] ?? '',
      invoiceId: json['invoice_id'] ?? '',
    );
  }
}

class ReceivingAccountInfo {
  String accountNumber;
  String routingNumber;
  String swiftCode;
  String bankName;
  String firstName;
  String lastName;
  String email;
  String reference;
  String sourceId;
  String accountHolderName;
  String accountType;

  ReceivingAccountInfo({
    this.accountNumber = '',
    this.routingNumber = '',
    this.swiftCode = '',
    this.bankName = '',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.reference = '',
    this.sourceId = '',
    this.accountHolderName = '',
    this.accountType = '',
  });

  factory ReceivingAccountInfo.fromJson(Map<String, dynamic> json) {
    return ReceivingAccountInfo(
      accountNumber: json['account_number'] ?? '',
      routingNumber: json['routing_number'] ?? '',
      swiftCode: json['swift_code'] ?? '',
      bankName: json['bank_name'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      reference: json['reference'] ?? '',
      sourceId: json['source_id'] ?? '',
      accountHolderName: json['account_holder_name'] ?? '',
      accountType: json['account_type'] ?? '',
    );
  }
}