import 'dart:math';

import 'counting_problem.dart';
import 'session_difficulty.dart';

class NumberSequence {
  const NumberSequence._(this.values, this.cards, this.step, this.anchorIndex,
      this.neighborChoices);

  final List<int> values;
  final List<int> cards;
  final int step;
  final int anchorIndex;
  final List<int> neighborChoices;

  int get anchor => values[anchorIndex];
  int neighbor({required bool after}) => values[anchorIndex + (after ? 1 : -1)];

  String get instruction =>
      'Start at ${values.first} and count ${step > 0 ? 'up' : 'down'} '
      'by ${step.abs()} to ${values.last}.';

  static List<NumberSequence> generateSet(
    CountingTheme theme,
    SessionDifficulty difficulty,
    Random random,
  ) {
    final themeIndex = theme.index;
    // Offset the starting numbers for each theme so its paths are distinct.
    final paths = switch (difficulty) {
      SessionDifficulty.easy => [
          (1 + 3 * themeIndex, 6, 1),
          (2 + 3 * themeIndex, 7, 1),
        ],
      SessionDifficulty.medium => [
          (1 + themeIndex, 20 - 2 * themeIndex, 1),
          (5 - themeIndex, 10 + themeIndex, -1),
        ],
      SessionDifficulty.hard => [
          (1 + themeIndex, 7, 2),
          (4 + themeIndex, 6, -2),
          (2 + themeIndex, 5, themeIndex.isEven ? 3 : -3),
        ],
      SessionDifficulty.extreme => [
          (3 + themeIndex, 7, -2),
          (1 + themeIndex, 6, 3),
          (1 + themeIndex, 5, -4),
          (1 + themeIndex, 4, themeIndex.isEven ? 5 : -5),
        ],
    };
    final extraCards = switch (difficulty) {
      SessionDifficulty.hard => 2,
      SessionDifficulty.extreme => 3,
      _ => 0,
    };
    return [
      for (final (lowest, count, step) in paths)
        _create(lowest, count, step, extraCards, random),
    ];
  }

  static NumberSequence _create(
      int lowest, int count, int step, int extraCards, Random random) {
    final values = List.generate(count, (index) => lowest + index * step.abs());
    final path = step < 0 ? values.reversed.toList() : values;
    final extras = [
      for (var number = values.first; number <= values.last; number++)
        if (!values.contains(number)) number,
    ]..shuffle(random);
    final cards = [...path, ...extras.take(extraCards)]..shuffle(random);
    final anchor = 1 + random.nextInt(path.length - 2);
    final options = {
      path[anchor - 1],
      path[anchor + 1],
      path[anchor],
      extras.isEmpty
          ? path.firstWhere(
              (value) => !path.getRange(anchor - 1, anchor + 2).contains(value))
          : extras.first,
    }.toList()
      ..shuffle(random);
    return NumberSequence._(List.unmodifiable(path), List.unmodifiable(cards),
        step, anchor, List.unmodifiable(options));
  }
}
