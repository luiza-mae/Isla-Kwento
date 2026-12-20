import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/data/game_data.dart';
import 'package:isla_kwento/models/learner_progress.dart';
import 'package:isla_kwento/screens/mission_screen.dart';
import 'package:isla_kwento/services/storage_service.dart';
import 'package:isla_kwento/widgets/addition_explanation_panel.dart';

void main() {
  for (final id in ['l1_build', 'l1_toy', 'l1_pet', 'l1_cooking']) {
    testWidgets('$id See button opens Solve and counts automatically',
        (tester) async {
      final mission =
          buildLevels().first.missions.firstWhere((m) => m.id == id);
      await tester.pumpWidget(MaterialApp(
          home: MissionScreen(
              mission: mission,
              progress: LearnerProgress(),
              storage: StorageService())));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('see'));
      await tester.pumpAndSettle();
      expect(
          find.image(
              const AssetImage('assets/image/build_image/lets count.png')),
          findsOneWidget);
      await tester.tap(find.bySemanticsLabel("Let's Count"));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('count_block_0')), findsOneWidget);
      final active = tester.widget<AnimatedContainer>(
          find.byKey(const ValueKey('count_block_0')));
      expect(
          (active.decoration as BoxDecoration).color, const Color(0xFFFFE083));
      for (var i = 0; i < mission.problem.answer; i++) {
        await tester.pump(const Duration(milliseconds: 650));
      }
      await tester.pumpAndSettle();
      final noun = id == 'l1_build'
          ? 'blocks'
          : id == 'l1_cooking'
              ? 'vegetables'
              : 'toys';
      expect(
          find.text('${mission.problem.answer} $noun counted'), findsOneWidget);
      await tester
          .tap(find.byKey(ValueKey('house_answer_${mission.problem.answer}')));
      await tester.pumpAndSettle();
      final panel = tester.widget<AdditionExplanationPanel>(
          find.byType(AdditionExplanationPanel));
      expect(panel.noun, noun);
      expect(panel.first, mission.problem.firstNumber);
      expect(panel.added, mission.problem.secondNumber);
      expect(
          panel.ready, isFalse); // Skipping Build must not unlock completion.
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Explanation requires combining the groups before finishing',
      (tester) async {
    var finished = false;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
      width: 400,
      height: 650,
      child: AdditionExplanationPanel(
          first: 3,
          added: 4,
          noun: 'blocks',
          contextPhrase: 'in the house',
          resultAsset: 'assets/image/build_image/build a house/8.png',
          itemAssets: List.filled(7, 'assets/image/build_image/block.png'),
          ready: true,
          onBuild: () {},
          onSolve: () {},
          onFinish: () => finished = true),
    )))));
    await tester.pumpAndSettle();
    final finish = find.byKey(const ValueKey('finish_explanation'));
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('explain_take_away')));
    await tester.tap(find.byKey(const ValueKey('explain_take_away')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('explain_combine')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(finish);
    await tester.tap(finish);
    expect(finished, isTrue);
    expect(tester.takeException(), isNull);
  });
}
