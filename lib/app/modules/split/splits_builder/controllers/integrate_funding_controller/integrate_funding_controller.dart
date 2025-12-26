import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:url_launcher/url_launcher.dart';

class IntegrateFundingController extends GetxController {
  final _apiServices = Get.find<ApiServices>();
  
  // Observable to track authentication status
  final RxBool isLoading = false.obs;
  
  Future<bool> youtubeAuth() async {
    try {
      isLoading.value = true;
      
      final response = await _apiServices.get(
        endPoint: '${ApiEndpoints.youtubeAuth}?IsSmartAuth=false',
      );
      if (response != null) {
        if (response.statusCode == 200) {
          var data = response.data;
          Log.d('DATA :: ${data['auth_url']}');
          openLinkInSystemBrowser(data['auth_url']);
        } else {
          Toast.errorToast(message: 'somethingWentWrong'.tr);
        }
        return true;
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
        return false;
      }
    } on DioException catch (dioErr) {
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      } else {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
      return false;
    } catch (err) {
      if (err != null && err.toString() != '') {
        Toast.errorToast(message: err.toString());
      } else {
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
      Log.e('dioErr.toString() ==== ${err.toString()}');
      return false;
    }
  }

  // Use this method for Google authentication
  void openLinkInSystemBrowser(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication 
        );
      } else {
        Log.d('Could not launch in system browser $uri');
        Toast.errorToast(message: 'somethingWentWrong'.tr);
      }
    } catch (e) {
      Log.e('Error in openLinkInSystemBrowser: ${e.toString()}');
      Toast.errorToast(message: 'somethingWentWrong'.tr);
    }
  }
}
