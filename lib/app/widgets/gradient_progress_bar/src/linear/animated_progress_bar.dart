import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mozaic/app/widgets/gradient_progress_bar/src/linear/progress_bar.dart';

class AnimatedProgressBar extends ImplicitlyAnimatedWidget {
  const AnimatedProgressBar({
    key,
    required duration,
    required this.value,
    this.width = 200.0,
    this.height = 10.0,
    this.color,
    this.gradient,
    this.backgroundColor = Colors.transparent,
    curve = Curves.linear,
    onEnd,
    this.radius = 0.0,
  }) : super(
          key: key,
          duration: duration,
          curve: curve,
          onEnd: onEnd,
        );
  final double width;
  final double height;
  final double? value;
  final Gradient? gradient;
  final Color? color;
  final Color backgroundColor;
  final double? radius;

  @override
  AnimatedWidgetBaseState<AnimatedProgressBar> createState() =>
      _AnimatedBarState();
}

class _AnimatedBarState extends AnimatedWidgetBaseState<AnimatedProgressBar> {
  Tween<double>? _progressValue;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _progressValue = visitor(_progressValue, widget.value,
        (dynamic value) => Tween<double>(begin: value)) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    return ProgressBar(
        value: _progressValue?.evaluate(animation),
        width: widget.width,
        height: widget.height,
        gradient: widget.gradient,
        color: widget.color,
        backgroundColor: widget.backgroundColor,
        radius: widget.radius);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder description) {
    super.debugFillProperties(description);
    description.add(DiagnosticsProperty<Tween>('progressValue', _progressValue,
        showName: false, defaultValue: null));
  }
}
