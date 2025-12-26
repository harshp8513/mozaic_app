import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/bottom_nav_bar/controllers/bottom_nav_bar_controller.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/internet_service/internet_service.dart';

class NoInternetConnection extends StatefulWidget {
  const NoInternetConnection({super.key});

  @override
  State<StatefulWidget> createState() => _NoInternetConnectionState();
}

class _NoInternetConnectionState extends State<NoInternetConnection> {
  final internetService = Get.find<InternetService>();
  final authService = Get.find<AuthenticationService>();
  final bottomNavController = Get.put(BottomNavBarController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => Positioned(
        top: MediaQuery.of(context).padding.top,
        child: AnimatedOpacity(
            opacity: internetService.isConnected.isFalse ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 1000),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1000),
              height: internetService.isConnected.isFalse ? 50 : 0,
              width: kWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(0.0.w)),
                color: internetService.isConnected.isFalse
                    ? const Color(0xFFEB1414)
                    : const Color(0xFF22C55E),
              ),
              child: Center(
                  child: Text(
                internetService.isConnected.isFalse
                    ? 'No Internet Connection, please try again.'
                    : 'Internet Connection available.',
                style: interTextStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.5),
              )),
            ))));
  }
}
