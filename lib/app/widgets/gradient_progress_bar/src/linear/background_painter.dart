import 'package:flutter/material.dart';

class BackgroundPainter extends CustomPainter {
  const BackgroundPainter({required this.backgroundColor, this.radius = 0.0});

  final Color backgroundColor;

  final double? radius;

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = backgroundColor;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Offset.zero & size, Radius.circular(radius ?? 0.0)),
        paint);
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) => false;
}
