// // To parse this JSON data, do
// //
// //     final pendingPaymentModel = pendingPaymentModelFromJson(jsonString);
//
// import 'dart:convert';
//
// PendingPaymentModel pendingPaymentModelFromJson(String str) =>
//     PendingPaymentModel.fromJson(json.decode(str));
//
// String pendingPaymentModelToJson(PendingPaymentModel data) =>
//     json.encode(data.toJson());
//
// class PendingPaymentModel {
//   List<PendingPaymentListModel>? data;
//   int count;
//   dynamic page;
//   int totalCount;
//
//   PendingPaymentModel({
//     this.data,
//     this.count = 0,
//     this.page,
//     this.totalCount = 0,
//   });
//
//   factory PendingPaymentModel.fromJson(Map<String, dynamic> json) =>
//       PendingPaymentModel(
//         data: json['data'] == null
//             ? []
//             : List<PendingPaymentListModel>.from(
//                 json['data']!.map((x) => PendingPaymentListModel.fromJson(x))),
//         count: json['count'] ?? 0,
//         page: json['page'],
//         totalCount: json['total_count'] ?? 0,
//       );
//
//   Map<String, dynamic> toJson() => {
//         'data': data == null
//             ? []
//             : List<dynamic>.from(data!.map((x) => x.toJson())),
//         'count': count,
//         'page': page,
//         'total_count': totalCount,
//       };
// }
//
// class PendingPaymentListModel {
//   String personaId;
//   String knownName;
//   String email;
//   double amount;
//   String formattedAmount;
//   String accountId;
//   String avatarUrl;
//   dynamic shortId;
//   dynamic id;
//   DateTime? createdAt;
//
//   PendingPaymentListModel({
//     this.personaId = '',
//     this.knownName = '',
//     this.email = '',
//     this.amount = 0.0,
//     this.formattedAmount = '',
//     this.accountId = '',
//     this.avatarUrl = '',
//     this.shortId,
//     this.id,
//     this.createdAt,
//   });
//
//   factory PendingPaymentListModel.fromJson(Map<String, dynamic> json) =>
//       PendingPaymentListModel(
//         personaId: json['persona_id'] ?? '',
//         knownName: json['known_name'] ?? '',
//         email: json['email'] ?? '',
//         formattedAmount: json['formatted_amount'] ?? '',
//         amount: json['amount'] ?? 0.0,
//         accountId: json['account_id'] ?? '',
//         avatarUrl: json['avatar_url'] ?? '',
//         shortId: json['short_id'],
//         id: json['id'],
//         createdAt: json['created_at'] == null
//             ? null
//             : DateTime.parse(json['created_at']),
//       );
//
//   Map<String, dynamic> toJson() => {
//         'persona_id': personaId,
//         'known_name': knownName,
//         'formatted_amount': formattedAmount,
//         'email': email,
//         'amount': amount,
//         'account_id': accountId,
//         'avatar_url': avatarUrl,
//         'short_id': shortId,
//         'id': id,
//         'created_at': createdAt?.toIso8601String(),
//       };
// }

// To parse this JSON data, do
//
//     final pendingPaymentModel = pendingPaymentModelFromJson(jsonString);

import 'dart:convert';

PendingPaymentModel pendingPaymentModelFromJson(String str) =>
    PendingPaymentModel.fromJson(json.decode(str));

String pendingPaymentModelToJson(PendingPaymentModel data) =>
    json.encode(data.toJson());

class PendingPaymentModel {
  List<PendingPaymentListModel>? data;
  int count;
  int page;
  int totalCount;

  PendingPaymentModel({
    this.data,
    this.count = 0,
    this.page = 0,
    this.totalCount = 0,
  });

