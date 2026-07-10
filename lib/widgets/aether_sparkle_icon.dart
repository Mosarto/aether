import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AetherSparkleIcon extends StatelessWidget {
  final double? size;
  final Color? color;

  const AetherSparkleIcon({super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final finalColor = color ?? const Color(0xFF090608);
    return RepaintBoundary(
      child: SvgPicture.asset(
        'assets/icon.svg',
        width: size ?? 24,
        height: size ?? 24,
        colorFilter: ColorFilter.mode(finalColor, BlendMode.srcIn),
      ),
    );
  }
}
