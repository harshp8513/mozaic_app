import 'dart:convert';

import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  static late SharedPreferences _sharedPreferences;
  @override
  void onInit() async {
    _sharedPreferences = await SharedPreferences.getInstance();
    super.onInit();
  }

  void writeString({required String key, required String value}) async {
    try {
      Log.d('$key storage called');
      await _sharedPreferences.setString(key, value);
    } catch (e) {
      Log.e('write method error ==== ${e.toString()}', error: e);
    }
  }

  void writeBool({required String key, required bool value}) async {
    try {
      Log.d('$key bool storage called');
      await _sharedPreferences.setBool(key, value);
    } catch (e) {
      Log.e('write bool method error ==== ${e.toString()}', error: e);
    }
  }

  Future<String?> readString(String key) async {
    try {
      String? str = _sharedPreferences.getString(key);
      if (str != null) {
        return str;
      } else {
        return null;
      }
    } catch (e) {
      Log.e('read method error ==== ${e.toString()}', error: e);
      return e.toString();
    }
  }

  Future<bool?> readBool(String key) async {
    try {
      bool? value = _sharedPreferences.getBool(key);
      if (value != null) {
        return value;
      } else {
        return null;
      }
    } catch (e) {
      Log.e('read bool method error ==== ${e.toString()}', error: e);
      return false;
    }
  }

  void writeListString(
      {required String key, required List<dynamic> value}) async {
    try {
      Log.d('$key storage called');
      List<String> jsonStringList =
          value.map((v) => jsonEncode(v.toJson())).toList();
      await _sharedPreferences.setStringList(key, jsonStringList);
    } catch (e) {
      Log.e('write method error ==== ${e.toString()}', error: e);
    }
  }

  Future<List<String>?> readListString(String key) async {
    try {
      List<String>? str = _sharedPreferences.getStringList(key);
      if (str != null) {
        return str;
      } else {
        return [];
      }
    } catch (e) {
      Log.e('read method error ==== ${e.toString()}', error: e);
      throw Exception(e);
    }
  }

  Future<bool> containsKey(String key) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.containsKey(key);
  }

  Future<void> removeFromStorageKeys({required List<String> listKey}) async {
    // await _sharedPreferences.clear();
    listKey.forEach((element) async {
      await _sharedPreferences.remove(element);
    });
  }

  Future<void> clearStorage() async {
    await _sharedPreferences.clear();
  }
}
