import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/level3/animated_road_scene.dart';

void main() {
  testWidgets(
      'both story groups arrive before answering and replay resets them',
      (tester) async {
    var ready = 0;
    Widget scene(int replay) => MaterialApp(
          home: Center(
            child: SizedBox(
              width: 400,
              height: 240,
              child: AnimatedRoadScene(
                first: 3,
                added: 2,
                vehicleAsset: 'assets/image/level_3/car_mission/car_blue.png',
                replay: replay,
                celebrating: false,
                onReady: () => ready++,
              ),
            ),
          ),
        );

    await tester.pumpWidget(scene(0));
    await tester.pump();
    expect(
        find.image(
            const AssetImage('assets/image/level_3/car_mission/car_blue.png')),
        findsNWidgets(5));
    final startingX =
        tester.getTopLeft(find.byKey(const ValueKey('vehicle-0'))).dx;
    final arrivingX =
        tester.getTopLeft(find.byKey(const ValueKey('vehicle-3'))).dx;
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getTopLeft(find.byKey(const ValueKey('vehicle-0'))).dx,
        lessThan(startingX));
    expect(tester.getTopLeft(find.byKey(const ValueKey('vehicle-3'))).dx,
        arrivingX);
    expect(ready, 0);
    await tester.pump(const Duration(milliseconds: 4100));
    expect(ready, 1);
    expect(tester.getTopLeft(find.byKey(const ValueKey('vehicle-3'))).dx,
        lessThan(arrivingX));
    await tester.pumpWidget(scene(1));
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(const ValueKey('vehicle-3'))).dx,
        arrivingX);
    await tester.pump(const Duration(milliseconds: 6100));
    expect(ready, 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
