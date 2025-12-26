import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';

class InternetService extends GetxService {
  final RxList<ConnectivityResult> _connectionStatus =
      [ConnectivityResult.none].obs;
  RxBool isConnected = true.obs;
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void onInit() async {
    super.onInit();
    initConnectivity();
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initConnectivity() async {
    late List<ConnectivityResult> result;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      result = await _connectivity.checkConnectivity();
      _connectionStatus.value = result;
      isConnected.value = result[0] != ConnectivityResult.none;
      Log.d('initConnectivity() initial state : ${isConnected.isTrue}');
    } on PlatformException catch (e) {
      Log.e('Couldn\'t check connectivity status $e');
      return;
    }

    return _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    _connectionStatus.value = result;
    isConnected.value = result[0] != ConnectivityResult.none;
    Log.d(
        'initConnectivity() Connectivity state changed: ${isConnected.isTrue}');
  }
}
