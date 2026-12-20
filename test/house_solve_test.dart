import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/widgets/house_solve_panel.dart';

void main() {
  testWidgets('count blocks once, replay highlights, and choose an answer',
      (tester) async {
    int? answer;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SizedBox(
      width: 400,
      height: 650,
      child: HouseSolvePanel(
          first: 3, added: 4, onAnswer: (value) => answer = value),
    ))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('count_block_0')));
    await tester.pumpAndSettle();
    expect(find.text('1 blocks counted'), findsOneWidget);
    final counted = tester
        .widget<AnimatedContainer>(find.byKey(const ValueKey('count_block_0')));
    expect(
        (counted.decoration as BoxDecoration).color, const Color(0xFFFFE083));
    await tester.tap(find.byKey(const ValueKey('count_block_0')));
    await tester.pumpAndSettle();
    expect(find.text('1 blocks counted'), findsOneWidget);
    await tester.tap(find.text('Count again'));
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 650));
    }
    await tester.pumpAndSettle();
    expect(find.text('7 blocks counted'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('house_answer_8')));
    await tester.pumpAndSettle();
    expect(answer, 8);
    expect(find.text('Try again. Tap the blocks to count.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('house_answer_7')));
    await tester.pumpAndSettle();
    expect(answer, 7);
    expect(find.text('Try again. Tap the blocks to count.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
