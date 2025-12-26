class CreateUserContact {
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
  String? displayName;
  String? avatarBytes;
  String? userId;
  String? object;

  CreateUserContact(
      {this.address,
      this.dob,
      this.emailAddresses,
      this.firstName,
      this.lastName,
      this.title,
      this.phoneNumbers,
      this.knownName,
      this.middleInitial,
      this.shortBio,
      this.displayName,
      this.avatarBytes,
      this.userId,
      this.object});

  CreateUserContact.fromJson(Map<String, dynamic> json) {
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
    displayName = json['display_name'] ?? '';
    avatarBytes = json['avatar_bytes'] ?? '';
    userId = json['user_id'] ?? '';
    object = json['object'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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
    data['display_name'] = displayName;
    data['avatar_bytes'] = avatarBytes;
    data['user_id'] = userId;
    data['object'] = object;
    return data;
  }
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

  Address(
      {this.commonName,
      this.line1,
      this.line2,
      this.city,
      this.latLong,
      this.postalCode,
      this.stateRegion,
      this.countryCode});

  Address.fromJson(Map<String, dynamic> json) {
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

  PhoneNumbers(
      {this.number,
      this.isMobile,
      this.countryCode,
      this.label,
      this.isPrimary,
      this.isValidated,
      this.digitalNumber});

  PhoneNumbers.fromJson(Map<String, dynamic> json) {
    number = json['number'] ?? '';
    isMobile = json['is_mobile'] ?? false;
    countryCode = json['country_code'] ?? '';
    label = json['label'] ?? '';
    isPrimary = json['is_primary'] ?? false;
    isValidated = json['is_validated'] ?? false;
    digitalNumber = json['digital_number'] ?? '';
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
    return data;
  }
}
