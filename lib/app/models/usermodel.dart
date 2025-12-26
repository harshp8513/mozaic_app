import 'dart:convert';

import 'package:mozaic/app/models/createusercontact.dart';

class UserModel {
  String? sub;
  String? nickName;
  String? name;
  String? picture;
  String? updatedAt;
  String? tenantId;
  String? accountId;
  Balance? balance;
  String? countryCode;
  bool? isNew;
  String? status;
  String? firstName;
  String? lastName;
  String? business_name;
  String? business_legal_name;
  String? business_ein;
  String? business_website;
  String? business_phone;
  String? representativeFirstname;
  String? representativeLastName;
  String? representativeEmail;
  String? jobTitle;
  String? representativeDob;
  String? representativePhone;
  String? representativeID;
  String? remote_person_id;
  var businessPersonData;
  Verification verify = new Verification();
  Capabilities capabilities = new Capabilities();
  Address address = new Address();
  RepresentativeAddress representativeAddress = new RepresentativeAddress();
  String? dob;
  String? phone;
  String? businessName;
  String? entityType;
  String? email;
  String? createdAt;

  FirstPayoutSteps payoutSteps = new FirstPayoutSteps();

  UserModel(
      {this.sub,
      this.nickName,
      this.name,
      this.picture,
      this.updatedAt,
      this.tenantId,
      this.accountId,
      this.countryCode,
      this.business_name,
      this.business_legal_name,
      this.business_ein,
      this.business_website,
      this.representativeFirstname,
      this.representativeLastName,
      this.representativeEmail,
      this.jobTitle,
      this.representativeDob,
      this.representativePhone,
      this.representativeID,
      this.remote_person_id,
      this.businessPersonData,
      this.isNew,
      this.status,
      this.firstName,
      this.lastName,
      this.dob,
      this.phone,
      this.businessName,
      this.entityType,
      this.email,
      this.createdAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    sub = json['sub'] ?? '';
    nickName = json['nickname'] ?? '';
    name = json['name'] ?? '';
    picture = json['picture'] ?? '';
    updatedAt = json['updated_at'] ?? '';
  }

  handleTenantResult(Map<String, dynamic> json) {
    this.tenantId = json['id'] ?? '';
    this.accountId = json['account_id'] ?? '';
    this.isNew = json['is_new'] ?? false;
    this.status = json['status'] ?? '';
    if (json['verification'] != null) {
      this.verify = Verification.fromJson(json['verification']);
    }
    if (json['capabilities'] != null) {
      this.capabilities = Capabilities.fromJson(json['capabilities']);
    }
    this.firstName = json['first_name'] ?? '';
    this.lastName = json['last_name'] ?? '';
    if (json['address'] != null) {
      this.address = Address.fromJson(json['address']);
    }
    this.dob = json['dob'] ?? '';
    this.phone = json['phone'] ?? '';
    this.businessName = json['business_name'] ?? '';
    this.entityType = json['entity_type'] ?? '';
  }

  handleIndividualTenantResult(Map<String, dynamic> json) {
    this.firstName = json['individual_details']['first_name'] ?? '';
    this.lastName = json['individual_details']['last_name'] ?? '';
    if (json['individual_details']['address'] != null) {
      this.address = Address.fromJson(json['individual_details']['address']);
    }
    this.dob = json['individual_details']['dob'] ?? '';
    this.phone = json['individual_details']['phone'] ?? '';
    this.email = json['individual_details']['email_address'] ?? '';
  }

  /*
  "first_name": "Mitul",
    "last_name": "Patel",
    "address": {
      "common_name": null,
      "line1": "Paltunum",
      "line2": "",
      "city": "Ny",
      "lat_long": null,
      "postal_code": "10003",
      "state_region": "NY",
      "country_code": "US"
    },
    "dob": "1999-12-31T00:00:00",
    "phone": "+1-658-535-0655",
   */

  handleBusinessTenantResult(Map<String, dynamic> json) {
    this.tenantId = json['id'] ?? '';
    this.accountId = json['account_id'] ?? '';
    this.isNew = json['is_new'] ?? false;
    this.status = json['status'] ?? '';
    this.entityType = json['entity_type'] ?? '';
    if (json['verification'] != null) {
      this.verify = Verification.fromJson(json['verification']);
    }
    if (json['capabilities'] != null) {
      this.capabilities = Capabilities.fromJson(json['capabilities']);
    }

    business_name = json['business_details']['business_name'] ?? '';
    business_legal_name = json['business_details']['business_legal_name'] ?? '';
    business_ein = json['business_details']['business_ein'] ?? '';
    business_website = json['business_details']['business_website'] ?? '';
    business_phone = json['business_details']['business_phone_number'] ?? '';

    phone = json['business_details']['business_phone_number'] ?? '';
    if (json['business_details']['business_address'] != null) {
      this.address =
          Address.fromJson(json['business_details']['business_address']);
    }
    if (json['business_details']['business_persons'] != null) {
      json['business_details']['business_persons'].forEach((e) {
        if (e['relationship_options']['is_representative'] == true) {
          this.representativeAddress =
              RepresentativeAddress.fromJson(e['address']);
          representativeFirstname = e['first_name'] ?? '';
          representativeLastName = e['last_name'] ?? '';
          representativeEmail = e['email'] ?? '';
          jobTitle = e['job_title'] ?? '';
          representativeDob = e['dob'] ?? '';
          representativePhone = e['phone'] ?? '';
          representativeID = e['id'] ?? '';
          remote_person_id = e['remote_person_id'] ?? '';
        }

        businessPersonData = json['business_details']['business_persons'];
      });
    }
    // if (json['business_details']['business_persons']['address'] != null) {
    //   this.representativeAddress =
    //       RepresentativeAddress.fromJson(json['business_details']['business_persons']['address']);
    // }

    // this.dob = json['dob'];
    // this.phone = json['phone'];
    // this.businessName = json['business_name'];
  }

  handleTaskListResult(Map<String, dynamic> json) {
    for (var i = 0; i < json['tasks'].length; i++) {
      if (json['tasks'][i]['title'] != 'task_accept_payment_request') {
        this.payoutSteps = FirstPayoutSteps.fromJson(json);
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sub'] = sub;
    data['nickname'] = nickName;
    data['name'] = name;
    data['picture'] = picture;
    data['updated_at'] = updatedAt;
    return data;
  }

  String getPicture() {
    return picture == null ? '' : picture!;
  }

  void setTenantId(String tenantId) {
    this.tenantId = tenantId;
  }

  void setBalance(Balance balanceData) {
    balance = balanceData;
  }
}

class Balance {
  String? userId;
  double? available;
  String? formattedAvailable;
  String? localizedFormattedPendingBalance;
  String? localizedFormattedProcessingBalance;
  double? processingBalance;
  double? pendingBalances;
  String? currency;
  double? moneyIn;
  double? moneyOut;
  Wallet? bitcoinEntry;
  Wallet? pendingBalance;
  Wallet? platformUs;
  String? tenantId;
  String? id;
  String? createdAt;

  Balance({
    this.userId,
    this.available,
    this.processingBalance,
    this.formattedAvailable,
    this.currency,
    this.moneyIn,
    this.moneyOut,
    this.bitcoinEntry,
    this.pendingBalance,
    this.platformUs,
    this.tenantId,
    this.id,
    this.createdAt,
  });

  Balance.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'] ?? '';
    available = (json['available_balance'] as num).toDouble();
    processingBalance = (json['processing_balance'] as num).toDouble();
    pendingBalances = (json['pending_balance'] as num).toDouble();
    currency = json['currency'] ?? '';
    formattedAvailable = json['localized_formatted_available_balance'] ?? '';
    localizedFormattedPendingBalance =
        json['localized_formatted_pending_balance'] ?? '';
    localizedFormattedProcessingBalance =
        json['localized_formatted_processing_balance'] ?? '';
    moneyIn = (json['money_in'] as num).toDouble();
    moneyOut = (json['money_out'] as num).toDouble();
    if (json['bitcoin_entry'] != null) {
      bitcoinEntry = Wallet.fromJson(json['bitcoin_entry']);
    }
    if (json['pending_balances'][0] != []) {
      pendingBalance = Wallet.fromJson(json['pending_balances'][0]);
    }
    if (json['platform-us'] != null) {
      platformUs = Wallet.fromJson(json['platform-us']);
    }
    tenantId = json['tenant_id'] ?? '';
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['available_balance'] = available;
    data['processing_balance'] = processingBalance;
    data['pending_balance'] = pendingBalances;
    data['localized_formatted_available_balance'] = formattedAvailable;
    data['localized_formatted_pending_balance'] =
        localizedFormattedPendingBalance;
    data['localized_formatted_processing_balance'] =
        localizedFormattedProcessingBalance;
    data['currency'] = currency;
    data['money_in'] = moneyIn;
    data['money_out'] = moneyOut;
    if (bitcoinEntry != null) {
      data['bitcoin_entry'] = bitcoinEntry!.toJson();
    }
    if (pendingBalance != null) {
      data['pending_balances'][0] = pendingBalance!.toJson();
    }
    if (platformUs != null) {
      data['platform-us'] = platformUs!.toJson();
    }
    data['tenant_id'] = tenantId;
    data['id'] = id;
    data['created_at'] = createdAt;
    return data;
  }
}

class Wallet {
  String? walletKey;
  String? currency;
  String? formattedAvailable;
  double? moneyIn;
  String? formattedMoneyIn;
  double? moneyOut;
  String? formattedMoneyOut;

  Wallet({
    this.walletKey,
    this.currency,
    this.formattedAvailable,
    this.moneyIn,
    this.formattedMoneyIn,
    this.moneyOut,
    this.formattedMoneyOut,
  });

  Wallet.fromJson(Map<String, dynamic> json) {
    walletKey = json['wallet_id'] ?? '';
    currency = json['currency'] ?? '';
    formattedAvailable = json['localized_formatted_available'] ?? '';
    moneyIn = (json['money_in'] as num).toDouble();
    formattedMoneyIn = json['localized_formatted_money_in'] ?? '';
    moneyOut = (json['money_out'] as num).toDouble();
    formattedMoneyOut = json['localized_formatted_money_out'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['wallet_id'] = walletKey;
    data['currency'] = currency;
    data['localized_formatted_available'] = formattedAvailable;
    data['money_in'] = moneyIn;
    data['localized_formatted_money_in'] = formattedMoneyIn;
    data['money_out'] = moneyOut;
    data['localized_formatted_money_out'] = formattedMoneyOut;
    return data;
  }
}

class Verification {
  String? status;
  List<dynamic>? eventuallyDue;
  List<dynamic>? currentlyDue;
  List? errors;

  Verification({
    this.status,
    this.eventuallyDue,
    this.currentlyDue,
    this.errors,
  });

  Verification.fromJson(Map<String, dynamic> json) {
    status = json['status'] == null ? '' : json['status'];
    eventuallyDue = json['requirements']['eventually_due'] == null
        ? []
        : json['requirements']['eventually_due'];
    currentlyDue = json['requirements']['currently_due'] == null
        ? []
        : json['requirements']['currently_due'];
    errors = json['errors'] == null ? [] : json['errors'];
  }
}

class Capabilities {
  bool? paymentsEnabled;
  bool? payoutsEnabled;
  bool? isPaymentMethodVerified;
  String? cardPayments;
  String? transfers;

  Capabilities({
    this.paymentsEnabled,
    this.payoutsEnabled,
    this.isPaymentMethodVerified,
    this.cardPayments,
    this.transfers,
  });

  Capabilities.fromJson(Map<String, dynamic> data) {
    paymentsEnabled = data['PaymentsEnabled'] ?? false;
    payoutsEnabled = data['PayoutsEnabled'] ?? false;
    isPaymentMethodVerified = data['is_payment_method_verified'] ?? false;
    if (data['AccountCapabilities'] != null) {
      Map<String, dynamic> d = json.decode(data['AccountCapabilities']);
      cardPayments = d['card_payments'] ?? '';
      transfers = d['transfers'] ?? '';
    }
  }
}

class RepresentativeAddress {
  String? commonName;
  String? line1;
  String? line2;
  String? city;
  String? latLong;
  String? postalCode;
  String? stateRegion;
  String? countryCode;

  RepresentativeAddress(
      {this.commonName,
      this.line1,
      this.line2,
      this.city,
      this.latLong,
      this.postalCode,
      this.stateRegion,
      this.countryCode});

  RepresentativeAddress.fromJson(Map<String, dynamic> json) {
    commonName = json['common_name'] ?? '';
    line1 = json['line1'] ?? '';
    line2 = json['line2'] ?? '';
    city = json['city'] ?? '';
    latLong = json['lat_long'] ?? '';
    postalCode = json['postal_code'] ?? '';
    stateRegion = json['state_region'] ?? '';
    countryCode = json['country_code'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['common_name'] = commonName;
    data['line1'] = line1;
    data['line2'] = line2;
    data['city'] = city;
    data['lat_long'] = latLong;
    data['postal_code'] = postalCode;
    data['state_region'] = stateRegion;
    data['country_code'] = countryCode;
    return data;
  }
}

class FirstPayoutSteps {
  String? key;
  String? type;
  String? status;
  String? title;
  String? caption;
  String? userId;
  String? personaId;
  String? tenantId;
  List<Tasks> tasks = List.empty();
  String? id;
  String? createdAt;

  FirstPayoutSteps(
      {this.key,
      this.type,
      this.status,
      this.title,
      this.caption,
      this.userId,
      this.personaId,
      this.tenantId,
      this.id,
      this.createdAt});

  FirstPayoutSteps.fromJson(Map<String, dynamic> data) {
    key = data['key'] ?? '';
    type = data['type'] ?? '';
    status = data['status'] ?? '';
    title = data['title'] ?? '';
    caption = data['caption'] ?? '';
    userId = data['user_id'] ?? '';
    personaId = data['persona_id'] ?? '';
    tenantId = data['tenant_id'] ?? '';
    if (data['tasks'] != null) {
      tasks = <Tasks>[];
      // data['tasks'].forEach((v) {
      //   // if (v['title'] != 'task_accept_payment_request') {
      //   tasks.add(Tasks.fromJson(v));
      //   // }
      // });
      data['tasks']
          .where((v) => v['title'] != 'task_accept_payment_request')
          .forEach((v) {
        tasks.add(Tasks.fromJson(v));
      });
    }
    id = data['id'] ?? '';
    createdAt = data['created_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = this.key;
    data['type'] = this.type;
    data['status'] = this.status;
    data['title'] = this.title;
    data['caption'] = this.caption;
    data['user_id'] = this.userId;
    data['persona_id'] = this.personaId;
    data['tenant_id'] = this.tenantId;
    data['tasks'] = this.tasks.map((v) => v.toJson()).toList();
    data['id'] = this.id;
    data['created_at'] = this.createdAt;
    return data;
  }
}

class Tasks {
  String? id;
  String? title;
  String? link;
  bool? status;
  bool isInProgress = false;
  String? dateCompleted;
  String? createdAt;

  Tasks(
      {this.id,
      this.title,
      this.link,
      this.status,
      this.dateCompleted,
      this.createdAt});

  Tasks.fromJson(Map<String, dynamic> data) {
    id = data['id'] ?? '';
    title = data['title'] ?? '';
    link = data['link'] ?? '';
    status = data['status'] == 'completed';
    isInProgress = data['status'] == 'inProgress';
    dateCompleted = data['date_completed'] ?? '';
    createdAt = data['created_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['title'] = this.title;
    data['link'] = this.link;
    data['status'] = this.status;
    data['date_completed'] = this.dateCompleted;
    data['created_at'] = this.createdAt;
    return data;
  }
}
