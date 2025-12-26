import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/flavors/build_config.dart';

class SimpleContract {
  List<Contract>? contracts;

  SimpleContract({this.contracts});

  SimpleContract.fromJson(List<dynamic> json) {
    contracts = <Contract>[];
    for (var v in json) {
      contracts!.add(Contract.fromJson(v));
    }
  }

  // List<Map<String, dynamic>> toJson() {
  //   List<Map<String, dynamic>> data = [];
  //   if (contracts != null) {
  //     data = contracts!.map((v) => v.toJson()).toList();
  //   }
  //   return data;
  // }
}

class Contract {
  String? partitionKey;
  List<Income>? incomes;
  String? id;
  String? contractId;
  String? title;
  String? description;
  ContractHeader? header;
  TieredSplitTieredGroupTerm? splitTiers;
  List<RecoupableTerm>? recoupables;
  List<dynamic>? tags;
  List<AccountUserPersona>? otherCollaborators;
  bool? isActive;
  String? createdAt;
  String? activatedAt;
  ContractOwner? contractOwner;
  String? lastPaymentDate;

  Contract.fromJson(Map<String, dynamic> json) {
    partitionKey = json['partition_key'] ?? '';
    if (json['incomes'] != null) {
      incomes = <Income>[];
      json['incomes'].forEach((v) {
        incomes!.add(Income.fromJson(v));
      });
    }
    id = json['id'] ?? '';
    contractId = json['contract_id'] ?? '';
    title = json['title'] ?? '';
    description = json['description'] ?? '';
    lastPaymentDate = json['last_payment_date'] ?? '';

    if (json['header'] != null) {
      header = ContractHeader.fromJson(json['header']);
    }
    if (json['split_tiers'] != null) {
      splitTiers = TieredSplitTieredGroupTerm.fromJson(json['split_tiers']);
    }

    if (json['contract_owner'] != null) {
      contractOwner = ContractOwner.fromJson(json['contract_owner']);
    }

    // if (json['recoupables'] != null) {
    //   recoupables = <RecoupableTerm>[];
    //   json['recoupables'].forEach((v) {
    //     recoupables!.add(RecoupableTerm.fromJson(v));
    //   });
    // }

    recoupables = List.empty(growable: true);

    if (json['incomes'] != null && json['incomes']!.isNotEmpty) {
      for (var income in json['incomes']!) {
        for (var d in income['descendents']!) {
          if (d['\$entity'] == 'recoupable') {
            Log.e('D == getContracts === ${d}');
            recoupables!.add(RecoupableTerm.fromJson(d));
          }
        }
      }
    }
    Log.e('recoupables ==== ${recoupables}');

    tags = json['tags'] ?? [];
    if (json['other_collaborators'] != null) {
      otherCollaborators = <AccountUserPersona>[];
      json['other_collaborators'].forEach((v) {
        otherCollaborators!.add(AccountUserPersona.fromJson(v));
      });
    }
    isActive = json['is_active'] ?? true;
    createdAt = json['created_at'] ?? '';
    activatedAt = json['activated_at'] ?? '';
  }
}

class Income extends BaseTerms {
  String? connectorId;
  String? connectorName;

