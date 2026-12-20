import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/widgets/house_activity_panel.dart';
import 'package:isla_kwento/widgets/house_solve_panel.dart';

void main() {
  testWidgets('Toy Room uses its box and consumes four dragged or tapped toys',
      (tester) async {
    var built = 0;
    var view = 'listen';
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return HouseActivityPanel(
            toyRoom: true,
            view: view,
            first: 2,
            added: 4,
            built: built,
            onAdd: () => update(() => built++),
            onBuild: () =>
                update(() => view = view == 'build' ? 'see' : 'build'),
            onSolve: () {});
      }),
    )))));
    await tester.pumpAndSettle();
    expect(
        find.image(const AssetImage('assets/image/build_image/toy room/1.png')),
        findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Build It'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Draggable<int>), const Offset(0, -210));
    await tester.pumpAndSettle();
    expect(built, 1);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(Draggable<int>));
      await tester.pumpAndSettle();
    }
    expect(built, 4);
    expect(find.byType(Draggable<int>), findsNothing);
    expect(
        find.image(const AssetImage('assets/image/build_image/toy room/3.png')),
        findsOneWidget);
    await tester.tap(find.text('See My Toys'));
    await tester.pumpAndSettle();
    expect(find.text('How many toys did you put\nin the box?'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Toy Room counting highlights six distinct toys', (tester) async {
    int? answer;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: HouseSolvePanel(
          toyRoom: true,
          first: 2,
          added: 4,
          onAnswer: (value) => answer = value),
    )))));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      expect(
          find.image(
              AssetImage('assets/image/build_image/toy room/toy_${i + 1}.png')),
          findsOneWidget);
      await tester.tap(find.byKey(ValueKey('count_block_$i')));
      await tester.pumpAndSettle();
    }
    expect(find.text('6 toys counted'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('house_answer_6')));
    expect(answer, 6);
    expect(tester.takeException(), isNull);
  });
}
