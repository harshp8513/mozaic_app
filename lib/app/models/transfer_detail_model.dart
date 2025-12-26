// To parse this JSON data, do
//
//     final transferDetailModel = transferDetailModelFromJson(jsonString);

import 'dart:convert';

TransferDetailModel transferDetailModelFromJson(String str) => TransferDetailModel.fromJson(json.decode(str));

String transferDetailModelToJson(TransferDetailModel data) => json.encode(data.toJson());

class TransferDetailModel {
  String? transactionId;
  From? from;
  From? to;
  dynamic memo;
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
  dynamic paymentProcessingDetails;
  dynamic transferId;
  dynamic paymentCycleId;
  dynamic invoiceId;
  String? id;
  DateTime? createdAt;

  TransferDetailModel({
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
    this.paymentCycleId,
    this.invoiceId,
    this.id,
    this.createdAt,
  });

  factory TransferDetailModel.fromJson(Map<String, dynamic> json) => TransferDetailModel(
        transactionId: json['transaction_id'] ?? '',
        from: json['from'] == null ? null : From.fromJson(json['from']),
        to: json['to'] == null ? null : From.fromJson(json['to']),
        memo: json['memo'] ?? '',
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        originalAmount: json['original_amount'] == null ? null : Amount.fromJson(json['original_amount']),
        feeDirection: json['fee_direction'] ?? '',
        direction: json['direction'] ?? '',
        status: json['status'] ?? '',
        userId: json['user_id'] ?? '',
        tenantId: json['tenant_id'] ?? '',
        walletTransactionId: json['wallet_transaction_id'],
        fees: json['Fees'] == null ? [] : List<Fee>.from(json['Fees']!.map((x) => Fee.fromJson(x))),
        fundingId: json['funding_id'] ?? '',
        fundingType: json['funding_type'] ?? '',
        messsage: json['messsage'],
        paymentProcessingDetails: json['payment_processing_details'],
        transferId: json['transfer_id'],
        paymentCycleId: json['payment_cycle_id'],
        invoiceId: json['invoice_id'],
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at']),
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
        'Fees': fees == null ? [] : List<dynamic>.from(fees!.map((x) => x.toJson())),
        'funding_id': fundingId,
        'funding_type': fundingType,
        'messsage': messsage,
        'payment_processing_details': paymentProcessingDetails,
        'transfer_id': transferId,
        'payment_cycle_id': paymentCycleId,
        'invoice_id': invoiceId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}

class Amount {
  String? currency;
  dynamic walletId;
  double? quantity;
  String? formattedQuantity;

  Amount({
    this.currency,
    this.walletId,
    this.quantity,
    this.formattedQuantity,
  });

  factory Amount.fromJson(Map<String, dynamic> json) => Amount(
        currency: json['currency'] ?? '',
        walletId: json['wallet_id'],
        quantity: json['quantity']?.toDouble(),
        formattedQuantity: json['localized_formatted_quantity'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'wallet_id': walletId,
        'quantity': quantity,
        'formatted_quantity': formattedQuantity,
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
        type: json['type'],
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        memo: json['memo'] ?? '',
        externalId: json['external_id'],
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
  dynamic userAccountId;
  String? id;
  DateTime? createdAt;

  From({
    this.handle,
    this.email,
    this.phone,
    this.name,
    this.personaId,
    this.userId,
    this.userAccountId,
    this.id,
    this.createdAt,
  });

  factory From.fromJson(Map<String, dynamic> json) => From(
        handle: json['handle'],
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        name: json['name'] ?? '',
        personaId: json['persona_id'] ?? '',
        userId: json['user_id'] ?? '',
        userAccountId: json['user_account_id'],
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'handle': handle,
        'email': email,
        'phone': phone,
        'name': name,
        'persona_id': personaId,
        'user_id': userId,
        'user_account_id': userAccountId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}
