import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ImageGradient extends StatelessWidget {
  final Image? image;
  final SvgPicture? svgPicture;
  final Gradient gradient;

  const ImageGradient({
    super.key,
    this.image,
    required this.gradient,
    this.svgPicture,
  });

  ImageGradient.linear({
    super.key,
    this.image,
    this.svgPicture,
    required List<Color> colors,
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) : gradient = LinearGradient(colors: colors, begin: begin, end: end);

  ImageGradient.radial(
      {super.key,
      this.image,
      this.svgPicture,
      required List<Color> colors,
      Alignment center = Alignment.center,
      double radius = 0.5})
      : gradient =
            RadialGradient(colors: colors, center: center, radius: radius);

  ImageGradient.sweep({
    super.key,
    this.image,
    this.svgPicture,
    required List<Color> colors,
    Alignment center = Alignment.center,
    double startAngle = 0.0,
    double endAngle = pi * 2,
  }) : gradient = SweepGradient(
            colors: colors,
            center: center,
            startAngle: startAngle,
            endAngle: endAngle);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.modulate,
      shaderCallback: (bounds) {
        return gradient.createShader(bounds);
      },
      child: image ?? svgPicture,
    );
  }
}
