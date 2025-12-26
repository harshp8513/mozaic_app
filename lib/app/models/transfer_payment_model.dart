// To parse this JSON data, do
//
//     final transferPaymentModel = transferPaymentModelFromJson(jsonString);

import 'dart:convert';

import 'package:intl/intl.dart';

TransferPaymentModel transferPaymentModelFromJson(String str) =>
    TransferPaymentModel.fromJson(json.decode(str));

String transferPaymentModelToJson(TransferPaymentModel data) =>
    json.encode(data.toJson());

class TransferPaymentModel {
  List<TransferPaymentListModel>? data;
  int count;
  int page;
  int totalCount;

  TransferPaymentModel({
    this.data,
    this.count = 0,
    this.page = 0,
    this.totalCount = 0,
  });

  factory TransferPaymentModel.fromJson(Map<String, dynamic> json) =>
      TransferPaymentModel(
        data: json['data'] == null
            ? []
            : List<TransferPaymentListModel>.from(
                json['data']!.map((x) => TransferPaymentListModel.fromJson(x))),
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

class TransferPaymentListModel {
  String accountId;
  Amount? transferAmount;
  dynamic transactionId;
  dynamic from;
  dynamic to;
  dynamic memo;
  Amount? amount;
  dynamic originalAmount;
  String feeDirection;
  String direction;
  String status;
  String userStatus;
  dynamic userId;
  dynamic tenantId;
  String walletTransactionId;
  dynamic fees;
  dynamic fundingId;
  String fundingType;
  String messsage;
  PaymentProcessingDetails? paymentProcessingDetails;
  String transferId;
  dynamic paymentCycleId;
  dynamic paymentSource;
  dynamic invoiceId;
  dynamic totalFees;
  String paymentDirection;
  String walletKey;
  String payoutId;
  String ledgerType;
  String shortId;
  String id;
  DateTime? createdAt;
  String transactionDate;
  String transactionTime;

  TransferPaymentListModel({
    this.accountId = '',
    this.transferAmount,
    this.transactionId,
    this.from,
    this.to,
    this.memo,
    this.amount,
    this.originalAmount,
    this.feeDirection = '',
    this.direction = '',
    this.status = '',
    this.userStatus = '',
    this.userId,
    this.tenantId,
    this.walletTransactionId = '',
    this.fees,
    this.fundingId,
    this.fundingType = '',
    this.messsage = '',
    this.paymentProcessingDetails,
    this.transferId = '',
    this.paymentCycleId,
    this.paymentSource,
    this.invoiceId,
    this.totalFees,
    this.paymentDirection = '',
    this.walletKey = '',
    this.payoutId = '',
    this.ledgerType = '',
    this.shortId = '',
    this.id = '',
    this.createdAt,
    this.transactionDate = '',
    this.transactionTime = '',
  });

  factory TransferPaymentListModel.fromJson(Map<String, dynamic> json) =>
      TransferPaymentListModel(
        accountId: json['account_id'] ?? '',
        transferAmount: json['transfer_amount'] == null
            ? null
            : Amount.fromJson(json['transfer_amount']),
        transactionId: json['transaction_id'],
        from: json['from'],
        to: json['to'],
        memo: json['memo'],
        amount: json['amount'] == null ? null : Amount.fromJson(json['amount']),
        originalAmount: json['original_amount'],
        feeDirection: json['fee_direction'] ?? '',
        direction: json['direction'] ?? '',
        status: json['status'] ?? '',
        userStatus: json['user_status'] ?? '',
        userId: json['user_id'],
        tenantId: json['tenant_id'],
        walletTransactionId: json['wallet_transaction_id'] ?? '',
        fees: json['Fees'],
        fundingId: json['funding_id'],
        fundingType: json['funding_type'] ?? '',
        messsage: json['messsage'] ?? '',
        paymentProcessingDetails: json['payment_processing_details'] == null
            ? null
            : PaymentProcessingDetails.fromJson(
                json['payment_processing_details']),
        transferId: json['transfer_id'] ?? '',
        paymentCycleId: json['payment_cycle_id'],
        paymentSource: json['payment_source'],
        invoiceId: json['invoice_id'],
        totalFees: json['total_fees'],
        paymentDirection: json['payment_direction'] ?? '',
        walletKey: json['wallet_key'] ?? '',
        payoutId: json['payout_id'] ?? '',
        ledgerType: json['ledger_type'] ?? '',
        shortId: json['short_id'] ?? '',
        id: json['id'] ?? '',
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at']),
        transactionDate: json['created_at'] != null &&
                json['created_at']!.contains('0001-01-01') == false
            ? DateFormat('MMM dd, yyyy').format(
                DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
                    .parse(json['created_at']!, true)
                    .toLocal())
            : '',
        transactionTime: json['created_at'] != null &&
                json['created_at']!.contains('0001-01-01') == false
            ? DateFormat('hh:mm:ss aa').format(
                DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ')
                    .parse(json['created_at']!, true)
                    .toLocal())
            : '',
      );

  Map<String, dynamic> toJson() => {
        'account_id': accountId,
        'transfer_amount': transferAmount?.toJson(),
        'transaction_id': transactionId,
        'from': from,
        'to': to,
        'memo': memo,
        'amount': amount?.toJson(),
        'original_amount': originalAmount,
        'fee_direction': feeDirection,
        'direction': direction,
        'status': status,
        'user_status': userStatus,
        'user_id': userId,
        'tenant_id': tenantId,
        'wallet_transaction_id': walletTransactionId,
        'Fees': fees,
        'funding_id': fundingId,
        'funding_type': fundingType,
        'messsage': messsage,
        'payment_processing_details': paymentProcessingDetails?.toJson(),
        'transfer_id': transferId,
        'payment_cycle_id': paymentCycleId,
        'payment_source': paymentSource,
        'invoice_id': invoiceId,
        'total_fees': totalFees,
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
        quantity: json['quantity']?.toDouble() ?? 0.0,
        formattedQuantity: json['localized_formatted_quantity'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'wallet_id': walletId,
        'quantity': quantity,
        'formatted_quantity': formattedQuantity,
      };
}

class PaymentProcessingDetails {
  dynamic amountSubmitted;
  dynamic payeeTransactionFee;
  dynamic netAmount;
  dynamic amountPaid;
  String last4CardDigits;
  dynamic accountNumber;
  dynamic accountRouting;
  dynamic paymentProviderRefCode;
  dynamic debitDate;
  dynamic clearingDate;
  dynamic valueDate;
  String paymentMethod;
  String direction;
  dynamic providerAccount;
  dynamic internalNumber;
  dynamic externalId;
  dynamic payeeInternalId;
  String status;
  String cardBrand;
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
    this.last4CardDigits = '',
    this.accountNumber,
    this.accountRouting,
    this.paymentProviderRefCode,
    this.debitDate,
    this.clearingDate,
    this.valueDate,
    this.paymentMethod = '',
    this.direction = '',
    this.providerAccount,
    this.internalNumber,
    this.externalId,
    this.payeeInternalId,
    this.status = '',
    this.cardBrand = '',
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
        last4CardDigits: json['Last4CardDigits'] ?? '',
        accountNumber: json['account_number'],
        accountRouting: json['account_routing'],
        paymentProviderRefCode: json['payment_provider_ref_code'],
        debitDate: json['debit_date'],
        clearingDate: json['clearing_date'],
        valueDate: json['value_date'],
        paymentMethod: json['payment_method'] ?? '',
        direction: json['direction'] ?? '',
        providerAccount: json['provider_account'],
        internalNumber: json['internal_number'],
        externalId: json['external_id'],
        payeeInternalId: json['payee_internal_id'],
        status: json['status'] ?? '',
        cardBrand: json['card_brand'] ?? '',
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
