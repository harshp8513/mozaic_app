import 'package:intl/intl.dart';

class RecentTransactions {
  String? name;
  String? amount;
  String? status;
  String? date;

  RecentTransactions({this.name, this.amount, this.status, this.date});

  RecentTransactions.fromJson(Map<String, dynamic> json) {
    name = json['name'] ?? '';
    amount = json['amount'] ?? '';
    status = json['status'] ?? '';
    date = json['date'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['amount'] = amount;
    data['status'] = status;
    data['date'] = date;
    return data;
  }
}

class Transactions {
  List<TransactionDetail>? transactions;

  Transactions({this.transactions});

  Transactions.fromJson(List<dynamic> json) {
    transactions = <TransactionDetail>[];
    for (var v in json) {
      transactions!.add(TransactionDetail.fromJson(v));
      // transactions!.insert(0, TransactionDetail.fromJson(v));
    }
  }

  List<Map<String, dynamic>> toJson() {
    List<Map<String, dynamic>> data = [];
    if (transactions != null) {
      data = transactions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TransactionDetail {
  String? transactionId;
  Persona? from;
  Persona? to;
  String? memo;
  Amount? amount;
  Amount? originalAmount;
  PaymentProcessingDetail? paymentProcessingDetail;
  String? feeDirection;
  String? direction;
  String? status;
  String? paymentDisplayStatus;
  String? userId;
  String? tenantId;
  String? walletTransactionId;
  List<Fees>? fees;
  String? fundingId;
  String? fundingType;
  String? id;
  String? createdAt;
  String? transactionDate;
  String? transactionTime;
  String? shortID;
  bool? isTransferTransaction;
  String? object;
  String? paymentDirection;

  TransactionDetail(
      {this.transactionId,
      this.from,
      this.to,
      this.memo,
      this.amount,
      this.originalAmount,
      this.paymentProcessingDetail,
      this.feeDirection,
      this.direction,
      this.status,
      this.paymentDisplayStatus,
      this.userId,
      this.tenantId,
      this.walletTransactionId,
      this.fees,
      this.fundingId,
      this.fundingType,
      this.id,
      this.createdAt,
      this.transactionDate,
      this.transactionTime,
      this.shortID,
      this.isTransferTransaction,
      this.object,
      this.paymentDirection});

  TransactionDetail.fromJson(Map<String, dynamic> json) {
    transactionId = json['transaction_id'] ?? '';
    if (json['from'] != null) {
      from = Persona.fromJson(json['from']);
    } else {
      from = Persona();
    }
    if (json['to'] != null) {
      to = Persona.fromJson(json['to']);
    } else {
      to = Persona();
    }
    memo = json['memo'] ?? '';
    if (json['amount'] != null) {
      amount = Amount.fromJson(json['amount']);
    }
    if (json['original_amount'] != null) {
      originalAmount = Amount.fromJson(json['original_amount']);
    }
    if (json['payment_processing_details'] != null) {
      paymentProcessingDetail =
          PaymentProcessingDetail.fromJson(json['payment_processing_details']);
    }
    feeDirection = json['fee_direction'] ?? '';
    direction = json['direction'] ?? '';
    status = json['status'] ?? '';
    paymentDisplayStatus = json['payment_display_status'] ?? '';
    userId = json['user_id'] ?? '';
    tenantId = json['tenant_id'] ?? '';
    walletTransactionId = json['wallet_transaction_id'] ?? '';
    if (json['Fees'] != null) {
      fees = <Fees>[];
      json['Fees'].forEach((v) {
        fees!.add(Fees.fromJson(v));
      });
    }
    fundingId = json['funding_id'] ?? '';
    fundingType = json['funding_type'] ?? '';
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
    shortID = json['short_id'] ?? '';
    if (createdAt != null && createdAt!.contains('0001-01-01') == false) {
      var dateTime =
          DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ').parse(createdAt!, true);
      transactionDate = DateFormat('MMM dd, yyyy').format(dateTime.toLocal());
      transactionTime = DateFormat('hh:mm:ss aa').format(dateTime.toLocal());
      // transactionDate = DateFormat('dd MMM, yyyy').format(dateTime.toLocal());
    }
    object = json['object'] ?? '';
    paymentDirection = json['payment_direction'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['transaction_id'] = transactionId;
    if (from != null) {
      data['from'] = from!.toJson();
    }
    if (to != null) {
      data['to'] = to!.toJson();
    }
    data['memo'] = memo;
    if (amount != null) {
      data['amount'] = amount!.toJson();
    }
    if (originalAmount != null) {
      data['original_amount'] = originalAmount!.toJson();
    }
    if (paymentProcessingDetail != null) {
      data['payment_processing_details'] = paymentProcessingDetail!.toJson();
    }
    data['fee_direction'] = feeDirection;
    data['direction'] = direction;
    data['status'] = status;
    data['payment_display_status'] = paymentDisplayStatus;
    data['user_id'] = userId;
    data['tenant_id'] = tenantId;
    data['wallet_transaction_id'] = walletTransactionId;
    if (fees != null) {
      data['Fees'] = fees!.map((v) => v.toJson()).toList();
    }
    data['funding_id'] = fundingId;
    data['funding_type'] = fundingType;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['short_id'] = shortID;
    return data;
  }
}

class Persona {
  String? handle;
  String? email;
  String? phone;
  String? name;
  String? personaId;
  String? userId;
  String? userAccountId;
  String? id;
  String? createdAt;
  String? transactionDate;

  Persona(
      {this.handle = '',
      this.email = '',
      this.phone = '',
      this.name = '',
      this.personaId = '',
      this.userId = '',
      this.userAccountId = '',
      this.id = '',
      this.createdAt = '',
      this.transactionDate = ''});

  Persona.fromJson(Map<String, dynamic> json) {
    handle = json['handle'] ?? '';
    email = json['email'] ?? '';
    phone = json['phone'] ?? '';
    name = json['name'] ?? '';
    personaId = json['persona_id'] ?? '';
    userId = json['user_id'] ?? '';
    userAccountId = json['user_account_id'] ?? '';
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
    if (createdAt != null && createdAt!.contains('0001-01-01') == false) {
      var dateTime =
          DateFormat('yyyy-MM-ddTHH:mm:ss.zzzZ').parse(createdAt!, true);
      transactionDate = DateFormat('dd MMM, yyyy').format(dateTime.toLocal());
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['handle'] = handle;
    data['email'] = email;
    data['phone'] = phone;
    data['name'] = name;
    data['persona_id'] = personaId;
    data['user_id'] = userId;
    data['user_account_id'] = userAccountId;
    data['id'] = id;
    data['created_at'] = createdAt;
    return data;
  }
}

class Amount {
  String? currency;
  String? walletId;
  double? quantity;
  String? formattedQuantity;

  Amount.fromJson(Map<String, dynamic> json) {
    currency = json['currency'] ?? '';
    walletId = json['wallet_id'] ?? '';
    quantity = (json['quantity'] as num).toDouble();
    formattedQuantity = json['localized_formatted_quantity'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['currency'] = currency;
    data['wallet_id'] = walletId;
    data['quantity'] = quantity;
    return data;
  }
}

class Fees {
  int? order;
  String? type;
  Amount? amount;
  String? memo;
  String? externalId;

  Fees.fromJson(Map<String, dynamic> json) {
    order = json['order'] ?? 0;
    type = json['type'] ?? '';
    amount = Amount.fromJson(json['amount']);
    memo = json['memo'] ?? '';
    externalId = json['external_id'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order'] = order;
    data['type'] = type;
    if (amount != null) {
      data['amount'] = amount!.toJson();
    }
    data['memo'] = memo;
    data['external_id'] = externalId;
    return data;
  }
}

class PaymentProcessingDetail {
  dynamic amountSubmitted;
  dynamic payeeTransactionFee;
  dynamic netAmount;
  dynamic amountPaid;
  dynamic accountNumber;
  dynamic accountRouting;
  String? paymentProviderRefCode;
  DateTime? debitDate;
  DateTime? valueDate;
  String? paymentMethod;
  String? lastCardDigit;
  String? direction;
  dynamic providerAccount;
  String? internalNumber;
  String? externalId;
  String? payeeInternalId;
  dynamic id;
  DateTime? createdAt;
  String? last4Digits;

  PaymentProcessingDetail.fromJson(Map<String, dynamic> json) {
    amountSubmitted = json['amount_submitted'];
    payeeTransactionFee = json['payee_transaction_fee'];
    netAmount = json['net_amount'];
    amountPaid = json['amount_paid'];
    accountNumber = json['account_number'];
    accountRouting = json['account_routing'];
    paymentProviderRefCode = json['payment_provider_ref_code'] ?? '';
    debitDate =
        json['debit_date'] == null ? null : DateTime.parse(json['debit_date']);
    valueDate =
        json['value_date'] == null ? null : DateTime.parse(json['value_date']);
    paymentMethod = json['payment_method'] ?? '';
    lastCardDigit = json['last_4_digits'] ?? '';
    direction = json['direction'] ?? '';
    providerAccount = json['provider_account'];
    internalNumber = json['internal_number'] ?? '';
    externalId = json['external_id'] ?? '';
    payeeInternalId = json['payee_internal_id'] ?? '';
    id = json['id'];
    createdAt =
        json['created_at'] == null ? null : DateTime.parse(json['created_at']);
    last4Digits = json['last_4_digits'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount_submitted'] = amountSubmitted;
    data['payee_transaction_fee'] = payeeTransactionFee;
    data['net_amount'] = netAmount;
    data['amount_paid'] = amountPaid;
    data['account_number'] = accountNumber;
    data['account_routing'] = accountRouting;
    data['payment_provider_ref_code'] = paymentProviderRefCode;
    data['debit_date'] = debitDate?.toIso8601String();
    data['value_date'] = valueDate?.toIso8601String();
    data['payment_method'] = paymentMethod;
    data['Last4CardDigits'] = lastCardDigit;
    data['direction'] = direction;
    data['provider_account'] = providerAccount;
    data['internal_number'] = internalNumber;
    data['external_id'] = externalId;
    data['payee_internal_id'] = payeeInternalId;
    data['id'] = id;
    data['created_at'] = createdAt?.toIso8601String();
    return data;
  }
}
