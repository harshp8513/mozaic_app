import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

import '../../../data/app_colors.dart';
import '../../../data/app_images.dart';
import '../../../data/utils.dart';
import '../../../widgets/custom_text.dart';
import '../controllers/account_controller.dart';

class SelectLanguage extends StatefulWidget {
  const SelectLanguage({super.key});

  @override
  State<SelectLanguage> createState() => _SelectLanguageState();
}

class _SelectLanguageState extends State<SelectLanguage> {
  final c = Get.put(AccountController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'SelectLanguageView');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          SafeArea(
            child: Column(
              children: [
                CustomAppBar(
                  isLeadingWidget: true,
                  isMiddleWidget: false,
                  isTrailingWidget: true,
                  needCenteredLogo: true,
                  padding: EdgeInsets.only(
                      left: 20.w, right: 20.w, bottom: 16.h, top: 10.h),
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
                  trailingWidget: SizedBox(
                    height: 30.w,
                    width: 30.w,
                  ),
                ),
                SizedBox(
                  height: kHeight * 0.05,
                ),
                Expanded(
                  child: Column(
                    children: [
                      CustomText(
                          text: 'selectLanguage'.tr,
                          color: AppColors.appWhiteColor,
                          fontSize: 16,
                          fontWeight: FontWeight.normal),
                      DropdownButton<String>(
                        value: c.getSelectedLang(),
                        icon: const Icon(Icons.arrow_downward),
                        elevation: 16,
                        style: const TextStyle(color: AppColors.appWhiteColor),
                        underline: Container(
                          height: 2,
                          color: AppColors.appWhiteColor,
                        ),
                        onChanged: (String? value) {
                          c.setSelectedLang(value ?? '');
                        },
                        items: c.list.map<DropdownMenuItem<String>>(
                          (String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          },
                        ).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
