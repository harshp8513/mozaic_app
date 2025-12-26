import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/user_account_view/views/account_information/business_account_information_view.dart';
import 'package:mozaic/app/modules/user_account_view/views/account_information/individual_account_information_view.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

class AccountInformationView extends StatefulWidget {
  const AccountInformationView({super.key});

  @override
  State<AccountInformationView> createState() => _AccountInformationViewState();
}

class _AccountInformationViewState extends State<AccountInformationView> {
  final authService = Get.find<AuthenticationService>();

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'AccountInformationView');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => disposeKeyboard(),
      child: Scaffold(
        body: Column(
          children: [
            CustomAppBar(
              isLeadingWidget: true,
              isMiddleWidget: false,
              isTrailingWidget: false,
              bottomSafeArea: false,
              padding: EdgeInsets.only(
                  left: 20.w, right: 20.w, bottom: 16.h, top: 30.h),
              leadingWidget: GestureDetector(
                onTap: () => Get.back(),
                child: SizedBox(
                  height: 30.h,
                  width: 30.w,
                  child: Image.asset(
                    AppImages.back,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
            authService.user.value.entityType == 'organization'
                ? BusinessAccountInformationView()
                : IndividualAccountInformationView(),
          ],
        ),
      ),
    );
  }
}
