// To parse this JSON data, do
//
//     final invitationModel = invitationModelFromJson(jsonString);

import 'dart:convert';

List<InvitationModel> invitationModelFromJson(String str) =>
    List<InvitationModel>.from(
        json.decode(str).map((x) => InvitationModel.fromJson(x)));

String invitationModelToJson(List<InvitationModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InvitationModel {
  String? transactionId;
  From? from;
  From? to;
  String? memo;
  Amount? amount;
  Amount? originalAmount;
  String? feeDirection;
  String? direction;
  String? status;
  String? userId;
  String? tenantId;
  dynamic walletTransactionId;
  List<Fee>? fees;
  String? fundingId;
  String? fundingType;
  dynamic messsage;
  PaymentProcessingDetails? paymentProcessingDetails;
  dynamic transferId;
  String? id;
  DateTime? createdAt;

  InvitationModel({
    this.transactionId,
    this.from,
    this.to,
    this.memo,
    this.amount,
    this.originalAmount,
    this.feeDirection,
    this.direction,
    this.status,
    this.userId,
    this.tenantId,
    this.walletTransactionId,
    this.fees,
    this.fundingId,
    this.fundingType,
    this.messsage,
    this.paymentProcessingDetails,
    this.transferId,
    this.id,
    this.createdAt,
  });

  factory InvitationModel.fromJson(Map<String, dynamic> json) =>
      InvitationModel(
        transactionId: json['transaction_id'] ?? '',
        from: json['from'] == null ? null : From.fromJson(json['from']),
        to: json['to'] == null ? null : From.fromJson(json['to']),
        memo: json['memo'] ?? '',
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        originalAmount: json['original_amount'] == null
            ? null
            : Amount.fromJson(json['original_amount']),
        feeDirection: json['fee_direction'] ?? '',
        direction: json['direction'] ?? '',
        status: json['status'] ?? '',
        userId: json['user_id'] ?? '',
        tenantId: json['tenant_id'] ?? '',
        walletTransactionId: json['wallet_transaction_id'] ?? '',
        fees: json['Fees'] == null
            ? []
            : List<Fee>.from(json['Fees']!.map((x) => Fee.fromJson(x))),
        fundingId: json['funding_id'] ?? '',
        fundingType: json['funding_type'] ?? '',
        messsage: json['messsage'] ?? '',
        paymentProcessingDetails: json['payment_processing_details'] == null
            ? null
            : PaymentProcessingDetails.fromJson(
                json['payment_processing_details']),
        transferId: json['transfer_id'] ?? '',
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'transaction_id': transactionId,
        'from': from?.toJson(),
        'to': to?.toJson(),
        'memo': memo,
        'amount': amount?.toJson(),
        'original_amount': originalAmount?.toJson(),
        'fee_direction': feeDirection,
        'direction': direction,
        'status': status,
        'user_id': userId,
        'tenant_id': tenantId,
        'wallet_transaction_id': walletTransactionId,
        'Fees': fees == null
            ? []
            : List<dynamic>.from(fees!.map((x) => x.toJson())),
        'funding_id': fundingId,
        'funding_type': fundingType,
        'messsage': messsage,
        'payment_processing_details': paymentProcessingDetails?.toJson(),
        'transfer_id': transferId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}

class Amount {
  String? currency;
  dynamic walletId;
  double? quantity;

  Amount({
    this.currency,
    this.walletId,
    this.quantity,
  });

  factory Amount.fromJson(Map<String, dynamic> json) => Amount(
        currency: json['currency'] ?? '',
        walletId: json['wallet_id'] ?? '',
        quantity: json['quantity']?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'wallet_id': walletId,
        'quantity': quantity,
      };
}

class Fee {
  int? order;
  dynamic type;
  Amount? amount;
  String? memo;
  dynamic externalId;

  Fee({
    this.order,
    this.type,
    this.amount,
    this.memo,
    this.externalId,
  });

  factory Fee.fromJson(Map<String, dynamic> json) => Fee(
        order: json['order'] ?? 0,
        type: json['type'] ?? '',
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        memo: json['memo'] ?? '',
        externalId: json['external_id'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'order': order,
        'type': type,
        'amount': amount?.toJson(),
        'memo': memo,
        'external_id': externalId,
      };
}

class From {
  dynamic handle;
  String? email;
  String? phone;
  String? name;
  String? personaId;
  String? userId;
  String? id;
  DateTime? createdAt;

  From({
    this.handle,
    this.email,
    this.phone,
    this.name,
    this.personaId,
    this.userId,
    this.id,
    this.createdAt,
  });

  factory From.fromJson(Map<String, dynamic> json) => From(
        handle: json['handle'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        name: json['name'] ?? '',
        personaId: json['persona_id'] ?? '',
        userId: json['user_id'] ?? '',
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'handle': handle,
        'email': email,
        'phone': phone,
        'name': name,
        'persona_id': personaId,
        'user_id': userId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}

class PaymentProcessingDetails {
  dynamic amountSubmitted;
  dynamic payeeTransactionFee;
  dynamic netAmount;
  dynamic amountPaid;
  dynamic accountNumber;
  dynamic accountRouting;
  String? paymentProviderRefCode;
  DateTime? debitDate;
  DateTime? valueDate;
  dynamic paymentMethod;
  String? direction;
  dynamic providerAccount;
  String? internalNumber;
  String? externalId;
  String? payeeInternalId;
  dynamic id;
  DateTime? createdAt;

  PaymentProcessingDetails({
    this.amountSubmitted,
    this.payeeTransactionFee,
    this.netAmount,
    this.amountPaid,
    this.accountNumber,
    this.accountRouting,
    this.paymentProviderRefCode,
    this.debitDate,
    this.valueDate,
    this.paymentMethod,
    this.direction,
    this.providerAccount,
    this.internalNumber,
    this.externalId,
    this.payeeInternalId,
    this.id,
    this.createdAt,
  });

  factory PaymentProcessingDetails.fromJson(Map<String, dynamic> json) =>
      PaymentProcessingDetails(
        amountSubmitted: json['amount_submitted'] ?? '',
        payeeTransactionFee: json['payee_transaction_fee'] ?? '',
        netAmount: json['net_amount'],
        amountPaid: json['amount_paid'],
        accountNumber: json['account_number'],
        accountRouting: json['account_routing'],
        paymentProviderRefCode: json['payment_provider_ref_code'] ?? '',
        debitDate: json['debit_date'] == null
            ? null
            : DateTime.parse(json['debit_date']),
        valueDate: json['value_date'] == null
            ? null
            : DateTime.parse(json['value_date']),
        paymentMethod: json['payment_method'],
        direction: json['direction'] ?? '',
        providerAccount: json['provider_account'],
        internalNumber: json['internal_number'] ?? '',
        externalId: json['external_id'] ?? '',
        payeeInternalId: json['payee_internal_id'] ?? '',
        id: json['id'],
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'amount_submitted': amountSubmitted,
        'payee_transaction_fee': payeeTransactionFee,
        'net_amount': netAmount,
        'amount_paid': amountPaid,
        'account_number': accountNumber,
        'account_routing': accountRouting,
        'payment_provider_ref_code': paymentProviderRefCode,
        'debit_date': debitDate?.toIso8601String(),
        'value_date': valueDate?.toIso8601String(),
        'payment_method': paymentMethod,
        'direction': direction,
        'provider_account': providerAccount,
        'internal_number': internalNumber,
        'external_id': externalId,
        'payee_internal_id': payeeInternalId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}
