import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/src/response.dart' as rsp;
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/storage_key.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/storage_services/storage_services.dart';

import 'dio_exception.dart';

// import 'package:logger/logger.dart';

class CustomInterceptor extends Interceptor {
  static late String errorMessage;
  final Dio _dio;
  final storage = Get.find<StorageService>();

  // final _storage = Get.find<StorageService>();
  CustomInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Log.e('onError intercceptor === ${err.message}', error: err);
    if (err.response != null && err.response!.statusCode == 401) {
      // Generate new access token using refresh token
      final authService = Get.find<AuthenticationService>();
      final accessToken = await authService.renewToken();

      if (accessToken == 'Token Expired!') {
        String bearerToken =
            await storage.readString(StorageKey.bearerToken) ?? '';
        if (bearerToken.isNotEmpty) {
          showSessionExpiredDialog(Get.context!);
        }
        return;
      } else {
        err.requestOptions.headers['Authorization'] = 'Bearer $accessToken';
        // Repeat the request with the updated header
        return handler.resolve(await _dio.fetch(err.requestOptions));
      }
    }
    final options = err.requestOptions;
    final requestPath = options.baseUrl;
    var errorType = err.type;
    String myErrorMsg = '';
    if (err.error is SocketException) {
      // if(
      //   err.message
      // ){}
      myErrorMsg = 'NO INTERNET CONNECTION';
    } else {
      myErrorMsg = MyDioException.myDioError(err);
    }
    DioException myErr =
        err.copyWith(message: myErrorMsg, response: err.response);
    Log.d('=====>${options.method} request => $requestPath');
    Log.e('=====>Error: $errorType, Message: $myErrorMsg', error: myErr);
    FirebaseCrashlytics.instance.recordError(myErr, StackTrace.current);
    // throw myErrorMsg;
    return super.onError(myErr, handler);
  }

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final requestPath = options.baseUrl;
    if (requestPath == GlobalConstant.baseUrlProd ||
        requestPath == GlobalConstant.baseUrlDev) {
      options.headers.addAll({'x-caller': 'mobile'});
    }
    Log.d('=====>${options.method} request => $requestPath');
    log('=====> headers ==== ${options.headers}');
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(rsp.Response response, ResponseInterceptorHandler handler) {
    Log.d(
        'StatusCode: ${response.statusCode}, Data: ${response.data.toString()}');
    return super.onResponse(response, handler);
  }

  void showSessionExpiredDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          alignment: Alignment.center,
          title:
              Text('sessionTimeout'.tr, style: TextStyle(color: Colors.white)),
          content: Text('yourSessionHasExpired'.tr,
              style: TextStyle(color: Colors.white)),
          actions: [
            TextButton(
              child: Text('ok'.tr),
              onPressed: () {
                Get.back();
                final authService = Get.find<AuthenticationService>();
                authService.logout(isTokenExpired: true);
              },
            ),
          ],
        );
      },
    );
  }
}
