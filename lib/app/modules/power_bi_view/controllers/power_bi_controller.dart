import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../data/app_colors.dart';
import '../../../services/authentication_service/authentication_service.dart';

class PowerBiController extends GetxController {
  WebViewController webViewController = WebViewController();
  final authService = Get.find<AuthenticationService>();
  RxBool isReportLoading = false.obs;
  final _apiServices = Get.find<ApiServices>();
  RxBool showError = false.obs;

  @override
  void onInit() {
    getReports();
    super.onInit();
  }

  String getHtmlContent(String embedUrl, accessToken, reportId) {
    return '''
  <!DOCTYPE html>
<html lang="en">
<head>
    <title>Power BI Embedded</title>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/powerbi-client/2.23.7/powerbi.min.js"></script>

<style>
    /* Set background color for the entire page */
    body, html {
        background-color: #171725; /* Dark background */
        margin: 0;
        padding: 0;
        height: 100%;
    }

    /* Set background color for the report container */
    #reportContainer {
        width: 100%;
        height: 100vh;
        background-color: transparent; /* Power BI report will blend with page */
    } 
       iframe {
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
        }
    </style>
</head>

<body>
<div id="reportContainer"></div>

<script>
    async function embedPowerBI() {
            const embedUrl = "${embedUrl}";
            const accessToken = "${accessToken}";
            const reportID = "${reportId}"; 
            const models = window['powerbi-client'].models;
        const embedConfig = {
            type: 'report',
            id: reportID,
            embedUrl: embedUrl,
            accessToken: accessToken,
            tokenType: models.TokenType.Embed,
            settings: {
                filterPaneEnabled: false,
                navContentPaneEnabled: false,
                background: models.BackgroundType.Transparent  // Makes Power BI background transparent
            }
        };

        const reportContainer = document.getElementById('reportContainer');
        const report = window.powerbi.embed(reportContainer, embedConfig);

        report.on("loaded", function () {
            report.updateSettings({
                background: models.BackgroundType.Transparent // Ensure Power BI report background is transparent
            });
        });
    }

    embedPowerBI();
</script>
</body>
</html>
''';
  }

  Future<void> getReports() async {
    try {
      isReportLoading.value = true;
      final response = await _apiServices.get(
          endPoint:
              '${ApiEndpoints.reports.replaceAll('null', authService.user.value.email.toString())}');

               log('API CALL :: ${ApiEndpoints.reports.replaceAll('null', authService.user.value.email.toString())}');

      if (response != null) {
        log('response.data === ${response.data}');
        if (response.statusCode == 200) {
          log('EmbedUrl :--- ${response.data['EmbedUrl']}');
          log('EmbedToken :--- ${response.data['EmbedToken']}');
          webViewController = WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..loadHtmlString(
              getHtmlContent(
                response.data['EmbedUrl']
                    .toString()
                    .split('&groupId=')
                    .first
                    .toString(),
                response.data['EmbedToken'].toString(),
                response.data['EmbedUrl']
                    .toString()
                    .split('&groupId=')
                    .first
                    .toString()
                    .split('?reportId=')
                    .last
                    .toString(),
              ),
              baseUrl: 'https://cdnjs.cloudflare.com/ajax/libs/powerbi-client/2.23.7/powerbi.min.js',
            )
            ..setBackgroundColor(AppColors.backgroundColor);

          NavigationDelegate(
            onPageFinished: (String url) {
              // webViewController.removeJavaScriptChannel(
              //     'document.body.style.overflow = \'hidden\';');
            },
          );

          update();

          isReportLoading.value = false;
        } else {
          // //displayNoContractFound();
          Get.back();
          isReportLoading.value = false;
          showError.value = true;
        }
      } else {
        //displayNoContractFound();
        Get.back();
        isReportLoading.value = false;
        showError.value = true;
      }
    } on DioException catch (dioErr) {
      //displayNoContractFound();
      Get.back();
      isReportLoading.value = false;
      showError.value = true;
      if (dioErr.response != null) {
        final data = dioErr.response!.data;
        Log.d('DATA - $data');
      } else {}
      Log.e('dioErr.toString() ==== ${dioErr.toString()}');
    } catch (err) {
      //displayNoContractFound();
      Get.back();
      isReportLoading.value = false;
      showError.value = true;
      Log.e('err.toString() ==== ${err.toString()}');
    }
  }
}