  Income.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    id = json['id'];
    description = json['description'];
    header =
        json['header'] != null ? TermHeader.fromJson(json['header']) : null;
    scope = json['scope'] != null ? TermScope.fromJson(json['scope']) : null;
    payout =
        json['payout'] != null ? PayoutTerm.fromJson(json['payout']) : null;
    metaData = json['meta_data'];
    descendents = List.empty(growable: true);
    if (json['descendents'] is List) {
      if ((json['descendents'] as List).length > 0 &&
          (json['descendents'] as List)[0]['\$entity'] == 'flat-rate') {
        for (var d in (json['descendents'] as List)) {
          descendents!.add(parseEntity(d, 'flat-rate',
              percentage: (100.0 / (json['descendents'] as List).length)));
        }
      } else {
        // generate random splits
        // // final temp = [
        // //   {
        // //     '\$entity': 'flat-rate',
        // //     'rate': 45,
        // //     'from': {
        // //       'user_account_id': 'UA123',
        // //       'user_id': 'user123',
        // //       'known_name': 'JohnDoe',
        // //       'first_name': 'John',
        // //       'last_name': 'Doe',
        // //       'email': 'johndoe@example.com',
        // //       'mobile_number': '+1234567890',
        // //       'role': 'sender'
        // //     },
        // //     'to': {
        // //       'user_account_id': 'UB456',
        // //       'user_id': 'user456',
        // //       'known_name': 'JaneSmith',
        // //       'first_name': 'Jane',
        // //       'last_name': 'Smith',
        // //       'email': 'janesmith@example.com',
        // //       'mobile_number': '+987654321',
        // //       'role': 'receiver'
        // //     }
        // //   },
        // //   {
        // //     '\$entity': 'flat-rate',
        // //     'rate': 45,
        // //     'from': {
        // //       'user_account_id': 'UA789',
        // //       'user_id': 'user789',
        // //       'known_name': 'AliceWonder',
        // //       'first_name': 'Alice',
        // //       'last_name': 'Wonder',
        // //       'email': 'alice@example.com',
        // //       'mobile_number': '+1112223333',
        // //       'role': 'sender'
        // //     },
        // //     'to': {
        // //       'user_account_id': 'UB101',
        // //       'user_id': 'user101',
        // //       'known_name': 'BobJohnson',
        // //       'first_name': 'Bob',
        // //       'last_name': 'Johnson',
        // //       'email': 'bob@example.com',
        // //       'mobile_number': '+4445556666',
        // //       'role': 'receiver'
        // //     }
        // //   },
        // //   {
        // //     '\$entity': 'flat-rate',
        // //     'rate': 10,
        // //     'from': {
        // //       'user_account_id': 'UA222',
        // //       'user_id': 'user222',
        // //       'known_name': 'SamWilson',
        // //       'first_name': 'Sam',
        // //       'last_name': 'Wilson',
        // //       'email': 'sam@example.com',
        // //       'mobile_number': '+7778889999',
        // //       'role': 'sender'
        // //     },
        // //     'to': {
        // //       'user_account_id': 'UB333',
        // //       'user_id': 'user333',
        // //       'known_name': 'EveAdams',
        // //       'first_name': 'Eve',
        // //       'last_name': 'Adams',
        // //       'email': 'eve@example.com',
        // //       'mobile_number': '+2223334444',
        // //       'role': 'receiver'
        // //     }
        // //   }
        // // ];
        // for (var d in temp) {
        //   descendents!.add(parseEntity(d, 'flat-rate'));
        // }
      }
    } else if (json['descendents'] is Object) {
      descendents = parseEntity(json['descendents'], entity!);
    }
    previousBalance = json['previous_balance'] != null
        ? TermBalance.fromJson(json['previous_balance'])
        : null;
    connectorId = json['connector_id'] ?? '';
    connectorName = json['connector_name'] ?? '';
  }
}

class TermHeader {
  String? operatesOn; //[ gross, net, income, parent ]
  bool? accumulates;
  String? chartOfAccountIid;
  String? systemDescription;
  int? revision;
  String? guid;
  bool? enabled;
  String? updatedAt;
  AccountUserPersona? initiatedBy;
  String? partnerAccountId;
  int? priority;
  bool? accrues;
  String? systemVersion;

  TermHeader.fromJson(Map<String, dynamic> json) {
    operatesOn = json['operates_on'] ?? '';
    accumulates = json['accumulates'] ?? false;
    chartOfAccountIid = json['chart_of_accountI_id'] ?? '';
    systemDescription = json['system_description'] ?? '';
    revision = json['revision'] ?? 0;
    guid = json['guid'] ?? '';
    enabled = json['enabled'] ?? false;
    updatedAt = json['updated_at'] ?? '';
    if (json['initiated_by'] != null) {
      initiatedBy = AccountUserPersona.fromJson(json['initiated_by']);
    }
    partnerAccountId = json['partner_account_id'] ?? '';
    priority = json['priority'] ?? 0;
    accrues = json['accrues'] ?? false;
    systemVersion = json['system_version'] ?? '';
  }
}

