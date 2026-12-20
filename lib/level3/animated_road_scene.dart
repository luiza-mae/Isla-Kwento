import 'dart:math';

import 'package:flutter/material.dart';

/// Two groups arrive in story order, then remain visible for counting.
class AnimatedRoadScene extends StatefulWidget {
  final int first;
  final int added;
  final String vehicleAsset;
  final int replay;
  final bool celebrating;
  final bool paused;
  final VoidCallback onReady;

  const AnimatedRoadScene({
    super.key,
    required this.first,
    required this.added,
    required this.vehicleAsset,
    required this.replay,
    required this.celebrating,
    this.paused = false,
    required this.onReady,
  });

  @override
  State<AnimatedRoadScene> createState() => _AnimatedRoadSceneState();
}

class _AnimatedRoadSceneState extends State<AnimatedRoadScene>
    with TickerProviderStateMixin {
  late final AnimationController _road = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();
  late final AnimationController _arrival = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onReady();
    });

  @override
  void initState() {
    super.initState();
    _arrival.forward();
  }

  @override
  void didUpdateWidget(AnimatedRoadScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.replay != widget.replay) _arrival.forward(from: 0);
    if (widget.paused) {
      _arrival.stop();
      _road.stop();
    } else if (oldWidget.paused) {
      if (!_arrival.isCompleted) _arrival.forward();
      _road.repeat();
    }
  }

  @override
  void dispose() {
    _road.dispose();
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final count = widget.first + widget.added;
      final columns = (count / 2).ceil();
      final vehicleWidth = min(88.0, width / (columns + 0.7));
      final vehicleHeight = min(vehicleWidth * 0.72, height * 0.27);
      return Semantics(
        label: '${widget.first} vehicles, then ${widget.added} more arrive.',
        child: ClipRect(
          child: AnimatedBuilder(
            animation: Listenable.merge([_road, _arrival]),
            builder: (context, _) => Stack(
              children: [
                for (var lane = 0; lane < 2; lane++)
                  for (var tile = -1; tile <= 1; tile++)
                    Positioned(
                      left: (tile + _road.value) * width,
                      top: height * (lane == 0 ? 0.14 : 0.57),
                      width: width + 1,
                      height: height * 0.43,
                      child: Image.asset(
                        'assets/image/level_3/car_mission/road.png',
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                for (var i = 0; i < count; i++)
                  _vehicle(
                      i, columns, width, height, vehicleWidth, vehicleHeight),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _vehicle(int index, int columns, double width, double height,
      double vehicleWidth, double vehicleHeight) {
    final added = index >= widget.first;
    final groupIndex = added ? index - widget.first : index;
    final start = (added ? 0.48 : 0.02) + groupIndex * 0.035;
    final arrival = Curves.easeOutCubic.transform(
      ((_arrival.value - start) / 0.25).clamp(0.0, 1.0),
    );
    final target = (index % columns + 0.5) * width / columns - vehicleWidth / 2;
    final bob = sin(_road.value * pi * 4 + index) * 1.5;
    return Positioned(
      key: ValueKey('vehicle-$index'),
      left: target + (width + vehicleWidth - target) * (1 - arrival),
      top: height * (index < columns ? 0.22 : 0.65) - vehicleHeight / 2 + bob,
      width: vehicleWidth,
      height: vehicleHeight,
      child: AnimatedScale(
        scale: widget.celebrating ? 1.1 : 1,
        duration: const Duration(milliseconds: 250),
        child: Image.asset(widget.vehicleAsset,
            fit: BoxFit.contain, excludeFromSemantics: true),
      ),
    );
  }
}
