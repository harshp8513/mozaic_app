import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/utils.dart';

class CustomSlider extends StatefulWidget {
  final double min;
  final double max;
  final double value;
  final ValueChanged<double>? onChanged;
  final bool isActive;
  final double trackHeight;

  const CustomSlider({
    Key? key,
    required this.min,
    required this.max,
    required this.value,
    this.onChanged,
    this.isActive = false,
    this.trackHeight = 4,
  }) : super(key: key);

  @override
  _CustomSliderState createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(duration: const Duration(seconds: 3), vsync: this);
    _animation = Tween<double>(begin: widget.min, end: widget.value)
        .animate(_controller);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CustomSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _controller.reset();
      _animation = Tween<double>(begin: oldWidget.value, end: widget.value)
          .animate(_controller);
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: _CustomSliderThumbShape(),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            trackHeight: widget.trackHeight,
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            trackShape: _CustomSliderTrackShape(),
          ),
          child: Slider(
            min: widget.min,
            max: widget.max,
            value: _animation.value,
            onChanged: widget.isActive ? null : widget.onChanged,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _CustomSliderThumbShape extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(4, 2);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final Paint paint = Paint()
      ..color =
          value <= 0 ? AppColors.successGreenColor : AppColors.successGreenColor
      // ..color = value <= 0 ? const Color(0xFF343949) : const Color(0xFF755CF3)
      ..style = PaintingStyle.fill;

    final double radiusX8 = sizeWithOverflow.width / 8;
    final double radiusX10 = sizeWithOverflow.width / 10;
    final double radiusX20 = sizeWithOverflow.width / 20;
    final double radiusY = sizeWithOverflow.height / 36;
    final double radiusYIpad = sizeWithOverflow.height / 40;

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromCenter(
            center: center,
            width: (value * 100) <= 99
                ? kIsIPad
                    ? radiusX20
                    : radiusX10
                : radiusX8,
            height: kIsIPad ? radiusYIpad : radiusY),
        topLeft: Radius.circular(radiusY),
        topRight: Radius.circular(radiusY),
        bottomLeft: Radius.circular(radiusY),
        bottomRight: Radius.circular(radiusY),
      ),
      paint,
    );

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: '${(value * 100).toStringAsFixed(0)}%',
        style: TextStyle(
            color: Colors.black,
            fontSize: 14.0.sp,
            fontWeight: FontWeight.w600,
            height: 1.4),
      ),
      textAlign: TextAlign.center,
      textDirection: textDirection,
    );

    textPainter.layout(minWidth: 0, maxWidth: sizeWithOverflow.width);

    textPainter.paint(
      canvas,
      Offset(
        center.dx - (textPainter.width / 2),
        center.dy - (textPainter.height / 2),
      ),
    );
  }
}

class _CustomSliderTrackShape extends RoundedRectSliderTrackShape {
  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    double additionalActiveTrackHeight = 0.0,
    Offset? secondaryOffset,
  }) {
    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }

    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    const double trackWidthIncrease = 30.0;

    final Rect adjustedTrackRect = Rect.fromLTRB(
      trackRect.left - trackWidthIncrease / 2,
      trackRect.top,
      trackRect.right + trackWidthIncrease / 2,
      trackRect.bottom,
    );

    Gradient activeGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        AppColors.successGreenColor,
        AppColors.successGreenColor,
        AppColors.successGreenColor
      ],
    );
    final Paint activePaint = Paint()
      ..shader = activeGradient.createShader(adjustedTrackRect)
      ..style = PaintingStyle.fill;

    context.canvas.drawRRect(
      RRect.fromRectAndRadius(adjustedTrackRect, const Radius.circular(8.0)),
      activePaint,
    );

    final Paint inactivePaint = Paint()
      ..color = const Color(0xFF343949).withOpacity(1)
      ..style = PaintingStyle.fill;

    final Rect inactiveTrackRect = Rect.fromLTRB(
      adjustedTrackRect.left + thumbCenter.dx,
      adjustedTrackRect.top,
      adjustedTrackRect.right,
      adjustedTrackRect.bottom,
    );

    context.canvas.drawRRect(
      RRect.fromRectAndRadius(
          inactiveTrackRect, const Radius.circular(8.0)), //2
      inactivePaint,
    );
  }
}
