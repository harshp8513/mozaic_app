import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/log.dart';

class MyDioException implements Exception {
  static late String errorMessage;

  static String myDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        return errorMessage = 'Request to the server was cancelled.';

      case DioExceptionType.connectionTimeout:
        return errorMessage = 'Connection timed out.';

      case DioExceptionType.receiveTimeout:
        return errorMessage = 'Receiving timeout occurred.';

      case DioExceptionType.sendTimeout:
        return errorMessage = 'Request send timeout.';
      case DioExceptionType.connectionError:
        return errorMessage = 'no internet connection.';

      case DioExceptionType.badResponse:
        return errorMessage = _handleStatusCode(dioError);

      case DioExceptionType.unknown:
        return errorMessage = 'Unexpected error occurred.';

      default:
        return errorMessage = 'somethingWentWrong'.tr;
    }
  }

  static String _handleStatusCode(DioException dioError) {
    Log.e('_handleStatusCode data ==== ${dioError.response}');
    try {
      if (dioError.response!.statusCode! >= 400 ||
          dioError.response!.statusCode! < 500) {
        final data = dioError.response!.data;
        // return data!['message'] ??
        //     data!['error_description'] ??
        //     'somethingWentWrong+1'.tr;
        if (data is List && data.isNotEmpty) {
          final firstItem = data[0];
          return firstItem['ErrorMessage'] ?? 'somethingWentWrong'.tr;
        }
        if (data is Map) {
          return data['ErrorMessage'] ??
              data['message'] ??
              'somethingWentWrong'.tr;
        }
          return 'somethingWentWrong'.tr;
      } else if (dioError.response!.statusCode! >= 500 ||
          dioError.response!.statusCode! < 600) {
        final data = dioError.response!.data;
        return data['message'] ??
            data['error_description'] ??
            'somethingWentWrong'.tr;
      } else {
        return 'somethingWentWrong'.tr;
      }
    } catch (err) {
      return 'somethingWentWrong'.tr;
    }
  }

  @override
  String toString() => errorMessage;
}
