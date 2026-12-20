import 'dart:math';
import 'package:flutter/material.dart';
import 'mission_scenario.dart';

class AnimatedObjectScene extends StatefulWidget {
  final int first, added, replay;
  final String asset;
  final ObjectMotion motion;
  final bool paused;
  final VoidCallback onReady;
  const AnimatedObjectScene(
      {super.key,
      required this.first,
      required this.added,
      required this.replay,
      required this.asset,
      required this.motion,
      required this.paused,
      required this.onReady});
  @override
  State<AnimatedObjectScene> createState() => _AnimatedObjectSceneState();
}

class _AnimatedObjectSceneState extends State<AnimatedObjectScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onReady();
        });
  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedObjectScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.replay != widget.replay) _controller.reset();
    if (widget.paused) {
      _controller.stop();
    } else if (!_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final count = widget.first + widget.added;
        final columns = min(count, 5);
        final size =
            min(bounds.maxWidth / (columns + 0.5), bounds.maxHeight * 0.40);
        return ClipRect(
            child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Stack(children: [
                      for (var i = 0; i < count; i++)
                        _object(i, columns, size, bounds),
                    ])));
      });
  Widget _object(int i, int columns, double size, BoxConstraints bounds) {
    final added = i >= widget.first;
    final start =
        (added ? 0.48 : 0.02) + (added ? i - widget.first : i) * 0.035;
    final t = ((_controller.value - start) / 0.25).clamp(0.0, 1.0);
    final p = Curves.easeOutCubic.transform(t);
    final x = (i % columns + 0.5) * bounds.maxWidth / columns - size / 2;
    final y = bounds.maxHeight * (i < columns ? 0.40 : 0.78) - size / 2;
    final offset = switch (widget.motion) {
      ObjectMotion.drop => Offset(0, -(bounds.maxHeight + size) * (1 - p)),
      ObjectMotion.bounce => Offset(
          bounds.maxWidth * (1 - p), -sin(t * pi * 3).abs() * size * (1 - t)),
      ObjectMotion.fly =>
        Offset(-bounds.maxWidth * (1 - p), bounds.maxHeight * (1 - p)),
      ObjectMotion.slide => Offset(bounds.maxWidth * (1 - p), 0),
    };
    return Positioned(
        key: ValueKey('story-object-$i'),
        left: x + offset.dx,
        top: y + offset.dy,
        width: size,
        height: size,
        child: Opacity(
            opacity: t == 0 ? 0 : 1,
            child: Image.asset(widget.asset, fit: BoxFit.contain)));
  }
}
