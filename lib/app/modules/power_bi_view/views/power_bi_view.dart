import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../data/app_colors.dart';
import '../../../data/text_styles.dart';
import '../controllers/power_bi_controller.dart';

class PowerBIWebView extends StatefulWidget {
  const PowerBIWebView({
    Key? key,
  }) : super(key: key);

  @override
  _PowerBIWebViewState createState() => _PowerBIWebViewState();
}

class _PowerBIWebViewState extends State<PowerBIWebView> {

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PowerBIWebView');
  }

  final powerBIController = Get.put(PowerBiController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          'insights'.tr,
          style: interTextStyle.copyWith(
            fontSize: 20.0.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: Obx(
        () => powerBIController.isReportLoading.value
            ? Center(
                child: CircularProgressIndicator(),
              )
            : powerBIController.showError.value
                ? Center(
                    child: Text(
                      'noReportFound'.tr,
                      style: interTextStyle.copyWith(
                        color: Colors.white,
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : WebViewWidget(
                    controller: powerBIController.webViewController,
                  ),
      ),
    );
  }
}
