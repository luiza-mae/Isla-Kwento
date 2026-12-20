import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/game/addition_round.dart';
import 'package:isla_kwento/game/counting_problem.dart';
import 'package:isla_kwento/game/group_comparison.dart';
import 'package:isla_kwento/game/number_sequence.dart';
import 'package:isla_kwento/game/session_difficulty.dart';

void main() {
  test(
      'Number paths differ by theme and practice different steps at each level',
      () {
    final seenPaths = <String>{};
    for (final theme in CountingTheme.values) {
      for (final difficulty in SessionDifficulty.values) {
        final paths = NumberSequence.generateSet(theme, difficulty, Random(0));
        expect(paths, hasLength([2, 2, 3, 4][difficulty.index]));
        for (final path in paths) {
          expect(seenPaths.add(path.values.join(',')), isTrue);
          expect(path.values, everyElement(inInclusiveRange(1, 20)));
          expect(path.cards, containsAll(path.values));
          expect(path.cards.toSet(), hasLength(path.cards.length));
          expect(path.cards.length - path.values.length,
              [0, 0, 2, 3][difficulty.index]);
          for (var i = 1; i < path.values.length; i++) {
            expect(path.values[i] - path.values[i - 1], path.step);
          }
          expect(path.neighborChoices.toSet(), hasLength(4));
          expect(path.neighborChoices, contains(path.neighbor(after: true)));
          expect(path.neighborChoices, contains(path.neighbor(after: false)));
        }
      }
    }
  });

  test('Every theme and difficulty generates solvable counting and addition',
      () {
    for (final theme in CountingTheme.values) {
      for (final difficulty in SessionDifficulty.values) {
        for (var seed = 0; seed < 25; seed++) {
          final random = Random(seed);
          final counting = CountingProblem.generateSet(theme, random,
              difficulty: difficulty);
          final comparison = GroupComparison.generateSet(theme, random,
              difficulty: difficulty);
          final addition =
              AdditionRound.generateSet(theme, random, difficulty: difficulty);
          expect(
              counting.map((problem) => problem.answer).toSet(), hasLength(4));
          expect(addition.map((problem) => problem.equation.total).toSet(),
              hasLength(4));
          expect(comparison.map((round) => round.answer).toSet(),
              unorderedEquals(ComparisonRelation.values));
          for (final round in counting) {
            expect(round.choices.toSet(), hasLength(4));
            expect(round.choices, contains(round.answer));
            final pictureCount =
                round.groups.fold(0, (total, group) => total + group.count);
            expect(pictureCount, inInclusiveRange(2, 20));
          }
          for (final round in comparison) {
            final gap = (round.left.count - round.right.count).abs();
            if (difficulty == SessionDifficulty.extreme) {
              expect(gap, lessThanOrEqualTo(1));
            }
          }
          for (final round in addition) {
            expect(round.choices.toSet(), hasLength(3));
            expect(round.choices, contains(round.equation));
            expect(round.equation.total,
                round.equation.left + round.equation.right);
            expect(round.equation.total, lessThanOrEqualTo(20));
          }
          if (difficulty == SessionDifficulty.easy) {
            expect(
                counting.map((round) => round.groups.length), everyElement(1));
            expect(addition.map((round) => round.equation.total),
                everyElement(lessThanOrEqualTo(10)));
          } else if (difficulty == SessionDifficulty.extreme) {
            expect(counting.map((round) => round.answer),
                everyElement(greaterThanOrEqualTo(13)));
            expect(addition.map((round) => round.equation.total),
                everyElement(greaterThanOrEqualTo(14)));
          }
        }
      }
    }
  });
}