class AccountUserPersona {
  String? userAccountId;
  String? userId;
  String? knownName;
  String? firstName;
  String? lastName;
  String? email;
  String? mobileNumber;
  String? role;
  String? avatarUrl;
  String? stake;

  AccountUserPersona.fromJson(Map<String, dynamic> json) {
    userAccountId = json['user_account_id'] ?? '';
    userId = json['user_id'] ?? '';
    knownName = json['known_name'] ?? '';
    firstName = json['first_name'] ?? '';
    lastName = json['last_name'] ?? '';
    email = json['email'] ?? '';
    mobileNumber = json['mobile_number'] ?? '';
    role = json['role'] ?? '';
    stake = json['stake'] ?? '';

    avatarUrl =
        '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${userAccountId}?avatar-type=profile';
    // '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.getContacts}/$userId${ApiEndpoints.image}';
  }

  String getPersonaName() {
    if (knownName != null && knownName != '') {
      return knownName!;
    } else if (firstName != null &&
        firstName != '' &&
        lastName != null &&
        lastName != '') {
      return '$firstName! $lastName!';
    } else if (email != null && email != '') {
      return email!;
    } else {
      return mobileNumber!;
    }
  }

  String getRole() {
    if (role != null && role != '') {
      return role!;
    } else {
      return ' ';
    }
  }
}

class TermScope {
  bool? isDateLimited;
  String? startAt;
  String? endAt;
  List<dynamic>? territories;
  List<dynamic>? royaltyTypes;
  int? catalogId;
  List<dynamic>? itemIds;

  TermScope.fromJson(Map<String, dynamic> json) {
    isDateLimited = json['is_date_limited'] ?? false;
    startAt = json['start_at'] ?? '';
    endAt = json['end_at'] ?? '';
    territories = json['territories'];
    royaltyTypes = json['royalty_types'];
    catalogId = json['catalog_id'] ?? 0;
    itemIds = json['item_ids'];
  }
}

class PayoutTerm {
  String? strategy; // [ automated, offPlatform ]

  PayoutTerm.fromJson(Map<String, dynamic> json) {
    strategy = json['strategy'];
  }
}

class TermBalance {
  double? itemGross;
  double? lineItemGross;
  double? bIn;
  double? left;
  double? take;

  TermBalance.fromJson(Map<String, dynamic> json) {
    itemGross = json['item_gross'] ?? 0.0;
    lineItemGross = json['line_item_gross'] ?? 0.0;
    bIn = json['in'] ?? 0.0;
    left = json['left'] ?? 0.0;
    take = json['take'] ?? 0.0;
  }
}

class ContractHeader {
  String? contractType;
  String? systemVersion;
  String? systemDescription;
  int? revision;
  bool? systemDisabled;
  String? systemNotes;
  String? lastUpdatedDate;
  String? initiatedByUserId;
  String? partnerAccountId;
  String? accountId;
  int? priority;

  ContractHeader.fromJson(Map<String, dynamic> json) {
    contractType = json['contract_type'] ?? '';
    systemVersion = json['system_version'] ?? '';
    systemDescription = json['system_description'] ?? '';
    revision = json['revision'] ?? 0;
    systemDisabled = json['system_disabled'] ?? false;
    systemNotes = json['system_notes'] ?? '';
    lastUpdatedDate = json['last_updated_date'] ?? '';
    initiatedByUserId = json['initiated_by_user_id'] ?? '';
    partnerAccountId = json['partner_account_id'] ?? '';
    accountId = json['account_id'] ?? '';
    priority = json['priority'] ?? 0;
  }
}

class TieredSplitTieredGroupTerm extends BaseTerms {
  double? ceiling;
  List<dynamic>? tiers;

