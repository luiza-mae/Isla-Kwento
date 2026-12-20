import 'dart:math';

import 'session_difficulty.dart';

typedef _CountingRound = ({
  int minimum,
  int maximum,
  int targetGroups,
  bool extraObject,
});

enum CountingTheme {
  house('House Building', 'house_building', [
    CountingObject('building_block', 'building blocks'),
    CountingObject('bamboo_post', 'bamboo posts'),
    CountingObject('wooden_plank', 'wooden planks'),
    CountingObject('stone', 'stones'),
  ], [
    'beside the house',
    'near the fence',
    'by the workbench'
  ]),
  toys('Toy Room', 'toy_room', [
    CountingObject('toy_car', 'toy cars'),
    CountingObject('teddy_bear', 'teddy bears'),
    CountingObject('toy_block', 'toy blocks'),
    CountingObject('beach_ball', 'beach balls'),
  ], [
    'on the play mat',
    'on the shelf',
    'near the toy chest'
  ]),
  pets('Pet Care', 'pet_care', [
    CountingObject('bone', 'bones'),
    CountingObject('tennis_ball', 'tennis balls'),
    CountingObject('paw_bowl', 'pet bowls'),
    CountingObject('doghouse', 'doghouses'),
  ], [
    'near the tree',
    'by the gate',
    'beside the bench'
  ]),
  cooking('Cooking', 'cooking', [
    CountingObject('mango', 'mangoes'),
    CountingObject('banana', 'bananas'),
    CountingObject('egg', 'eggs'),
    CountingObject('pineapple', 'pineapples'),
  ], [
    'on the kitchen table',
    'in a basket',
    'by the stove'
  ]);

  const CountingTheme(this.title, this.folder, this.objects, this.places);

  final String title;
  final String folder;
  final List<CountingObject> objects;
  final List<String> places;
}

class CountingObject {
  const CountingObject(this.asset, this.plural);

  final String asset;
  final String plural;
}

class CountingGroup {
  const CountingGroup(this.object, this.count);

  final CountingObject object;
  final int count;
}

class CountingProblem {
  const CountingProblem._({
    required this.target,
    required this.groups,
    required this.prompt,
    required this.question,
    required this.choices,
  });

  final CountingObject target;
  final List<CountingGroup> groups;
  final String prompt;
  final String question;
  final List<int> choices;

  int get answer => groups
      .where((group) => group.object == target)
      .fold(0, (sum, group) => sum + group.count);

  static List<CountingProblem> generateSet(
    CountingTheme theme,
    Random random, {
    SessionDifficulty difficulty = SessionDifficulty.medium,
  }) {
    final objects = [...theme.objects]..shuffle(random);
    final seenAnswers = <int>{};
    final rounds = switch (difficulty) {
      SessionDifficulty.easy => const [
          (minimum: 2, maximum: 5, targetGroups: 1, extraObject: false),
          (minimum: 3, maximum: 6, targetGroups: 1, extraObject: false),
          (minimum: 4, maximum: 8, targetGroups: 1, extraObject: false),
          (minimum: 5, maximum: 9, targetGroups: 1, extraObject: false),
        ],
      SessionDifficulty.medium => const [
          (minimum: 3, maximum: 8, targetGroups: 1, extraObject: true),
          (minimum: 7, maximum: 13, targetGroups: 2, extraObject: false),
          (minimum: 9, maximum: 16, targetGroups: 2, extraObject: true),
          (minimum: 13, maximum: 20, targetGroups: 3, extraObject: false),
        ],
      SessionDifficulty.hard => const [
          (minimum: 8, maximum: 12, targetGroups: 2, extraObject: true),
          (minimum: 10, maximum: 15, targetGroups: 2, extraObject: true),
          (minimum: 12, maximum: 16, targetGroups: 3, extraObject: false),
          (minimum: 14, maximum: 17, targetGroups: 2, extraObject: true),
        ],
      SessionDifficulty.extreme => const [
          (minimum: 13, maximum: 16, targetGroups: 2, extraObject: true),
          (minimum: 15, maximum: 18, targetGroups: 3, extraObject: false),
          (minimum: 16, maximum: 18, targetGroups: 2, extraObject: true),
          (minimum: 17, maximum: 20, targetGroups: 3, extraObject: false),
        ],
    };
    return [
      for (var round = 0; round < rounds.length; round++)
        _generateProblem(
          theme,
          objects[round],
          objects[(round + 1) % objects.length],
          rounds[round],
          seenAnswers,
          random,
          closeChoices: difficulty.index >= SessionDifficulty.hard.index,
        ),
    ];
  }

  static CountingProblem _generateProblem(
    CountingTheme theme,
    CountingObject target,
    CountingObject other,
    _CountingRound round,
    Set<int> seenAnswers,
    Random random, {
    required bool closeChoices,
  }) {
    final possible = [
      for (var count = round.minimum; count <= round.maximum; count++)
        if (!seenAnswers.contains(count)) count,
    ];
    final total = possible[random.nextInt(possible.length)];
    seenAnswers.add(total);

    final groups = <CountingGroup>[];
    var remaining = total;
    for (var i = round.targetGroups; i > 1; i--) {
      // Reserve at least two objects per group and keep groups easy to scan.
      final lower = max(2, remaining - 9 * (i - 1));
      final upper = min(9, remaining - 2 * (i - 1));
      final count = lower + random.nextInt(upper - lower + 1);
      groups.add(CountingGroup(target, count));
      remaining -= count;
    }
    groups.add(CountingGroup(target, remaining));
    final extra =
        round.extraObject ? 2 + random.nextInt(min(4, 20 - total) - 1) : 0;
    if (round.extraObject) {
      groups.insert(
          random.nextInt(groups.length + 1), CountingGroup(other, extra));
    }

    final places = [...theme.places]..shuffle(random);
    final story = [
      for (final (i, group) in groups.indexed)
        switch (i) {
          0 => 'You see ${group.count} ${group.object.plural} ${places[i]}.',
          1 => 'There are ${group.count} ${group.object.plural} ${places[i]}.',
          _ =>
            'Look ${places[i]} and you will find ${group.count} ${group.object.plural}.',
        },
    ].join(' ');
    final focus = round.extraObject ? 'Count only the ${target.plural}. ' : '';
    final question = 'How many ${target.plural} are there altogether?';

    final distractors = <int>{
      if (closeChoices) ...[total - 1, total + 1, total - 2, total + 2],
      if (round.extraObject) total + extra,
      for (final group in groups)
        if (group.object == target) total - group.count,
      total - 1,
      total + 1,
      total - 2,
      total + 2,
      total + 3,
    }..removeWhere((count) => count < 1 || count > 20 || count == total);
    final choices = [total, ...distractors.take(3)]..shuffle(random);
    return CountingProblem._(
      target: target,
      groups: List.unmodifiable(groups),
      prompt: '$story $focus$question',
      question: question,
      choices: List.unmodifiable(choices),
    );
  }
}
