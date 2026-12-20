import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/widgets/house_activity_panel.dart';
import 'package:isla_kwento/widgets/house_solve_panel.dart';

void main() {
  testWidgets(
      'Cooking starts empty and reacts to vegetables before making soup',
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
              cookingTime: true,
              view: view,
              first: 2,
              added: 3,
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
        find.image(const AssetImage(
            'assets/image/build_image/cooking time/empty.png')),
        findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Build It'));
    await tester.pumpAndSettle();
    expect(
        find.image(const AssetImage(
            'assets/image/build_image/cooking time/empty.png')),
        findsOneWidget);
    await tester.drag(
        find.byKey(const ValueKey('cooking_carrot')), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(used, [0]);
    expect(
        find.image(
            const AssetImage('assets/image/build_image/cooking time/5.png')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cooking_tomato')));
    await tester.pumpAndSettle();
    expect(
        find.image(
            const AssetImage('assets/image/build_image/cooking time/4.png')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cooking_union')));
    await tester.pumpAndSettle();
    expect(used, [0, 3, 4]);
    expect(find.byType(Draggable<int>), findsNothing);
    expect(
        find.image(
            const AssetImage('assets/image/build_image/cooking time/6.png')),
        findsOneWidget);
    await tester.tap(find.text('See My Soup'));
    await tester.pumpAndSettle();
    expect(find.text('How many vegetables did you\nuse to make this soup?'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Solve highlights and counts actual vegetables', (tester) async {
    final assets = ['carrot', 'cabbage', 'tomato', 'potato', 'union']
        .map((name) => 'assets/image/build_image/cooking time/$name.png')
        .toList();
    int? answer;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: HouseSolvePanel(
          first: 2,
          added: 3,
          itemAssets: assets,
          itemNoun: 'vegetables',
          onAnswer: (value) => answer = value),
    )))));
    await tester.pumpAndSettle();
    expect(find.text('Tap each vegetable'), findsOneWidget);
    await tester.tap(find.text('Count again'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 650));
    }
    await tester.pumpAndSettle();
    expect(find.text('5 vegetables counted'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('house_answer_5')));
    expect(answer, 5);
    expect(tester.takeException(), isNull);
  });
}
