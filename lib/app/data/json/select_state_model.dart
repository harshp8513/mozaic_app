// To parse this JSON data, do
//
//     final countriesModel = countriesModelFromJson(jsonString);

import 'dart:convert';

List<CountriesModel> countriesModelFromJson(String str) =>
    List<CountriesModel>.from(
        json.decode(str).map((x) => CountriesModel.fromJson(x)));

String countriesModelToJson(List<CountriesModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CountriesModel {
  String name;
  String iso3;
  String iso2;
  String numericCode;
  String phoneCode;
  String capital;
  String currency;
  String currencyName;
  String currencySymbol;
  String tld;
  String native;
  String region;
  String regionId;
  String subregion;
  String subregionId;
  String nationality;
  List<Timezone>? timezones;
  Translations? translations;
  String latitude;
  String longitude;
  String emoji;
  String emojiU;
  List<States>? states;

  CountriesModel({
    this.name = '',
    this.iso3 = '',
    this.iso2 = '',
    this.numericCode = '',
    this.phoneCode = '',
    this.capital = '',
    this.currency = '',
    this.currencyName = '',
    this.currencySymbol = '',
    this.tld = '',
    this.native = '',
    this.region = '',
    this.regionId = '',
    this.subregion = '',
    this.subregionId = '',
    this.nationality = '',
    this.timezones,
    this.translations,
    this.latitude = '',
    this.longitude = '',
    this.emoji = '',
    this.emojiU = '',
    this.states,
  });

  factory CountriesModel.fromJson(Map<String, dynamic> json) => CountriesModel(
        name: json['name'] ?? '',
        iso3: json['iso3'] ?? '',
        iso2: json['iso2'] ?? '',
        numericCode: json['numeric_code'] ?? '',
        phoneCode: json['phone_code'] ?? '',
        capital: json['capital'] ?? '',
        currency: json['currency'] ?? '',
        currencyName: json['currency_name'] ?? '',
        currencySymbol: json['currency_symbol'] ?? '',
        tld: json['tld'] ?? '',
        native: json['native'] ?? '',
        region: json['region'] ?? '',
        regionId: json['region_id'] ?? '',
        subregion: json['subregion'] ?? '',
        subregionId: json['subregion_id'] ?? '',
        nationality: json['nationality'] ?? '',
        timezones: json['timezones'] == null
            ? []
            : List<Timezone>.from(
                json['timezones']!.map((x) => Timezone.fromJson(x))),
        translations: json['translations'] == null
            ? null
            : Translations.fromJson(json['translations']),
        latitude: json['latitude'] ?? '',
        longitude: json['longitude'] ?? '',
        emoji: json['emoji'] ?? '',
        emojiU: json['emojiU'] ?? '',
        states: json['states'] == null
            ? []
            : List<States>.from(json['states']!.map((x) => States.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'iso3': iso3,
        'iso2': iso2,
        'numeric_code': numericCode,
        'phone_code': phoneCode,
        'capital': capital,
        'currency': currency,
        'currency_name': currencyName,
        'currency_symbol': currencySymbol,
        'tld': tld,
        'native': native,
        'region': region,
        'region_id': regionId,
        'subregion': subregion,
        'subregion_id': subregionId,
        'nationality': nationality,
        'timezones': timezones == null
            ? []
            : List<dynamic>.from(timezones!.map((x) => x.toJson())),
        'translations': translations?.toJson(),
        'latitude': latitude,
        'longitude': longitude,
        'emoji': emoji,
        'emojiU': emojiU,
        'states': states == null
            ? []
            : List<dynamic>.from(states!.map((x) => x.toJson())),
      };
}

class States {
  int id;
  String name;
  String stateCode;
  String latitude;
  String longitude;
  String type;

  States({
    this.id = 0,
    this.name = '',
    this.stateCode = '',
    this.latitude = '',
    this.longitude = '',
    this.type = '',
  });

  factory States.fromJson(Map<String, dynamic> json) => States(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        stateCode: json['state_code'] ?? '',
        latitude: json['latitude'] ?? '',
        longitude: json['longitude'] ?? '',
        type: json['type'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'state_code': stateCode,
        'latitude': latitude,
        'longitude': longitude,
        'type': type,
      };
}

class Timezone {
  String zoneName;
  int gmtOffset;
  String gmtOffsetName;
  String abbreviation;
  String tzName;

  Timezone({
    this.zoneName = '',
    this.gmtOffset = 0,
    this.gmtOffsetName = '',
    this.abbreviation = '',
    this.tzName = '',
  });

  factory Timezone.fromJson(Map<String, dynamic> json) => Timezone(
        zoneName: json['zoneName'] ?? '',
        gmtOffset: json['gmtOffset'] ?? 0,
        gmtOffsetName: json['gmtOffsetName'] ?? '',
        abbreviation: json['abbreviation'] ?? '',
        tzName: json['tzName'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'zoneName': zoneName,
        'gmtOffset': gmtOffset,
        'gmtOffsetName': gmtOffsetName,
        'abbreviation': abbreviation,
        'tzName': tzName,
      };
}

class Translations {
  String kr;
  String ptBr;
  String pt;
  String nl;
  String hr;
  String fa;
  String de;
  String es;
  String fr;
  String ja;
  String it;
  String cn;
  String tr;

  Translations({
    this.kr = '',
    this.ptBr = '',
    this.pt = '',
    this.nl = '',
    this.hr = '',
    this.fa = '',
    this.de = '',
    this.es = '',
    this.fr = '',
    this.ja = '',
    this.it = '',
    this.cn = '',
    this.tr = '',
  });

  factory Translations.fromJson(Map<String, dynamic> json) => Translations(
        kr: json['kr'] ?? '',
        ptBr: json['pt-BR'] ?? '',
        pt: json['pt'] ?? '',
        nl: json['nl'] ?? '',
        hr: json['hr'] ?? '',
        fa: json['fa'] ?? '',
        de: json['de'] ?? '',
        es: json['es'] ?? '',
        fr: json['fr'] ?? '',
        ja: json['ja'] ?? '',
        it: json['it'] ?? '',
        cn: json['cn'] ?? '',
        tr: json['tr'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'kr': kr,
        'pt-BR': ptBr,
        'pt': pt,
        'nl': nl,
        'hr': hr,
        'fa': fa,
        'de': de,
        'es': es,
        'fr': fr,
        'ja': ja,
        'it': it,
        'cn': cn,
        'tr': tr,
      };
}
