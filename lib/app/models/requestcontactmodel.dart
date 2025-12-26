class RequestContact {
  List<UserRequestData>? data;
  int? count;
  int totalCount = 0;

  RequestContact({this.data, this.count});

  RequestContact.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <UserRequestData>[];
      json['data'].forEach((v) {
        data!.add(UserRequestData.fromJson(v));
      });
    }
    count = json['count'];
    totalCount = json['total_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['count'] = count;
    data['total_count'] = totalCount;
    return data;
  }
}

class UserRequestData {
  String? userId;
  Address? address;
  Dob? dob;
  List<EmailAddresses>? emailAddresses;
  String? firstName;
  String? lastName;
  String? title;
  List<PhoneNumbers>? phoneNumbers;
  String? knownName;
  String? middleInitial;
  String? shortBio;
  String? avatarUrl;
  String? displayName;
  String? id;
  String? createdAt;
  bool? isAccepted;
  InvitingContact? invitingContact;

  UserRequestData({
    this.userId,
    this.address,
    this.dob,
    this.emailAddresses,
    this.firstName,
    this.lastName,
    this.title,
    this.phoneNumbers,
    this.knownName,
    this.middleInitial,
    this.shortBio,
    this.avatarUrl,
    this.displayName,
    this.id,
    this.createdAt,
    this.isAccepted,
    this.invitingContact,
  });

  UserRequestData.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'] ?? '';
    address =
        json['address'] != null ? Address.fromJson(json['address']) : null;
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
    invitingContact = json['inviting_contact'] != null
        ? InvitingContact.fromJson(json['inviting_contact'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    if (address != null) {
      data['address'] = address!.toJson();
    }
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
    data['inviting_contact'] = invitingContact;
    return data;
  }
}

class InvitingContact {
  String? email;
  String? knownName;
  String? displayName;

  InvitingContact({
    this.email,
    this.knownName,
    this.displayName,
  });

  factory InvitingContact.fromJson(Map<String, dynamic> json) =>
      InvitingContact(
        email: json['email'] ?? '',
        knownName: json['known_name'] ?? '',
        displayName: json['display_name'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'email': email,
        'known_name': knownName,
        'display_name': displayName,
      };
}

class Address {
  String? commonName;
  String? line1;
  String? line2;
  String? city;
  String? latLong;
  String? postalCode;
  String? stateRegion;
  String? countryCode;
  String? id;
  String? createdAt;

  Address(
      {this.commonName,
      this.line1,
      this.line2,
      this.city,
      this.latLong,
      this.postalCode,
      this.stateRegion,
      this.countryCode,
      this.id,
      this.createdAt});

  Address.fromJson(Map<String, dynamic> json) {
    commonName = json['common_name'] ?? '';
    line1 = json['line1'] ?? '';
    line2 = json['line2'] ?? '';
    city = json['city'] ?? '';
    latLong = json['lat_long'] ?? '';
    postalCode = json['postal_code'] ?? '';
    stateRegion = json['state_region'] ?? '';
    countryCode = json['country_code'] ?? '';
    id = json['id'] ?? '';
    createdAt = json['created_at'] ?? '';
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
    data['id'] = id;
    data['created_at'] = createdAt;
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

  EmailAddresses({this.address, this.label, this.isPrimary, this.isValidated});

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
  String? number;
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
