import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/widgets/house_activity_panel.dart';

void main() {
  testWidgets('See shows two block groups and the completed house',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SizedBox(
      width: 400,
      height: 650,
      child: HouseActivityPanel(
          view: 'see',
          first: 3,
          added: 4,
          built: 4,
          onAdd: () {},
          onBuild: () {},
          onSolve: () {}),
    ))));
    await tester.pumpAndSettle();
    final blocks =
        find.image(const AssetImage('assets/image/build_image/block.png'));
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('see_first_blocks')),
            matching: blocks),
        findsNWidgets(3));
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('see_added_blocks')),
            matching: blocks),
        findsNWidgets(4));
    expect(find.text('+'), findsOneWidget);
    expect(find.text('How many blocks did you use to\nbuild this house'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('finished_house')), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging and tapping consume blocks and reveal the house',
      (tester) async {
    int built = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
      child: SizedBox(
          width: 400,
          height: 650,
          child: StatefulBuilder(
            builder: (context, update) => HouseActivityPanel(
                view: 'build',
                first: 3,
                added: 4,
                built: built,
                onAdd: () => update(() => built++),
                onBuild: () {},
                onSolve: () {}),
          )),
    ))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('house_mascot')), findsOneWidget);
    expect(find.byKey(const ValueKey('house_stage_1')), findsOneWidget);
    expect(find.image(const AssetImage('assets/image/math_hero_guide.png')),
        findsNothing);
    final drag = await tester
        .startGesture(tester.getCenter(find.byType(Draggable<int>)));
    await drag.moveBy(const Offset(0, -40));
    await tester.pump();
    final draggable =
        tester.widget<Draggable<int>>(find.byType(Draggable<int>));
    expect(draggable.childWhenDragging, isA<SizedBox>());
    await drag.up();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Draggable<int>), const Offset(0, -210));
    await tester.pumpAndSettle();
    expect(built, 1);
    expect(find.byKey(const ValueKey('used_house_block_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('house_stage_3')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(Draggable<int>));
      if (i == 2) {
        await tester.pump();
        expect(
            find.image(const AssetImage('assets/image/build_image/block.png')),
            findsNWidgets(4));
      }
      await tester.pumpAndSettle();
    }
    expect(built, 4);
    expect(find.byKey(const ValueKey('used_house_block_3')), findsOneWidget);
    expect(find.byKey(const ValueKey('finished_house')), findsOneWidget);
    expect(find.byType(Draggable<int>), findsNothing);
    expect(find.text('See My House'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
