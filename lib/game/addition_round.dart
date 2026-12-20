import 'dart:math';

import 'counting_problem.dart';
import 'session_difficulty.dart';

typedef AdditionEquation = ({int left, int right, int total});

class AdditionRound {
  const AdditionRound({
    required this.equation,
    required this.object,
    required this.story,
    required this.choices,
  });

  final AdditionEquation equation;
  final CountingObject object;
  final String story;
  final List<AdditionEquation> choices;

  static List<AdditionRound> generateSet(
    CountingTheme theme,
    Random random, {
    SessionDifficulty difficulty = SessionDifficulty.medium,
  }) {
    final objects = [...theme.objects]..shuffle(random);
    final totals = <int>{};
    final ranges = switch (difficulty) {
      SessionDifficulty.easy => const [(4, 6), (5, 7), (6, 9), (7, 10)],
      SessionDifficulty.medium => const [(4, 8), (7, 13), (11, 16), (15, 20)],
      SessionDifficulty.hard => const [(9, 12), (11, 14), (13, 16), (15, 18)],
      SessionDifficulty.extreme => const [
          (14, 16),
          (15, 17),
          (16, 19),
          (18, 20)
        ],
    };
    return [
      for (final (index, (low, high)) in ranges.indexed)
        _makeRound(theme, objects[index], low, high, totals, random),
    ];
  }

  static AdditionRound _makeRound(
    CountingTheme theme,
    CountingObject object,
    int low,
    int high,
    Set<int> totals,
    Random random,
  ) {
    final available = [
      for (var sum = low; sum <= high; sum++)
        if (!totals.contains(sum)) sum,
    ];
    final total = available[random.nextInt(available.length)];
    totals.add(total);
    final minimum = max(2, total - 10);
    final maximum = min(10, total - 2);
    final left = minimum + random.nextInt(maximum - minimum + 1);
    final right = total - left;
    final equation = (left: left, right: right, total: total);
    final choices = [
      equation,
      (left: left, right: right, total: total == 20 ? total - 1 : total + 1),
      (left: left - 1, right: right, total: total - 1),
    ]..shuffle(random);
    return AdditionRound(
      equation: equation,
      object: object,
      story: 'You see $left ${object.plural} ${theme.places[0]}. '
          'There are $right more ${theme.places[1]}. '
          'How many ${object.plural} are there altogether?',
      choices: List.unmodifiable(choices),
    );
  }
}