  TieredSplitTieredGroupTerm.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    id = json['id'];
    description = json['description'];
    header =
        json['header'] != null ? TermHeader.fromJson(json['header']) : null;
    scope = json['scope'] != null ? TermScope.fromJson(json['scope']) : null;
    payout =
        json['payout'] != null ? PayoutTerm.fromJson(json['payout']) : null;
    metaData = json['meta_data'];
    descendents = List.empty(growable: true);
    if (json['descendents'] is List) {
      if ((json['descendents'] as List).isNotEmpty) {
        for (var d in (json['descendents'] as List)) {
          descendents!.add(parseEntity(d, entity!));
        }
      }
    } else if (json['descendents'] is Object) {
      descendents = parseEntity(json['descendents'], entity!);
    }
    previousBalance = json['previous_balance'] != null
        ? TermBalance.fromJson(json['previous_balance'])
        : null;
    ceiling =
        json['ceiling'] != null ? (json['ceiling'] as num).toDouble() : 0.0;
    tiers = List.empty(growable: true);
    if (json['tiers'] != null) {
      json['tiers'].forEach((v) {
        tiers!.add(parseEntity(v, v['\$entity']));
      });
    }
  }
}

class TieredSplit extends BaseTerms {
  List<dynamic>? childTerms;
  double? ceiling;

  TieredSplit.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    id = json['id'];
    description = json['description'];
    header =
        json['header'] != null ? TermHeader.fromJson(json['header']) : null;
    scope = json['scope'] != null ? TermScope.fromJson(json['scope']) : null;
    payout =
        json['payout'] != null ? PayoutTerm.fromJson(json['payout']) : null;
    metaData = json['meta_data'];
    descendents = List.empty(growable: true);
    if (json['descendents'] is List) {
      if ((json['descendents'] as List).isNotEmpty) {
        for (var d in (json['descendents'] as List)) {
          descendents!.add(parseEntity(d, entity!));
        }
      }
    } else if (json['descendents'] is Object) {
      descendents = parseEntity(json['descendents'], entity!);
    }
    previousBalance = json['previous_balance'] != null
        ? TermBalance.fromJson(json['previous_balance'])
        : null;
    ceiling =
        json['ceiling'] != null ? (json['ceiling'] as num).toDouble() : 0.0;
    // if (json['child_terms'] != null) {
    //   childTerms = <ChildTerms>[];
    //   json['child_terms'].forEach((v) {
    //     childTerms!.add(ChildTerms.fromJson(v));
    //   });
    // }
    childTerms = List.empty(growable: true);
    if (json['child_terms'] != null) {
      json['child_terms'].forEach((v) {
        childTerms!.add(parseEntity(v, v['\$entity']));
      });
    }
  }
}

class ChildTerms extends BaseTerms {
  ChildTerms.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    id = json['id'];
    description = json['description'];
    header =
        json['header'] != null ? TermHeader.fromJson(json['header']) : null;
    scope = json['scope'] != null ? TermScope.fromJson(json['scope']) : null;
    payout =
        json['payout'] != null ? PayoutTerm.fromJson(json['payout']) : null;
    metaData = json['meta_data'];
    descendents = List.empty(growable: true);
    if (json['descendents'] is List) {
      if ((json['descendents'] as List).isNotEmpty) {
        for (var d in (json['descendents'] as List)) {
          descendents!.add(parseEntity(d, entity!));
        }
      }
    } else if (json['descendents'] is Object) {
      descendents = parseEntity(json['descendents'], entity!);
    }
    previousBalance = json['previous_balance'] != null
        ? TermBalance.fromJson(json['previous_balance'])
        : null;
  }
}

class BaseTerms {
  String? entity;
  String? id;
  String? description;
  TermHeader? header;
  TermScope? scope;
  PayoutTerm? payout;
  Map<dynamic, dynamic>? metaData;
  List? descendents; // Remaining to parse it...
  TermBalance? previousBalance;
}

class RecoupableTerm extends BaseTerms {
  double? amount;
  double? balance;
  String? takeMethod; // [ asRate, asFlatFee ]
  double? maximumTake;
  AccountUserPersona? from;
  AccountUserPersona? to;

