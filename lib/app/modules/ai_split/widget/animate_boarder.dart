import 'package:flutter/material.dart';

class SmoothGlowPainter extends CustomPainter {
  final List<Color> colors;
  final double rotation;
  final double value; // Now animated

  SmoothGlowPainter({
    required this.colors,
    required this.rotation,
    required this.value,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double borderWidth = 6.0;
    const double shadowBlur = 8.0;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final sweepGradient = SweepGradient(
      colors: colors,
      transform: GradientRotation(rotation),
    );

    final shadowPaint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth + value
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, shadowBlur)
      ..blendMode = BlendMode.srcOver;

    final borderPaint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final borderRect = Rect.fromLTWH(
      borderWidth / 2,
      borderWidth / 2,
      size.width - borderWidth,
      size.height - borderWidth,
    );

    final rRect = RRect.fromRectAndRadius(borderRect, const Radius.circular(50));

    canvas.drawRRect(rRect, shadowPaint);
    canvas.drawRRect(rRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant SmoothGlowPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.colors != colors ||
        oldDelegate.value != value;
  }
}