  factory PendingPaymentModel.fromJson(Map<String, dynamic> json) =>
      PendingPaymentModel(
        data: json['data'] == null
            ? []
            : List<PendingPaymentListModel>.from(
                json['data']!.map((x) => PendingPaymentListModel.fromJson(x))),
        count: json['count'] ?? 0,
        page: json['page'] ?? 0,
        totalCount: json['total_count'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'data': data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        'count': count,
        'page': page,
        'total_count': totalCount,
      };
}

class PendingPaymentListModel {
  String acceptanceStatus;
  String transactionId;
  From? from;
  From? to;
  dynamic memo;
  Amount? amount;
  Amount? originalAmount;
  String feeDirection;
  String direction;
  String status;
  String userId;
  String tenantId;
  dynamic walletTransactionId;
  List<Fee>? fees;
  String fundingId;
  String fundingType;
  dynamic messsage;
  PaymentProcessingDetails? paymentProcessingDetails;
  dynamic transferId;
  dynamic paymentCycleId;
  dynamic paymentSource;
  dynamic invoiceId;
  Amount? totalFees;
  String paymentDirection;
  dynamic walletKey;
  dynamic payoutId;
  String ledgerType;
  String shortId;
  String id;
  DateTime? createdAt;

  PendingPaymentListModel({
    this.acceptanceStatus = '',
    this.transactionId = '',
    this.from,
    this.to,
    this.memo,
    this.amount,
    this.originalAmount,
    this.feeDirection = '',
    this.direction = '',
    this.status = '',
    this.userId = '',
    this.tenantId = '',
    this.walletTransactionId,
    this.fees,
    this.fundingId = '',
    this.fundingType = '',
    this.messsage,
    this.paymentProcessingDetails,
    this.transferId,
    this.paymentCycleId,
    this.paymentSource,
    this.invoiceId,
    this.totalFees,
    this.paymentDirection = '',
    this.walletKey,
    this.payoutId,
    this.ledgerType = '',
    this.shortId = '',
    this.id = '',
    this.createdAt,
  });

  factory PendingPaymentListModel.fromJson(Map<String, dynamic> json) =>
      PendingPaymentListModel(
        acceptanceStatus: json['acceptance_status'] ?? '',
        transactionId: json['transaction_id'] ?? '',
        from: json['from'] == null ? null : From.fromJson(json['from']),
        to: json['to'] == null ? null : From.fromJson(json['to']),
        memo: json['memo'],
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        originalAmount: json['original_amount'] == null
            ? null
            : Amount.fromJson(json['original_amount']),
        feeDirection: json['fee_direction'] ?? '',
        direction: json['direction'] ?? '',
        status: json['status'] ?? '',
        userId: json['user_id'] ?? '',
        tenantId: json['tenant_id'] ?? '',
        walletTransactionId: json['wallet_transaction_id'],
        fees: json['Fees'] == null
            ? []
            : List<Fee>.from(json['Fees']!.map((x) => Fee.fromJson(x))),
        fundingId: json['funding_id'] ?? '',
        fundingType: json['funding_type'] ?? '',
        messsage: json['messsage'],
        paymentProcessingDetails: json['payment_processing_details'] == null
            ? null
            : PaymentProcessingDetails.fromJson(
                json['payment_processing_details']),
        transferId: json['transfer_id'],
        paymentCycleId: json['payment_cycle_id'],
        paymentSource: json['payment_source'],
        invoiceId: json['invoice_id'],
        totalFees: json['total_fees'] == null
            ? null
            : Amount.fromJson(json['total_fees']),
        paymentDirection: json['payment_direction'] ?? '',
        walletKey: json['wallet_key'],
        payoutId: json['payout_id'],
        ledgerType: json['ledger_type'] ?? '',
        shortId: json['short_id'] ?? '',
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'acceptance_status': acceptanceStatus,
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
        'payment_cycle_id': paymentCycleId,
        'payment_source': paymentSource,
        'invoice_id': invoiceId,
        'total_fees': totalFees?.toJson(),
        'payment_direction': paymentDirection,
        'wallet_key': walletKey,
        'payout_id': payoutId,
        'ledger_type': ledgerType,
        'short_id': shortId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}

class Amount {
  String currency;
  dynamic walletId;
  double quantity;
  String formattedQuantity;

  Amount({
    this.currency = '',
    this.walletId,
    this.quantity = 0.0,
    this.formattedQuantity = '',
  });

