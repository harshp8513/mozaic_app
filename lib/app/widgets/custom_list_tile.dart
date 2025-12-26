import 'package:flutter/material.dart';

Widget listTile({
  Widget leading = const SizedBox(),
  Widget title = const SizedBox(),
  Widget subTitle = const SizedBox(),
  Widget trailing = const SizedBox(),
  Widget threeLine = const SizedBox(),
  double spaceTitleSubTitle = 13.0,
  double spaceLeadingTitle = 10.0,
  double spaceSubTitleThreeLine = 0,
}) {
  return Row(
    children: [
      leading,
      SizedBox(width: spaceLeadingTitle),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            title,
            SizedBox(height: spaceTitleSubTitle),
            subTitle,
            SizedBox(height: spaceSubTitleThreeLine),
            threeLine,
          ],
        ),
      ),
      trailing,
    ],
  );
}

Widget leadingTopListTile({
  Widget leading = const SizedBox(),
  Widget title = const SizedBox(),
  Widget subTitle = const SizedBox(),
  Widget trailing = const SizedBox(),
  Widget threeLine = const SizedBox(),
  double spaceTitleSubTitle = 13.0,
  double spaceTitleTrailing = 13.0,
  double spaceLeadingTitle = 25.0,
  double spaceSubTitleThreeLine = 0,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      leading,
      SizedBox(width: spaceLeadingTitle),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            title,
            SizedBox(height: spaceTitleSubTitle),
            subTitle,
            SizedBox(height: spaceSubTitleThreeLine),
            threeLine,
          ],
        ),
      ),
      SizedBox(width: spaceTitleTrailing),
      trailing,
    ],
  );
}
