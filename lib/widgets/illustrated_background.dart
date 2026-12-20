import 'package:flutter/material.dart';

class IllustratedBackground extends StatelessWidget {
  final String asset;
  final Widget child;
  final double veilOpacity;

  const IllustratedBackground({
    super.key,
    required this.asset,
    required this.child,
    this.veilOpacity = 0.24,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(asset,
            fit: BoxFit.cover, filterQuality: FilterQuality.high),
        ColoredBox(color: Colors.white.withValues(alpha: veilOpacity)),
        child,
      ],
    );
  }
}
