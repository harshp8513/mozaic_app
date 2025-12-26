import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/modules/ai_split/view/ai_split_generation_view.dart';
import 'package:mozaic/app/modules/dashboard/views/dashboard_view.dart';
import 'package:mozaic/app/modules/network/views/network_tab_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/payment_tab_view.dart';
import 'package:mozaic/app/modules/splits/views/split_dashboard_view.dart';
import 'package:mozaic/app/widgets/shimmer/custom_image_gradient.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import '../../../data/app_colors.dart';
import '../../../data/app_images.dart';
import '../../../data/text_styles.dart';
import '../../../data/utils.dart';
import '../../power_bi_view/views/power_bi_view.dart';
import '../controllers/bottom_nav_bar_controller.dart';

class BottomNavBarView extends GetView<BottomNavBarController> {
  const BottomNavBarView({Key? key}) : super(key: key);

  List<PersistentTabConfig> _navBarsItems() {
    final double iconSize = 32.w;
    final double fontSize = 12.sp;
    return [
      PersistentTabConfig(
        item: ItemConfig(
          icon: controller.tabIndex.value == 0
              ? ImageGradient.linear(
                  svgPicture: SvgPicture.asset(
                    AppImages.homeGrey,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  colors: const [
                    Color(0xFF9624FF),
                    Color(0xFF55BDFF),
                  ],
                )
              : SvgPicture.asset(
                  AppImages.homeGrey,
                  width: iconSize,
                  height: iconSize,
                  colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                ),
          inactiveForegroundColor: AppColors.secondaryTextColor,
          activeForegroundColor: Colors.white,
          textStyle: interTextStyle.copyWith(
            fontSize: fontSize,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        screen: const DashboardView(),
      ),
      // Second item
      PersistentTabConfig(
        item: ItemConfig(
          icon: controller.tabIndex.value == 1
              ? ImageGradient.linear(
                  svgPicture: SvgPicture.asset(
                    AppImages.moneyGrey,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  colors: const [
                    Color(0xFF9624FF),
                    Color(0xFF55BDFF),
                  ],
                )
              : SvgPicture.asset(
                  AppImages.moneyGrey,
                  width: iconSize,
                  height: iconSize,
                  colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                ),
          inactiveForegroundColor: AppColors.secondaryTextColor,
          activeForegroundColor: Colors.white,
          textStyle: interTextStyle.copyWith(
            fontSize: fontSize,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        screen: const PaymentTabView(),
      ),
      // Middle item
      PersistentTabConfig(
        item: ItemConfig(
          icon: controller.tabIndex.value == 2
              ? ImageGradient.linear(
                  svgPicture: SvgPicture.asset(
                    AppImages.shareGrey,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  colors: const [
                    Color(0xFF9624FF),
                    Color(0xFF55BDFF),
                  ],
                )
              : SvgPicture.asset(
                  AppImages.shareGrey,
                  width: iconSize,
                  height: iconSize,
                  colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                ),
          inactiveForegroundColor: AppColors.secondaryTextColor,
          activeForegroundColor: Colors.white,
          textStyle: interTextStyle.copyWith(
            fontSize: fontSize,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        screen: SplitDashboardView(),
      ),
      // Fourth item
      PersistentTabConfig(
        item: ItemConfig(
          icon: controller.tabIndex.value == 3
              ? ImageGradient.linear(
                  svgPicture: SvgPicture.asset(
                    AppImages.chartGrey,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  colors: const [
                    Color(0xFF9624FF),
                    Color(0xFF55BDFF),
                  ],
                )
              : SvgPicture.asset(
                  AppImages.chartGrey,
                  width: iconSize,
                  height: iconSize,
                  colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                ),
          inactiveForegroundColor: AppColors.secondaryTextColor,
          activeForegroundColor: Colors.white,
          textStyle: interTextStyle.copyWith(
            fontSize: fontSize,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        screen: PowerBIWebView(),
      ),
      // Last item
      PersistentTabConfig(
        item: ItemConfig(
          icon: controller.tabIndex.value == 4
              ? ImageGradient.linear(
                  svgPicture: SvgPicture.asset(
                    AppImages.contactsGrey,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                  colors: const [
                    Color(0xFF9624FF),
                    Color(0xFF55BDFF),
                  ],
                )
              : SvgPicture.asset(
                  AppImages.contactsGrey,
                  width: iconSize,
                  height: iconSize,
                  colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
                ),
          inactiveForegroundColor: AppColors.secondaryTextColor,
          activeForegroundColor: Colors.white,
          textStyle: interTextStyle.copyWith(
            fontSize: fontSize,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        screen: const NetworkTabView(),
      ),
      // PersistentTabConfig(
      //   item: ItemConfig(
      //     icon: controller.tabIndex.value == 5
      //         ? ImageGradient.linear(
      //             svgPicture: SvgPicture.asset(
      //               AppImages.userGrey,
      //               width: iconSize,
      //               height: iconSize,
      //               colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      //             ),
      //             colors: const [
      //               Color(0xFF9624FF),
      //               Color(0xFF55BDFF),
      //             ],
      //           )
      //         : SvgPicture.asset(
      //             AppImages.userGrey,
      //             width: iconSize,
      //             height: iconSize,
      //             colorFilter: ColorFilter.mode(AppColors.secondaryTextColor, BlendMode.srcIn),
      //           ),
      //     // title: 'Account'.tr,
      //     inactiveForegroundColor: AppColors.secondaryTextColor,
      //     activeForegroundColor: Colors.white,
      //     textStyle: interTextStyle.copyWith(
      //       fontSize: fontSize,
      //       letterSpacing: 1,
      //       fontWeight: FontWeight.w700,
      //     ),
      //   ),
      //   screen: AccountView(),
      // ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Obx(
        () => PersistentTabView(
          tabs: _navBarsItems(),
          controller: controller.navBarController,
          hideNavigationBar: controller.hideNavBar.value,
          onTabChanged: (value) {
            disposeKeyboard();
            controller.onTabChanged(value);
            controller.superTooltipController.hideTooltip();
          },
          handleAndroidBackButtonPress: true,
          resizeToAvoidBottomInset: true,
          stateManagement: true,
          navBarHeight: 68,
          popAllScreensOnTapOfSelectedTab: true,
          popActionScreens: PopActionScreensType.all,
          navBarBuilder: (navBarConfig) {
            return Style1BottomNavBar(
              navBarConfig: navBarConfig.copyWith(),
              navBarDecoration: const NavBarDecoration(
                color: AppColors.black,
              ),
            );
          },
          screenTransitionAnimation: const ScreenTransitionAnimation(
            curve: Curves.ease,
            duration: Duration(milliseconds: 200),
          ),
          navBarOverlap: NavBarOverlap.none(),
        ),
      ),
      // Positioned(
      //   bottom: MediaQuery.of(context).padding.bottom + 8,
      //   left: 0,
      //   right: 0,
      //   child: Center(
      //     child: GestureDetector(
      //       onTap: () {
      //         Get.to(() => AiSplitGenerationView());
      //       },
      //       child: Image.asset(
      //         AppImages.icAI,
      //         width: MediaQuery.of(context).size.width * 0.12,
      //         height: MediaQuery.of(context).size.width * 0.12,
      //       ),
      //     ),
      //   ),
      // ),
    ]);
  }
}