  RecoupableTerm.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    id = json['id'];
    description = json['description'];
    header =
        json['header'] != null ? TermHeader.fromJson(json['header']) : null;
    scope = json['scope'] != null ? TermScope.fromJson(json['scope']) : null;
    payout =
        json['payout'] != null ? PayoutTerm.fromJson(json['payout']) : null;
    metaData = json['meta_data'];
    descendents = List.empty(growable: true);
    if (json['descendents'] is List) {
      if ((json['descendents'] as List).isNotEmpty) {
        for (var d in (json['descendents'] as List)) {
          descendents!.add(parseEntity(d, entity!));
        }
      }
    } else if (json['descendents'] is Object) {
      descendents = parseEntity(json['descendents'], entity!);
    }
    previousBalance = json['previous_balance'] != null
        ? TermBalance.fromJson(json['previous_balance'])
        : null;
    amount = json['amount'] != null ? (json['amount'] as num).toDouble() : 0.0;
    balance =
        json['balance'] != null ? (json['balance'] as num).toDouble() : 0.0;
    takeMethod = json['take_method'] ?? '';
    maximumTake = json['maximum_take'] != null
        ? (json['maximum_take'] as num).toDouble()
        : 0.0;
    from =
        json['from'] != null ? AccountUserPersona.fromJson(json['from']) : null;
    to = json['to'] != null ? AccountUserPersona.fromJson(json['to']) : null;
  }
}

class FlatRateTerm extends BaseTerms {
  double? rate;
  AccountUserPersona? from;
  AccountUserPersona? to;
  String? id;

  FlatRateTerm.fromJson(Map<String, dynamic> json, {double percentage = 0.0}) {
    entity = json['\$entity'];
    rate = json['rate'] != null
        ? ((json['rate'] as num).toDouble() * 100)
        : percentage;
    from =
        json['from'] != null ? AccountUserPersona.fromJson(json['from']) : null;
    to = json['to'] != null ? AccountUserPersona.fromJson(json['to']) : null;
    id = json['id'] != null ? json['id'] : null;
  }
}

class ContractOwner extends BaseTerms {
  String? contactId;
  String? userAccountId;
  String? userId;
  String? knownName;
  String? firstName;
  String? lastName;
  String? email;
  String? mobileNumber;
  String? role;

  ContractOwner.fromJson(Map<String, dynamic> json, {double percentage = 0.0}) {
    entity = json['\$entity'];
    contactId = json['contact_id'] ?? '';
    userAccountId = json['user_account_id'] ?? '';
    userId = json['user_id'] ?? '';
    knownName = json['known_name'] ?? '';
    firstName = json['first_name'] ?? '';
    lastName = json['last_name'] ?? '';
    email = json['email'] ?? '';
    mobileNumber = json['mobile_number'] ?? '';
    role = json['role'] ?? '';
  }
}

class FlatAmountTerm extends BaseTerms {
  double? rate;
  AccountUserPersona? from;
  AccountUserPersona? to;

  FlatAmountTerm.fromJson(Map<String, dynamic> json) {
    entity = json['\$entity'];
    rate = json['rate'] != null ? (json['rate'] as num).toDouble() : 0.0;
    from =
        json['from'] != null ? AccountUserPersona.fromJson(json['from']) : null;
    to = json['to'] != null ? AccountUserPersona.fromJson(json['to']) : null;
  }
}

// "income" , "flat-rate", "flat-amount" , "recoupable", "tiered-group" , "tier"
dynamic parseEntity(dynamic descendents, String entity,
    {double percentage = 0.0}) {
  switch (entity) {
    case 'income':
      return Income.fromJson(descendents);
    case 'flat-rate':
      return FlatRateTerm.fromJson(descendents, percentage: percentage);
    case 'flat-amount':
      return FlatAmountTerm.fromJson(descendents);
    case 'recoupable':
      return RecoupableTerm.fromJson(descendents);
    case 'tiered-group':
      return TieredSplitTieredGroupTerm.fromJson(descendents);
    case 'tier' || 'tiered-split':
      return TieredSplit.fromJson(descendents);
  }
}

