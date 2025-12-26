import 'package:cr_calendar/cr_calendar.dart';
import 'package:flutter/material.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';

class DayItemWidget extends StatelessWidget {
  const DayItemWidget({
    required this.properties,
    Key? key,
  }) : super(key: key);

  final DayItemProperties properties;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (properties.isInRange)
          Center(
            child: Container(
              height: 45.0,
              decoration: BoxDecoration(
                color: AppColors.buttonColor.withOpacity(0.2),
                borderRadius: BorderRadius.only(
                  topLeft: properties.isFirstInRange
                      ? const Radius.circular(50.0)
                      : Radius.zero,
                  bottomLeft: properties.isFirstInRange
                      ? const Radius.circular(50.0)
                      : Radius.zero,
                  topRight: properties.isLastInRange
                      ? const Radius.circular(50.0)
                      : Radius.zero,
                  bottomRight: properties.isLastInRange
                      ? const Radius.circular(50.0)
                      : Radius.zero,
                ),
              ),
            ),
          ),
        if (properties.isFirstInRange || properties.isSelected)
          Center(
            child: Container(
              height: 45.0,
              width: 45.0,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.buttonColor,
              ),
            ),
          ),
        if (properties.isLastInRange)
          Center(
            child: Container(
              height: 45.0,
              width: 45.0,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.buttonColor,
              ),
            ),
          ),
        Container(
          alignment: Alignment.center,
          child: Container(
            height: 45.0,
            width: 45.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: properties.isCurrentDay
                  ? Border.all(color: Colors.white)
                  : null,
            ),
            child: Center(
              child: Text(
                '${properties.dayNumber}',
                style: interTextStyle.copyWith(
                  color: properties.isInMonth
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
