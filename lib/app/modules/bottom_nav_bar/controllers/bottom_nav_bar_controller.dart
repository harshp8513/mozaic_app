import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:super_tooltip/super_tooltip.dart';


class BottomNavBarController extends GetxController
    with WidgetsBindingObserver {
  final PersistentTabController navBarController =
      PersistentTabController(initialIndex: 0);
  SuperTooltipController superTooltipController =SuperTooltipController();
  RxInt tabIndex = 0.obs;
  RxBool hideNavBar = false.obs;

  void onTabChanged(int value) {
    tabIndex.value = value;
  }
}
