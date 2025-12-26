class Contact {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  bool? isContact = true;

  Contact({required this.firstName, required this.lastName, required this.phoneNumber, this.isContact = true});
}

class ServerContact {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  bool? isContact = false;

  ServerContact({required this.firstName, required this.lastName, required this.phoneNumber, this.isContact = false});
}

class Contacts {
  List<Users>? data;
  int? count;

  Contacts({this.data, this.count});

  Contacts.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Users>[];
      json['data'].forEach((v) {
        data!.add(Users.fromJson(v));
      });
    }
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['count'] = count;
    return data;
  }
}

class Users {
  dynamic userId;
  dynamic address;
  Dob? dob;
  List<EmailAddresses>? emailAddresses;
  String? firstName;
  String? lastName;
  dynamic title;
  List<PhoneNumbers>? phoneNumbers;
  String? knownName;
  String? middleInitial;
  dynamic shortBio;
  String? avatarUrl;
  String? displayName;
  String? id;
  String? createdAt;
  String? lastPaymentAt;
  String? contactStatus;
  bool? isAdded;
  double? rate;

  Users({
    this.userId,
    this.address,
    this.dob,
    this.emailAddresses,
    this.firstName = '',
    this.lastName = '',
    this.title,
    this.phoneNumbers,
    this.knownName,
    this.middleInitial,
    this.shortBio,
    this.avatarUrl,
    this.displayName,
    this.id,
    this.createdAt,
    this.lastPaymentAt,
    this.contactStatus,
    this.isAdded,
    this.rate,
  });

  Users.fromJson(Map<String, dynamic> json) {
    userId = json['user_account_id'] ?? '';
    address = json['address'] ?? '';
    dob = json['dob'] != null ? Dob.fromJson(json['dob']) : null;
    if (json['email_addresses'] != null) {
      emailAddresses = <EmailAddresses>[];
      json['email_addresses'].forEach((v) {
        emailAddresses!.add(EmailAddresses.fromJson(v));
      });
    }
    firstName = json['first_name'] ?? '';
    lastName = json['last_name'] ?? '';
    title = json['title'] ?? '';
    if (json['phone_numbers'] != null) {
      phoneNumbers = <PhoneNumbers>[];
      json['phone_numbers'].forEach((v) {
        phoneNumbers!.add(PhoneNumbers.fromJson(v));
      });
    }
    knownName = json['known_name'] ?? '';
    middleInitial = json['middle_initial'] ?? '';
    shortBio = json['short_bio'] ?? '';
    avatarUrl = json['avatar_url'] ?? '';
    displayName = json['display_name'] ?? '';
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
    lastPaymentAt = json['last_payment_at'] ?? '';
    contactStatus = json['contact_status'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_account_id'] = userId;
    data['address'] = address;
    if (dob != null) {
      data['dob'] = dob!.toJson();
    }
    if (emailAddresses != null) {
      data['email_addresses'] = emailAddresses!.map((v) => v.toJson()).toList();
    }
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['title'] = title;
    if (phoneNumbers != null) {
      data['phone_numbers'] = phoneNumbers!.map((v) => v.toJson()).toList();
    }
    data['known_name'] = knownName;
    data['middle_initial'] = middleInitial;
    data['short_bio'] = shortBio;
    data['avatar_url'] = avatarUrl;
    data['display_name'] = displayName;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['last_payment_at'] = lastPaymentAt;
    data['contact_status'] = contactStatus;
    return data;
  }
}

class Dob {
  int? day;
  int? month;
  int? year;

  Dob({this.day, this.month, this.year});

  Dob.fromJson(Map<String, dynamic> json) {
    day = json['day'] ?? 0;
    month = json['month'] ?? 0;
    year = json['year'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['day'] = day;
    data['month'] = month;
    data['year'] = year;
    return data;
  }
}

class EmailAddresses {
  String? address;
  String? label;
  bool? isPrimary;
  bool? isValidated;

  EmailAddresses({this.address = '', this.label = '', this.isPrimary = false, this.isValidated = false});

  EmailAddresses.fromJson(Map<String, dynamic> json) {
    address = json['address'] ?? '';
    label = json['label'] ?? '';
    isPrimary = json['is_primary'] ?? false;
    isValidated = json['is_validated'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['address'] = address;
    data['label'] = label;
    data['is_primary'] = isPrimary;
    data['is_validated'] = isValidated;
    return data;
  }
}

class PhoneNumbers {
  dynamic number;
  bool? isMobile;
  String? countryCode;
  String? label;
  bool? isPrimary;
  bool? isValidated;
  String? digitalNumber;
  String? decoratedNumber;
  String? fullNumber;

  PhoneNumbers(
      {this.number,
      this.isMobile,
      this.countryCode,
      this.label,
      this.isPrimary,
      this.isValidated,
      this.digitalNumber,
      this.decoratedNumber,
      this.fullNumber});

  PhoneNumbers.fromJson(Map<String, dynamic> json) {
    number = json['number'] ?? '';
    isMobile = json['is_mobile'] ?? false;
    countryCode = json['country_code'] ?? '';
    label = json['label'] ?? '';
    isPrimary = json['is_primary'] ?? false;
    isValidated = json['is_validated'] ?? false;
    digitalNumber = json['digital_number'] ?? '';
    decoratedNumber = json['decorated_number'] ?? '';
    fullNumber = json['full_number'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['number'] = number;
    data['is_mobile'] = isMobile;
    data['country_code'] = countryCode;
    data['label'] = label;
    data['is_primary'] = isPrimary;
    data['is_validated'] = isValidated;
    data['digital_number'] = digitalNumber;
    data['decorated_number'] = decoratedNumber;
    data['full_number'] = fullNumber;
    return data;
  }
}
