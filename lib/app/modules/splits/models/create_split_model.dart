class Descendent {
  String? id;
  String? description;
  List<Descendent?> descendents;

  Descendent({
    this.id,
    this.description,
    this.descendents = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'descendents': descendents.map((d) => d?.toJson()).toList(),
  };
}

class Tier {
  double? ceiling;
  List<Descendent> descendents;
  String? id;
  String? description;

  Tier({
    this.ceiling,
    this.descendents = const [],
    this.id,
    this.description,
  });

  Map<String, dynamic> toJson() => {
    'ceiling': ceiling,
    'descendents': descendents.map((d) => d.toJson()).toList(),
    'id': id,
    'description': description,
  };
}

// class SplitTier {
//   double ceiling;
//   List<Tier> tiers;
//   String id;
//   String description;
//   List<Descendent> descendents;

//   SplitTier({
//     this.ceiling = 0.0,
//     this.tiers = const [],
//     required this.id,
//     this.description = '',
//     this.descendents = const [],
//   });

//   Map<String, dynamic> toJson() => {
//     'ceiling': ceiling,
//     'tiers': tiers.map((t) => t.toJson()).toList(),
//     'id': id,
//     'description': description,
//     'descendents': descendents.map((d) => d.toJson()).toList(),
//   };
// }

class UserAccount {
  String userAccountId;
  String? role;

  UserAccount({
    required this.userAccountId,
    this.role,
  });

  Map<String, dynamic> toJson() => {
    'user_account_id': userAccountId,
    'role': role,
  };
}

// class Income {
//   String? fundingSourceId;
//   List<String?> portfolioCatalogIds;
//   List<String?> portfolioItemIds;
//   String id;
//   String description;
//   List<Descendent> descendents;

//   Income({
//     this.fundingSourceId,
//     this.portfolioCatalogIds = const [],
//     this.portfolioItemIds = const [],
//     required this.id,
//     required this.description,
//     this.descendents = const [],
//   });

//   Map<String, dynamic> toJson() => {
//     'funding_source_id': fundingSourceId,
//     'portfolio_catalog_ids': portfolioCatalogIds,
//     'portofolio_item_ids': portfolioItemIds,
//     'id': id,
//     'description': description,
//     'descendents': descendents.map((d) => d.toJson()).toList(),
//   };
// }

// class Recoupable {
//   double amount;
//   double balance;
//   String takeMethod;
//   double maximumTake;
//   UserAccount from;
//   UserAccount to;
//   String id;
//   String? description;
//   List<Descendent> descendents;

//   Recoupable({
//     required this.amount,
//     this.balance = 0.0,
//     required this.takeMethod,
//     required this.maximumTake,
//     required this.from,
//     required this.to,
//     required this.id,
//     this.description,
//     this.descendents = const [],
//   });

//   Map<String, dynamic> toJson() => {
//     'amount': amount,
//     'balance': balance,
//     'take_method': takeMethod,
//     'maximum_take': maximumTake,
//     'from': from.toJson(),
//     'to': to.toJson(),
//     'id': id,
//     'description': description,
//     'descendents': descendents.map((d) => d.toJson()).toList(),
//   };
// }