class SimpleContractHelper {
  String? id;
  String? contractId;
  String? title;
  String? description;
  String imageUrl = '';
  RxBool isActive = false.obs;
  String? connectorId;
  String? connectorName;
  bool isYoutubeConnector = true;
  List<Income>? incomes;
  Map<String, double> splitList = {};
  List? splits;
  List? projects;
  List<AccountUserPersona>? collaborators;
  List<RecoupableTerm>? recoupables;
  List? recentTransactions;
  List<FlatRateTerm>? collabIds;
  ContractOwner? contractOwner;
  Map<String, String> invitee = {
    'avatar':
        'https://images.unsplash.com/photo-1503023345310-bd7c1de61c7d?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&h=150&ixid=MnwxfDB8MXxyYW5kb218MHx8bWFufHx8fHx8MTcxNTQyOTAyNA&ixlib=rb-4.0.3&q=80&utm_campaign=api-credit&utm_medium=referral&utm_source=unsplash_source&w=150',
    'name': 'Grace Taylor',
    'email': 'grace.taylor012@gmail.com'
  };
  String? createdAt;
  String? activatedAt;
  String? lastPaymentDate;
  String? earnings;

  SimpleContractHelper.fromSimpleContract(Contract contract) {
    id = contract.id;
    contractId = contract.contractId;
    title = contract.title;
    description = contract.description;
    isActive.value = contract.isActive!;
    // connectorId = contract.incomes![0].connectorId;
    // connectorName = contract.incomes![0].connectorName;
    // isYoutubeConnector = connectorName == "Youtube Connector";
    isYoutubeConnector = connectorId == 'you_tube';
    incomes = contract.incomes;
    splits = List.empty(growable: true);

    contractOwner = contract.contractOwner;
    lastPaymentDate = contract.lastPaymentDate;

    // if (contract.splitTiers!.tiers!.isNotEmpty && contract.splitTiers!.tiers![0] is TieredSplit) {
    //   if ((contract.splitTiers!.tiers![0] as TieredSplit).childTerms!.isNotEmpty) {
    //     for (var tier in (contract.splitTiers!.tiers![0] as TieredSplit).childTerms!) {
    //       splits!.add((tier as FlatRateTerm));
    //       splitList['index${splits!.length}'] = tier.rate!;
    //     }
    //   }
    // }

    if (contract.incomes != null && contract.incomes!.isNotEmpty) {
      for (var income in contract.incomes!) {
        if (income.descendents != null && income.descendents!.isNotEmpty) {
          for (var d in income.descendents!) {
            if (d.entity == 'flat-rate') {
              splits!.add(d);
            }
          }
        } else {
          // final temp = [
          //   {
          //     '\$entity': 'flat-rate',
          //     'rate': 0.45,
          //     'from': {
          //       'user_account_id': 'UA123',
          //       'user_id': 'user123',
          //       'known_name': 'JohnDoe',
          //       'first_name': 'John',
          //       'last_name': 'Doe',
          //       'email': 'johndoe@example.com',
          //       'mobile_number': '+1234567890',
          //       'role': 'sender'
          //     },
          //     'to': {
          //       'user_account_id': 'UB456',
          //       'user_id': 'user456',
          //       'known_name': 'JaneSmith',
          //       'first_name': 'Jane',
          //       'last_name': 'Smith',
          //       'email': 'janesmith@example.com',
          //       'mobile_number': '+987654321',
          //       'role': 'receiver'
          //     }
          //   },
          //   {
          //     '\$entity': 'flat-rate',
          //     'rate': 0.45,
          //     'from': {
          //       'user_account_id': 'UA789',
          //       'user_id': 'user789',
          //       'known_name': 'AliceWonder',
          //       'first_name': 'Alice',
          //       'last_name': 'Wonder',
          //       'email': 'alice@example.com',
          //       'mobile_number': '+1112223333',
          //       'role': 'sender'
          //     },
          //     'to': {
          //       'user_account_id': 'UB101',
          //       'user_id': 'user101',
          //       'known_name': 'BobJohnson',
          //       'first_name': 'Bob',
          //       'last_name': 'Johnson',
          //       'email': 'bob@example.com',
          //       'mobile_number': '+4445556666',
          //       'role': 'receiver'
          //     }
          //   },
          //   {
          //     '\$entity': 'flat-rate',
          //     'rate': 0.1,
          //     'from': {
          //       'user_account_id': 'UA222',
          //       'user_id': 'user222',
          //       'known_name': 'SamWilson',
          //       'first_name': 'Sam',
          //       'last_name': 'Wilson',
          //       'email': 'sam@example.com',
          //       'mobile_number': '+7778889999',
          //       'role': 'sender'
          //     },
          //     'to': {
          //       'user_account_id': 'UB333',
          //       'user_id': 'user333',
          //       'known_name': 'EveAdams',
          //       'first_name': 'Eve',
          //       'last_name': 'Adams',
          //       'email': 'eve@example.com',
          //       'mobile_number': '+2223334444',
          //       'role': 'receiver'
          //     }
          //   }
          // ];
          // for (var d in temp) {
          //   FlatRateTerm obj = parseEntity(d, 'flat-rate');
          //   splits!.add(obj);
          //   splitList['index${splits!.length}'] = obj.rate!;
          // }
        }
      }
    }

    collabIds = List.empty(growable: true);

    for (var i = 0; i < splits!.length; i++) {
      FlatRateTerm split = splits![i] as FlatRateTerm;
      collabIds!.add(split);
    }

    projects = List.empty(growable: true);
    projects = [
      {'title': 'Tiplink vid 1', 'amount': '\$1.2k'},
      {'title': 'Tiplink vid 2', 'amount': '\$0.45k'},
      {'title': 'Tiplink vid 3', 'amount': '\$850'}
    ];

    collaborators = contract.otherCollaborators;
    recoupables = contract.recoupables;

    recentTransactions = List.empty(growable: true);
    recentTransactions = [
      {
        'avatar':
            'https://images.unsplash.com/photo-1613181013804-1dcba09e6a9d?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&h=150&ixid=MnwxfDB8MXxyYW5kb218MHx8bWFufHx8fHx8MTcxNTQyNzg2MA&ixlib=rb-4.0.3&q=80&utm_campaign=api-credit&utm_medium=referral&utm_source=unsplash_source&w=150',
        'name': 'Alice Johnson',
        'pay_date': 'Oct 15, 2022',
        'amount': '+ \$72.5',
        'status': 'On Hold'
      },
      {
        'avatar':
            'https://images.unsplash.com/photo-1566492031773-4f4e44671857?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&h=150&ixid=MnwxfDB8MXxyYW5kb218MHx8bWFufHx8fHx8MTcxNTQyODAxNw&ixlib=rb-4.0.3&q=80&utm_campaign=api-credit&utm_medium=referral&utm_source=unsplash_source&w=150',
        'name': 'Michael Smith',
        'pay_date': 'Sep 28, 2022',
        'amount': '+ \$120.0',
        'status': 'Pending'
      },
      {
        'avatar':
            'https://images.unsplash.com/photo-1565145368739-29e5a81be478?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&h=150&ixid=MnwxfDB8MXxyYW5kb218MHx8c2luZ2VyfHx8fHx8MTcxNTQyNzk4NQ&ixlib=rb-4.0.3&q=80&utm_campaign=api-credit&utm_medium=referral&utm_source=unsplash_source&w=150',
        'name': 'Sophia Anderson',
        'pay_date': 'Nov 10, 2022',
        'amount': '+ \$35.2',
        'status': 'Received'
      },
      {
        'avatar':
            'https://images.unsplash.com/photo-1495366691023-cc4eadcc2d7e?crop=entropy&cs=tinysrgb&fit=crop&fm=jpg&h=150&ixid=MnwxfDB8MXxyYW5kb218MHx8bWFufHx8fHx8MTcxNTQyODAzNw&ixlib=rb-4.0.3&q=80&utm_campaign=api-credit&utm_medium=referral&utm_source=unsplash_source&w=150',
        'name': 'David Brown',
        'pay_date': 'Oct 5, 2022',
        'amount': '+ \$90.3',
        'status': 'On Hold'
      },
    ];
    imageUrl =
        '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.getAvatars}/${contract.contractId!}?avatar-type=simpleContarct';
    createdAt = contract.createdAt;
    activatedAt = contract.activatedAt;
  }

  void setIsActive(bool active) {
    isActive.value = active;
  }
}

class PiChartData {
  PiChartData(this.x, this.y, this.color);
  final String x;
  final double y;
  final Color color;
}
