import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/auth0_signup_view.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/store_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../services/authentication_service/authentication_service.dart';

class SplashViewView extends StatefulWidget {
  const SplashViewView({Key? key}) : super(key: key);

  @override
  State<SplashViewView> createState() => _SplashViewViewState();
}

class _SplashViewViewState extends State<SplashViewView> {

  final authService = Get.find<AuthenticationService>();
  late Timer _timer;
  final _checker = AppVersionChecker();

  // This variable will hold the installed version for the API call.
  String _installedVersion = '0.0.0';

  bool apiForceUpdate = false;
  String apiUpgradeStatus = 'none';
  // bool appForceUpdate = false;
  final apiServices = Get.find<ApiServices>();

  Future<void> checkVersion() async {
    try {
      await PackageInfo.fromPlatform().then((info) {
        _installedVersion = info.version;
      });
      final apiResponse = await apiServices.getVersion(_installedVersion);
      if (apiResponse != null && apiResponse.statusCode == 200) {
        apiUpgradeStatus = apiResponse.headers.value('x-upgrade-status') ?? 'none';
        if (kDebugMode) {
          print('API x-upgrade-status: $apiUpgradeStatus');
        }
        if (apiUpgradeStatus == 'required') {
          apiForceUpdate = true;
        } else if (apiUpgradeStatus == 'not-required') {
          apiForceUpdate = false;
        } else if (apiUpgradeStatus == 'recommended') {
          apiForceUpdate = false;
        } else {
          apiForceUpdate = false;
        }
      }
      // await updateResult();
    } catch (e) {
      apiForceUpdate = false;
      if (kDebugMode) {
        print('Error calling API version: $e');
      }
    }
  }

  Future<void> updateResult() async {
    try {
      final updateResult = await _checker.checkUpdate();
      if (kDebugMode) {
        print('AppVersionChecker: canUpdate: ${updateResult.canUpdate}');
        print('currentVersion: ${updateResult.currentVersion}');
        print('newVersion: ${updateResult.newVersion}');
        print('appURL: ${updateResult.appURL}');
      }
      if (updateResult.canUpdate) {
        // appForceUpdate = true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in checkUpdate: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SplashViewView');
    checkVersion();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) async {
      // if (apiForceUpdate || appForceUpdate) {
      if (apiForceUpdate) {
        _timer.cancel();
        Get.offAllNamed(Routes.FORCE_UPGRADE_VIEW);
      } else if (apiUpgradeStatus == 'recommended') {
        _showRecommendedUpgradeDialog();
      } else {
        if (authService.isLoggedIn.isTrue) {
          if (authService.isLoading.isFalse) {
            _timer.cancel();
            Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
          }
        } else {
          _timer.cancel();
          Get.offAll(const Auth0SignUpView());
        }
      }

      // if (Platform.isIOS) {
      //   _checker.checkUpdate().then((value) {
      //     if (kDebugMode) {
      //       print('canUpdate -----  ${value.canUpdate}');
      //       print('currentVersion -----  ${value.currentVersion}');
      //       print('newVersion -----  ${value.newVersion}');
      //       print('appURL -----  ${value.appURL}');
      //       print('errorMessage -----  ${value.errorMessage}');
      //     }
      //     if (value.canUpdate) {
      //       _timer.cancel();
      //       Get.offAllNamed(Routes.FORCE_UPGRADE_VIEW);
      //     } else {
      //       if (authService.isLoggedIn.isTrue) {
      //         if (authService.isLoading.isFalse) {
      //           _timer.cancel();
      //           Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
      //         }
      //       } else {
      //         _timer.cancel();
      //         Get.offAll(const Auth0SignUpView());
      //       }
      //     }
      //   });
      // } else {
      //   if (authService.isLoggedIn.isTrue) {
      //     if (authService.isLoading.isFalse) {
      //       _timer.cancel();
      //       Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
      //     }
      //   } else {
      //     _timer.cancel();
      //     Get.offAll(const Auth0SignUpView());
      //   }
      // }
    });
  }

  void _showRecommendedUpgradeDialog() {
    Get.defaultDialog(
      title: 'upgradeAvailable'.tr,
      middleText: 'updateSoon'.tr,
      textConfirm: 'upgrade'.tr,
      textCancel: 'later'.tr,
      onConfirm: () {
        // Launch your store link if needed.
        Get.back();
      },
      onCancel: () {},
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: kHeight,
        width: kWidth,
        color: Colors.black,
        child: Image(
          image: AssetImage(
            AppImages.splash_screen,
          ),
        ),
      ),
    );
  }

// @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     body: Container(
//       color: Colors.black,
//       child: Stack(
//         children: [
//           Positioned(
//             top: kHeight * 0.34, // 39% of screen height
//             left: (kWidth - 254) / 2,
//             child: Image(
//               color: Colors.white,
//               image: AssetImage(
//                 AppImages.splash_logo,
//               ),
//               height: 94,
//               width: 254,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
}