  factory Amount.fromJson(Map<String, dynamic> json) => Amount(
        currency: json['currency'] ?? '',
        walletId: json['wallet_id'],
        quantity: json['quantity'] ?? 0.0,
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
  int order;
  dynamic type;
  Amount? amount;
  String memo;
  dynamic externalId;

  Fee({
    this.order = 0,
    this.type,
    this.amount,
    this.memo = '',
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
  String email;
  String phone;
  String name;
  String personaId;
  String userId;
  String userAccountId;
  dynamic shortId;
  String id;
  DateTime? createdAt;

  From({
    this.handle,
    this.email = '',
    this.phone = '',
    this.name = '',
    this.personaId = '',
    this.userId = '',
    this.userAccountId = '',
    this.shortId,
    this.id = '',
    this.createdAt,
  });

  factory From.fromJson(Map<String, dynamic> json) => From(
        handle: json['handle'],
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        name: json['name'] ?? '',
        personaId: json['persona_id'] ?? '',
        userId: json['user_id'] ?? '',
        userAccountId: json['user_account_id'] ?? '',
        shortId: json['short_id'],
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
        'user_account_id': userAccountId,
        'short_id': shortId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}

class PaymentProcessingDetails {
  dynamic amountSubmitted;
  dynamic payeeTransactionFee;
  dynamic netAmount;
  dynamic amountPaid;
  dynamic last4CardDigits;
  dynamic accountNumber;
  dynamic accountRouting;
  dynamic paymentProviderRefCode;
  dynamic debitDate;
  dynamic clearingDate;
  dynamic valueDate;
  dynamic paymentMethod;
  String direction;
  dynamic providerAccount;
  dynamic internalNumber;
  dynamic externalId;
  dynamic payeeInternalId;
  dynamic status;
  dynamic cardBrand;
  dynamic accountingFrom;
  dynamic accountingTo;
  dynamic shortId;
  dynamic id;
  DateTime? createdAt;

  PaymentProcessingDetails({
    this.amountSubmitted,
    this.payeeTransactionFee,
    this.netAmount,
    this.amountPaid,
    this.last4CardDigits,
    this.accountNumber,
    this.accountRouting,
    this.paymentProviderRefCode,
    this.debitDate,
    this.clearingDate,
    this.valueDate,
    this.paymentMethod,
    this.direction = '',
    this.providerAccount,
    this.internalNumber,
    this.externalId,
    this.payeeInternalId,
    this.status,
    this.cardBrand,
    this.accountingFrom,
    this.accountingTo,
    this.shortId,
    this.id,
    this.createdAt,
  });

  factory PaymentProcessingDetails.fromJson(Map<String, dynamic> json) =>
      PaymentProcessingDetails(
        amountSubmitted: json['amount_submitted'],
        payeeTransactionFee: json['payee_transaction_fee'],
        netAmount: json['net_amount'],
        amountPaid: json['amount_paid'],
        last4CardDigits: json['Last4CardDigits'],
        accountNumber: json['account_number'],
        accountRouting: json['account_routing'],
        paymentProviderRefCode: json['payment_provider_ref_code'],
        debitDate: json['debit_date'],
        clearingDate: json['clearing_date'],
        valueDate: json['value_date'],
        paymentMethod: json['payment_method'],
        direction: json['direction'] ?? '',
        providerAccount: json['provider_account'],
        internalNumber: json['internal_number'],
        externalId: json['external_id'],
        payeeInternalId: json['payee_internal_id'],
        status: json['status'],
        cardBrand: json['card_brand'],
        accountingFrom: json['accounting_from'],
        accountingTo: json['accounting_to'],
        shortId: json['short_id'],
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
        'Last4CardDigits': last4CardDigits,
        'account_number': accountNumber,
        'account_routing': accountRouting,
        'payment_provider_ref_code': paymentProviderRefCode,
        'debit_date': debitDate,
        'clearing_date': clearingDate,
        'value_date': valueDate,
        'payment_method': paymentMethod,
        'direction': direction,
        'provider_account': providerAccount,
        'internal_number': internalNumber,
        'external_id': externalId,
        'payee_internal_id': payeeInternalId,
        'status': status,
        'card_brand': cardBrand,
        'accounting_from': accountingFrom,
        'accounting_to': accountingTo,
        'short_id': shortId,
        'id': id,
        'created_at': createdAt?.toIso8601String(),
      };
}
