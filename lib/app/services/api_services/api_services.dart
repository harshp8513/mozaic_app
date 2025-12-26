// ignore_for_file: unnecessary_brace_in_string_interps, avoid_print, unnecessary_string_interpolations, unused_catch_clause, use_rethrow_when_possible

import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:dio/src/response.dart' as dioResp;
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/tokenmodel.dart';
import 'package:mozaic/app/services/internet_service/internet_service.dart';

import '../../../flavors/build_config.dart';
import '../../data/storage_key.dart';
import '../storage_services/storage_services.dart';
import 'custom_interceptor.dart';

class ApiServices extends GetxService {
  static final String _baseUrl = BuildConfig.instance.config.baseUrl;
  static final String _auth0BaseUrl = BuildConfig.instance.config.auth0BaseUrl;
  late Dio dio;
  late Dio auth0Dio;
  late Dio auth0MgmtDio;
  final internetService = Get.put(InternetService());
  CancelToken? contactSearchToken;
  CancelToken? analyticsToken;

  @override
  onInit() {
    initProductApiServices();

    super.onInit();
  }

  Future<ApiServices> initProductApiServices() async {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    dio.interceptors.addAll([
      CustomInterceptor(dio),
      LogInterceptor(
        responseBody: true,
        error: true,
        requestHeader: false,
        responseHeader: false,
        request: false,
        requestBody: false,
      )
    ]);

    auth0Dio = Dio(
      BaseOptions(
        baseUrl: _auth0BaseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    auth0Dio.interceptors.addAll([
      CustomInterceptor(auth0Dio),
      LogInterceptor(
        responseBody: true,
        error: true,
        requestHeader: false,
        responseHeader: false,
        request: false,
        requestBody: false,
      )
    ]);

    auth0MgmtDio = Dio(
      BaseOptions(
        baseUrl: GlobalConstant.m2mAudience,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    auth0MgmtDio.interceptors.addAll([
      CustomInterceptor(auth0MgmtDio),
      LogInterceptor(
        responseBody: true,
        error: true,
        requestHeader: false,
        responseHeader: false,
        request: false,
        requestBody: false,
      )
    ]);

    return this;
  }

  Future<dioResp.Response?> getWithoutToken({required String endPoint}) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';

      try {
        final response = await dio.get(
          url,
          options: Options(),
        );
        Log.d('GET response WITHOUT TOKEN of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('GET REQUEST WITHOUT TOKEN ERROR for $endPoint ', error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> get(
      {required String endPoint,
      Map<String, dynamic>? queryParameters,
      String header = ''}) async {
    if (internetService.isConnected.isTrue) {
      if (endPoint == ApiEndpoints.getSearchContacts) {
        if (contactSearchToken != null) {
          contactSearchToken?.cancel();
        }
        contactSearchToken = CancelToken();
      }
      if (endPoint == ApiEndpoints.analytics) {
        if (analyticsToken != null) {
          analyticsToken?.cancel();
        }
        analyticsToken = CancelToken();
      }
      final url = '$_baseUrl$endPoint';
      final storage = Get.find<StorageService>();
      var token = await storage.readString(StorageKey.bearerToken);
      log('API token === $token');
      Map<String, dynamic> headers = {
        'accept': 'text/plain',
        'content-type': 'application/json',
        'authorization': 'Bearer ${token}',
      };
      if (header.isNotEmpty) {
        headers = {
          'accept': 'text/plain',
          'content-type': 'application/json',
          'authorization': 'Bearer ${token}',
          'user_id': header
        };
      }
      //var token = "eyJhbGciOiJSUzI1NiIsImtpZCI6ImI1bGNQSVJxdjNhODdvZWYtdVBwQU16Z1dnanY0dENnaUF1blpONjVCbWciLCJ0eXAiOiJKV1QifQ.eyJlbWFpbCI6ImRhcnNoYW4ucHJhamFwYXRpQGphbW1iZXIuY29tIiwiZ2l2ZW5OYW1lIjoiRGFyc2hhbiIsInN1cm5hbWUiOiJQcmFqYXBhdGkiLCJuYW1lIjoiRGFyc2hhbiBQcmFqYXBhdGkiLCJwaWN0dXJlIjoiaHR0cHM6Ly9saDMuZ29vZ2xldXNlcmNvbnRlbnQuY29tL2EvQUNnOG9jSlNscXlaQWZpd0c5eHFTSnI3RnBEM25VZS1EMFpjRzBtU1BrZW1tN2tRWjRNZE5RPXM5Ni1jIiwiaWRwIjoiZ29vZ2xlLmNvbSIsInN1YiI6ImY0MzA4OGMyLTIzN2UtNDE1Yy1iYjU5LTY4NzBmMmE3OTczZSIsInRpZCI6ImE4MThlZTMwLWNhZTAtNDI4Yy04ZmQzLWZmZmQ1YmQ3NzU5NCIsIm5vbmNlIjoiMDE4ZjBmMGYtNGU0Mi03MzVjLWFkMzItMDllNzg3ZjNmY2ZhIiwic2NwIjoiYWNjZXNzX2FzX3VzZXIiLCJhenAiOiJkZDMyMWZlOC03NTFjLTQ0YWUtYTI0OC0wNzQ0ZDRjZDg3ZGMiLCJ2ZXIiOiIxLjAiLCJpYXQiOjE3MTM5NjA3MTksImF1ZCI6ImI3OTRhOGYxLTIyNWUtNDk2Ni05ZGE2LTY0MmQ3NDBjZDkzNyIsImV4cCI6MTcxMzk2NDMxOSwiaXNzIjoiaHR0cHM6Ly9hdXRoZGV2LmphbW1iZXIuY29tL2E4MThlZTMwLWNhZTAtNDI4Yy04ZmQzLWZmZmQ1YmQ3NzU5NC92Mi4wLyIsIm5iZiI6MTcxMzk2MDcxOX0.isa7v5BjCpaRjYi9xCpZUUr0y25SvpZI6YwVZs3UUggcHiIu1TXd7RceW9JAQKXlY-POOtkgIBkpmMU_jZptJ2LM2vUQ0mRNgkSDfU2ofR6JXfg1S2XEGrVzsphrvLDSBDvO926aSFe408aEd7iO5jgc9D3ozE2XSnXMVIHDU1E347cgfVdqXFBEyDxSHGSze3oHWgt0rGLBpIZ7h-0SiHBeAfkS5ZhOC5nAEsmztx9u-5oXb0St_BfS6wEasbJ8K2mYlO8OF3sWo-HCKqCwWqETsk5hOGQ_dh7CO5c27P0BOhn4pup-ZHcNFmSAL_1epgoDD9Uwmwi3S25QZWkaaw";
      queryParameters?.removeWhere(
          (key, value) => value == null || value == '' || value == '');
      try {
        final response = await dio.get(
          url,
          options: Options(
            headers: headers,
          ),
          queryParameters: queryParameters,
          cancelToken: contactSearchToken,
        );
        Log.d('GET response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('GET REQUEST ERROR for $endPoint ', error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> authPost({
    required String endPoint,
    Object? reqData,
  }) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';
      final storage = Get.find<StorageService>();
      var token = await storage.readString(StorageKey.bearerToken);
      log('API token === $token');
      Map<String, dynamic> headers = {
        'accept': 'text/plain',
        'content-type': 'application/json',
      };

      try {
        final response = await dio.post(
          url,
          data: reqData,
          options: Options(
            headers: headers,
          ),
        );
        Log.d('POST response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Special handling for sendOtp endpoint
          if (endPoint == ApiEndpoints.mozaicAuthSendOtp) {
            if (e.response?.data is List) {
              // Handle list response
              var errorList = e.response?.data as List;
              if (errorList.isNotEmpty && errorList[0] is Map) {
                final errorData = errorList[0] as Map;
                if (errorData['ErrorMessage'] != null &&
                    errorData['ErrorNumber'] != null) {
                  throw '${errorData['ErrorMessage']} (${errorData['ErrorNumber']})';
                }
              }
            } else if (e.response?.data is Map) {
              // Handle map response
              final errorData = e.response?.data as Map;
              if (errorData['ErrorMessage'] != null &&
                  errorData['ErrorNumber'] != null) {
                throw '${errorData['ErrorMessage']} (${errorData['ErrorNumber']})';
              }
            }
          }
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> post({
    required String endPoint,
    Object? reqData,
  }) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';
      final storage = Get.find<StorageService>();
      var token = await storage.readString(StorageKey.bearerToken);
      log('API token === $token');
      Map<String, dynamic> headers = {
        'accept': 'text/plain',
        'content-type': 'application/json',
        'authorization': 'Bearer ${token}',
      };

      try {
        final response = await dio.post(
          url,
          data: reqData,
          options: Options(
            headers: headers,
          ),
        );
        Log.d('POST response of $endPoint === $response');
        return response;
      } catch (e) {
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        throw 'An error occurred';
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> postWithoutToken({
    required String endPoint,
    Object? reqData,
  }) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';

      try {
        final response = await dio.post(
          url,
          data: reqData,
          options: Options(
            headers: {
              'accept': 'text/plain',
              'content-type': 'application/json',
            },
          ),
        );
        Log.d('POST response WITHOUT TOKEN of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST REQUEST WITHOUT TOKEN ERROR for $endPoint ', error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        rethrow;
      }
    } else {
      return null;
    }
  }

  // Helpers for the Auth0 APIs calling
  Future<dioResp.Response?> getAuth0(
      {required String endPoint, String token = ''}) async {
    if (internetService.isConnected.isTrue) {
      var accessToken = token;
      if (token == '') {
        final storage = Get.find<StorageService>();
        var token = await storage.readString(StorageKey.auth0TokenData);
        log('API token === $token');
        if (token == null) {
          return null;
        }
        Map<String, dynamic> tokenDetails = json.decode(token);
        TokenModel tokenObj = TokenModel.fromJson(tokenDetails);
        accessToken = tokenObj.accessToken;
      }

      try {
        final response = await auth0Dio.get(
          '$endPoint',
          options: Options(
            headers: {
              'authorization': 'Bearer ${accessToken}',
            },
          ),
        );
        Log.d('GET auth0 response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('GET auth0 REQUEST ERROR for $endPoint ', error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> postAuth0({
    required String endPoint,
    Object? reqData,
  }) async {
    if (internetService.isConnected.isTrue) {
      try {
        final response = await auth0Dio.post(
          '$endPoint',
          data: reqData,
          options: Options(
            headers: {
              'content-type': 'application/json',
            },
          ),
        );
        Log.d('POST auth0 response WITHOUT TOKEN of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST auth0 REQUEST WITHOUT TOKEN ERROR for $endPoint ',
            error: e);
        if (e is DioException) {
          Log.e('POST REQUEST ERROR for $endPoint ', error: e);
          // Check if the response data is a Map
          if (e.response?.data is List) {
            // Handle the case where the response data is a list of maps
            var errorList = e.response?.data as List;
            if (errorList.isNotEmpty && errorList[0] is Map) {
              throw (errorList[0]['ErrorMessage'] ?? 'An error occurred');
            }
          } else if (e.response?.data is Map) {
            throw (e.response?.data['ErrorMessage'] ?? 'An error occurred');
          } else if (e.response?.data is String) {
            throw e.response?.data;
          }
          throw 'An error occurred';
        }
        Log.e('POST REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> put({
    required String endPoint,
    Object? reqData,
    Map<String, dynamic>? extraHeaders,
  }) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';
      final storage = Get.find<StorageService>();
      var token = await storage.readString(StorageKey.bearerToken);
      log('API token === $token');
      Log.d('put() === $reqData');
      final Map<String, dynamic> headers = {
        'accept': 'text/plain',
        'content-type': 'application/json-patch+json',
        'authorization': 'Bearer $token',
      };

      if (extraHeaders != null) {
        headers.addAll(extraHeaders);
      }
      try {
        final response = await dio.put(
          url,
          data: reqData,
          options: Options(
            headers: headers,
          ),
        );
        Log.d('PUT response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('PUT REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> delete({
    required String endPoint,
    Object? reqData,
    Map<String, dynamic>? queryParameters,
  }) async {
    if (internetService.isConnected.isTrue) {
      final url = '$_baseUrl$endPoint';
      final storage = Get.find<StorageService>();
      var token = await storage.readString(StorageKey.bearerToken);
      log('API token === $token');
      try {
        final response = await dio.delete(
          url,
          data: reqData,
          queryParameters: queryParameters,
          options: Options(
            headers: {
              'accept': 'text/plain; x-api-version=1.0',
              'content-type': 'application/json',
              'authorization': 'Bearer ${token}',
            },
          ),
        );
        Log.d('DELETE response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('DELETE REQUEST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> generateMgmtToken(
      {required String endPoint,
      Object? reqData,
      String token = '',
      Map<String, String>? headers}) async {
    if (internetService.isConnected.isTrue) {
      Dio d = Dio(
        BaseOptions(
          baseUrl: GlobalConstant.m2mAudience,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      d.interceptors.addAll([
        CustomInterceptor(auth0Dio),
        LogInterceptor(
          responseBody: true,
          error: true,
          requestHeader: false,
          responseHeader: false,
          request: false,
          requestBody: false,
        )
      ]);
      try {
        final response = await d.post(
          '$endPoint',
          data: reqData,
          options: Options(
            headers: token == ''
                ? {'content-type': 'application/json', ...(headers ?? {})}
                : {
                    'content-type': 'application/json',
                    'Authorization': 'Bearer $token',
                    ...(headers ?? {})
                  },
          ),
        );
        Log.d('POST respponse of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> postMgmtAPIs({
    required String endPoint,
    required Object reqData,
    required String mgmtToken,
  }) async {
    if (internetService.isConnected.isTrue) {
      try {
        final response = await auth0MgmtDio.post(
          '$endPoint',
          data: reqData,
          options: Options(headers: {
            'content-type': 'application/json',
            'accept': 'application/json',
            'authorization': 'Bearer $mgmtToken'
          }),
        );
        Log.d('POST response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> getMgmtAPIs({
    required String endPoint,
    Map<String, dynamic>? queryParameters,
    required String mgmtToken,
  }) async {
    if (internetService.isConnected.isTrue) {
      try {
        final response = await auth0MgmtDio.get(
          '$endPoint',
          queryParameters: queryParameters ?? {},
          options: Options(headers: {
            'content-type': 'application/json',
            'accept': 'application/json',
            'authorization': 'Bearer $mgmtToken'
          }),
        );
        Log.d('POST response of $endPoint === $response');
        return response;
      } catch (e) {
        Log.e('POST ERROR for $endPoint ', error: e);
        throw e;
      }
    } else {
      return null;
    }
  }

  Future<dioResp.Response?> getVersion(String installedVersion) async {
  if (internetService.isConnected.isTrue) {
    final url = '$_baseUrl${ApiEndpoints.checkVersion}';
    final storage = Get.find<StorageService>();
    final token = await storage.readString(StorageKey.bearerToken) ?? '';

    // Instead of using jsonEncode(...), build a raw JSON string:
    final xClientVersion = '{"client":"mobile","version":"$installedVersion"}';

     // Build your headers
    final Map<String, dynamic> headers = {
      'accept': 'application/json',
      'content-type': 'application/json',
      'authorization': 'Bearer $token',
      'x-client-version': xClientVersion,
    };

    // Manually log them
    log('Request Headers for /api/version => $headers');

    try {
      final response = await dio.get(
        url,
        options: Options(
        headers: headers,
          // Optionally remove this if the server returns valid JSON:
          responseType: ResponseType.plain,
        ),
      );

      // Print the raw response for debugging
      print('Raw response: ${response.data}');
      print('Raw response Header: ${response.headers}');

      // Check if there's an x-upgrade-status header
      final upgradeStatus = response.headers.value('x-upgrade-status');
      print('x-upgrade-status: $upgradeStatus');

      return response;
    } catch (e) {
      if (e is DioException) {
        print('Error status code: ${e.response?.statusCode}');
        print('Error data: ${e.response?.data}');
      }
      rethrow;
    }
  } else {
    return null; // No internet
  }
}



}
