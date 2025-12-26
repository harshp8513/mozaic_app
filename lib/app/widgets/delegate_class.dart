import 'package:flutter/material.dart';

class Delegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final EdgeInsetsGeometry margin;

  Delegate(
    this.tabBar,
    this.margin,
  );

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).appBarTheme.backgroundColor,
      margin: margin,
      child: tabBar,
    );
  }

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}
