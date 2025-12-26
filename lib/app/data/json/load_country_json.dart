import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:mozaic/app/data/json/select_state_model.dart';

Future<List<CountriesModel>> loadCountriesFromAssets() async {
  final jsonString = await rootBundle.loadString('assets/json/countries.json');
  final jsonList = json.decode(jsonString) as List;
  return jsonList.map((jsonItem) => CountriesModel.fromJson(jsonItem)).toList();
}
