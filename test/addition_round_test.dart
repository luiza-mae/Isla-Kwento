import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/game/addition_round.dart';
import 'package:isla_kwento/game/counting_problem.dart';

void main() {
  test('Each theme has balanced addition rounds and unique equation choices',
      () {
    for (final theme in CountingTheme.values) {
      for (var seed = 0; seed < 25; seed++) {
        final rounds = AdditionRound.generateSet(theme, Random(seed));
        expect(rounds, hasLength(4));
        expect(
            rounds.map((round) => round.equation.total).toSet(), hasLength(4));
        for (final round in rounds) {
          final equation = round.equation;
          expect(equation.left, inInclusiveRange(2, 10));
          expect(equation.right, inInclusiveRange(2, 10));
          expect(equation.total, equation.left + equation.right);
          expect(equation.total, lessThanOrEqualTo(20));
          expect(round.choices.toSet(), hasLength(3));
          expect(round.choices.where((choice) => choice == equation),
              hasLength(1));
          expect(round.story, contains(round.object.plural));
        }
      }
    }
  });
}
