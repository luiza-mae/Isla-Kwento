import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/game/counting_problem.dart';
import 'package:isla_kwento/game/group_comparison.dart';

void main() {
  test('Each theme practices all three comparison signs', () {
    for (final theme in CountingTheme.values) {
      for (var seed = 0; seed < 30; seed++) {
        final rounds = GroupComparison.generateSet(theme, Random(seed));
        expect(rounds, hasLength(4));
        expect(rounds.map((round) => round.answer).toSet(),
            unorderedEquals(ComparisonRelation.values));
        expect(
            rounds
                .map((round) => (round.left.count, round.right.count))
                .toSet(),
            hasLength(4));
        for (final round in rounds) {
          expect(round.left.object, isNot(round.right.object));
          expect(round.left.count, inInclusiveRange(2, 9));
          expect(round.right.count, inInclusiveRange(2, 9));
        }
      }
    }
  });
  test('Each theme generates solvable counting stories with four choices', () {
    for (final theme in CountingTheme.values) {
      for (var seed = 0; seed < 50; seed++) {
        final problems = CountingProblem.generateSet(theme, Random(seed));
        expect(problems.map((problem) => problem.target).toSet(), hasLength(4));
        expect(problems.map((problem) => problem.answer).toSet(), hasLength(4));
        for (final (round, problem) in problems.indexed) {
          final targetGroups = problem.groups.where(
            (group) => group.object == problem.target,
          );
          expect(targetGroups, hasLength([1, 2, 2, 3][round]));
          expect(
            problem.groups.length - targetGroups.length,
            [1, 0, 1, 0][round],
          );
          expect(
            problem.groups.fold(0, (sum, group) => sum + group.count),
            inInclusiveRange(3, 20),
          );
          expect(problem.choices, hasLength(4));
          expect(problem.choices.toSet(), hasLength(4));
          expect(problem.choices, everyElement(inInclusiveRange(1, 20)));
          expect(problem.choices, contains(problem.answer));
          expect(problem.prompt, contains('How many ${problem.target.plural}'));
          for (final group in problem.groups) {
            expect(problem.prompt,
                contains('${group.count} ${group.object.plural}'));
          }
        }
      }
      final first = CountingProblem.generateSet(theme, Random(0));
      final replay = CountingProblem.generateSet(theme, Random(1));
      expect(
        first.map((problem) => problem.prompt),
        isNot(replay.map((problem) => problem.prompt)),
      );
    }
  });
}
