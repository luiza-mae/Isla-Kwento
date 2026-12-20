import 'dart:math';

import 'counting_problem.dart';
import 'session_difficulty.dart';

enum ComparisonRelation {
  greater('>', 1, 'Greater than'),
  less('<', -1, 'Less than'),
  equal('=', 0, 'Equal to');

  const ComparisonRelation(this.symbol, this.value, this.label);

  final String symbol;
  final int value;
  final String label;
}

class GroupComparison {
  const GroupComparison(this.left, this.right);

  final CountingGroup left;
  final CountingGroup right;

  ComparisonRelation get answer => ComparisonRelation.values.singleWhere(
        (relation) => relation.value == (left.count - right.count).sign,
      );

  static List<GroupComparison> generateSet(
    CountingTheme theme,
    Random random, {
    SessionDifficulty difficulty = SessionDifficulty.medium,
  }) {
    const sprites = {
      'building_block',
      'bamboo_post',
      'toy_car',
      'beach_ball',
      'paw_bowl',
      'bone',
      'mango',
      'egg',
    };
    final objects = theme.objects
        .where((object) => sprites.contains(object.asset))
        .toList()
      ..shuffle(random);
    final relations = [
      ...ComparisonRelation.values,
      ComparisonRelation
          .values[random.nextInt(ComparisonRelation.values.length)],
    ]..shuffle(random);
    final usedCounts = <(int, int)>{};
    final (minimum, maximum, minimumGap, maximumGap) = switch (difficulty) {
      SessionDifficulty.easy => (1, 5, 2, 4),
      SessionDifficulty.medium => (2, 9, 1, 7),
      SessionDifficulty.hard => (6, 14, 1, 3),
      SessionDifficulty.extreme => (11, 20, 1, 1),
    };
    return [
      for (final (round, relation) in relations.indexed)
        _makeRound(objects, round, relation, usedCounts, random,
            (minimum, maximum, minimumGap, maximumGap)),
    ];
  }

  static GroupComparison _makeRound(
    List<CountingObject> objects,
    int round,
    ComparisonRelation relation,
    Set<(int, int)> usedCounts,
    Random random,
    (int, int, int, int) bounds,
  ) {
    final (minimum, maximum, minimumGap, maximumGap) = bounds;
    final pairs = [
      for (var left = minimum; left <= maximum; left++)
        for (var right = minimum; right <= maximum; right++)
          if ((left - right).sign == relation.value &&
              (left == right ||
                  ((left - right).abs() >= minimumGap &&
                      (left - right).abs() <= maximumGap)) &&
              !usedCounts.contains((left, right)))
            (left, right),
    ];
    final pair = pairs[random.nextInt(pairs.length)];
    usedCounts.add(pair);
    return GroupComparison(
      CountingGroup(objects[round % objects.length], pair.$1),
      CountingGroup(objects[(round + 1) % objects.length], pair.$2),
    );
  }
}
