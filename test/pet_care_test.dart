import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/widgets/house_activity_panel.dart';
import 'package:isla_kwento/widgets/house_solve_panel.dart';

void main() {
  testWidgets('Pet Care shows the main dog and reacts to each chosen toy',
      (tester) async {
    final used = <int>[];
    var view = 'listen';
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: StatefulBuilder(
          builder: (context, update) => HouseActivityPanel(
              petCare: true,
              view: view,
              first: 4,
              added: 4,
              built: used.length,
              petUsed: used,
              onAdd: () {},
              onPetAdd: (type) => update(() => used.add(type)),
              onBuild: () =>
                  update(() => view = view == 'build' ? 'see' : 'build'),
              onSolve: () {})),
    )))));
    await tester.pumpAndSettle();
    expect(
        find.image(
            const AssetImage('assets/image/build_image/pet care/dog.png')),
        findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Build It'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      final type = HouseActivityPanel.petTypes[i];
      await tester.drag(
          find.byKey(ValueKey('pet_toy_$type')), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(used, List.generate(i + 1, (index) => index));
      expect(
          find.image(
              AssetImage('assets/image/build_image/pet care/dog_$type.png')),
          findsOneWidget);
    }
    expect(find.byType(Draggable<int>), findsNothing);
    await tester.tap(find.text('See My Toys'));
    await tester.pumpAndSettle();
    expect(
        find.text('How many toys does\nthe puppy have now?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Solve counts the actual pet toys selected', (tester) async {
    final assets = ['bone', 'ball', 'rope', 'plate', 'rope', 'bone', 'ball']
        .map((name) => 'assets/image/build_image/pet care/$name.png')
        .toList();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: HouseSolvePanel(
          first: 4, added: 3, itemAssets: assets, onAnswer: (_) {}),
    )))));
    await tester.pumpAndSettle();
    expect(find.image(AssetImage(assets[2])), findsNWidgets(2));
    expect(find.text('Tap each toy'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('count_block_4')));
    await tester.pumpAndSettle();
    expect(find.text('1 toys counted'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
