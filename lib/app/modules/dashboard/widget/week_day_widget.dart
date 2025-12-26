import 'package:cr_calendar/cr_calendar.dart';
import 'package:flutter/material.dart';
import 'package:mozaic/app/data/text_styles.dart';

class WeekDaysWidget extends StatelessWidget {
  const WeekDaysWidget({
    required this.day,
    super.key,
  });
  final WeekDay day;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.0,
      width: 40.0,
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.05),
      ),
      child: Center(
        child: Text(
          // describeEnum(day).substring(0, 1).toUpperCase() + describeEnum(day).substring(1, 2).toLowerCase(),
          day.name.substring(0, 1).toUpperCase() +
              day.name.substring(1, 2).toLowerCase(),
          style: interTextStyle.copyWith(
            color: Colors.white.withOpacity(0.5),
            fontWeight: FontWeight.w500,
            fontSize: 16.0,
          ),
        ),
      ),
    );
  }
}
