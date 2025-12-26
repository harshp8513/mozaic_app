import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:timelines/timelines.dart';

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Timeline.tileBuilder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            theme: TimelineThemeData(
              nodePosition: 0,
              connectorTheme: ConnectorThemeData(
                thickness: 3.0,
                color: Color(0xffd3d3d3),
              ),
              indicatorTheme: IndicatorThemeData(
                size: 15.0,
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: 20.0),
            builder: TimelineTileBuilder.connected(
              contentsBuilder: (context, contentIndex) => leadingTopListTile(
                title: Text(
                  activityData[contentIndex]['title'],
                  style: interTextStyle.copyWith(
                    fontSize: 14.0.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                subTitle: Text(
                  activityData[contentIndex]['subTitle'],
                  style: interTextStyle.copyWith(
                    fontSize: 12.0.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryTextColor,
                  ),
                ),
                spaceLeadingTitle: 12.0,
                spaceTitleSubTitle: 4.0,
              ),
              connectorBuilder: (_, index, __) {
                if (index == 0) {
                  return SolidLineConnector(
                    color: Color(0xFF364670),
                  );
                } else {
                  return SolidLineConnector(
                    color: Color(0xFF364670),
                  );
                }
              },
              indicatorBuilder: (_, index) {
                return Container(
                  height: 15.0.h,
                  width: 15.0.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceBackground,
                    border: Border.all(
                      color: Color(0xFF364670),
                      width: 3.0,
                    ),
                  ),
                );
              },
              itemExtentBuilder: (_, __) => 50.0,
              itemCount: activityData.length,
            ),
          ),
        ],
      ),
    );
  }
}

List<Map> activityData = [
  {
    'title': 'You sent Jason an invite to Mozaic',
    'subTitle': 'Today 5:24 pm',
  },
  {
    'title': 'You paid Jason \$39,819.41',
    'subTitle': 'Today 3:05 pm',
  },
  {
    'title': 'Jason Accepted your network invite',
    'subTitle': 'Today 2:55 pm',
  },
  {
    'title': 'Jason Accepted your payment',
    'subTitle': 'Today 2:30 pm',
  },
];
