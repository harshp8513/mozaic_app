import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';
import 'package:mozaic/app/widgets/custom_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceTokenView extends StatefulWidget {
  const DeviceTokenView({super.key});

  @override
  State<DeviceTokenView> createState() => _DeviceTokenViewState();
}

class _DeviceTokenViewState extends State<DeviceTokenView> {
  SharedPreferences? prefs;
  String token = '';

  initPref() async {
    prefs = await SharedPreferences.getInstance();
    final String? pToken = prefs!.getString('DeviceToken');
    Log.d('pToken ==== $pToken');
    if (pToken != null) {
      token = pToken;
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    initPref();
  }

  static Future<void> copy(String text) async {
    if (text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: text));
      return;
    } else {
      throw ('Please enter a string');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        isLeadingWidget: true,
        isMiddleWidget: true,
        isTrailingWidget: true,
        padding:
            EdgeInsets.only(left: 20.w, right: 20.w, bottom: 16.h, top: 10.h),
        leadingWidget: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 30.w,
            width: 30.w,
            child: Image.asset(
              AppImages.back,
              fit: BoxFit.fill,
            ),
          ),
        ),
        middleWidget: Text(
          'deviceToken'.tr,
          style: interTextStyle.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textWhiteColor),
        ),
        trailingWidget: SizedBox(
          height: 30.w,
          width: 30.w,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Text(
              token,
              style: interTextStyle.copyWith(
                fontSize: 16.0.sp,
              ),
            ),
            SizedBox(height: 20.0.h),
            CustomButton(
              gradientDecoration: true,
              borderSide: BorderSide.none,
              buttonLabel: '',
              onPressed: () {
                Log.d('Token:$token');
                copy(token).then((value) {
                  Toast.successToast(message: 'Token copied successfully!');
                });
              },
              child: Text(
                'copy'.tr,
                style: customButtonTextStyle.copyWith(fontSize: 16.0.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
