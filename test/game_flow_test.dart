import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isla_kwento/game/learning_tracker.dart';
import 'package:isla_kwento/game/game_engine.dart';
import 'package:isla_kwento/game/unlock_manager.dart';
import 'package:isla_kwento/level2/picture_game_configs.dart';
import 'package:isla_kwento/level3/listening_mission_configs.dart';
import 'package:isla_kwento/level3/listening_problem_generator.dart';
import 'package:isla_kwento/models/learner_progress.dart';
import 'package:isla_kwento/screens/adventure_map_screen.dart';
import 'package:isla_kwento/services/storage_service.dart';

void main() {
  test('one chosen mission unlocks the next level', () {
    final progress = LearnerProgress();
    progress.completedMissions.add('l1_pet');

    UnlockManager.update(progress);

    expect(progress.currentLevel, 2);
  });

  test('progress only advances through completed level paths', () {
    final progress = LearnerProgress(
      completedMissions: {'l1_car', 'l2_game', 'l4_house'},
    );

    UnlockManager.update(progress);

    expect(progress.currentLevel, 3);
  });

  test('boss mission requires solve, representation, and explanation', () {
    final progress = LearnerProgress();
    final evidence = LearningTracker.evidenceFor(progress, 'l7_space')
      ..solvedCorrectly = true
      ..representedAddition = true;

    expect(LearningTracker.meetsLevelGoal(7, evidence), isFalse);

    evidence.explainedAnswer = true;
    expect(LearningTracker.meetsLevelGoal(7, evidence), isTrue);
  });

  test('all six Picture World missions use complete reusable configs', () {
    expect(pictureGameConfigs.length, 6);
    expect(
      pictureGameConfigs.keys,
      containsAll([
        'l2_pizza',
        'l2_fruit',
        'l2_garage',
        'l2_game',
        'l2_pet',
        'l2_home'
      ]),
    );
    for (final config in pictureGameConfigs.values) {
      expect(config.backgroundAsset, isNotEmpty);
      expect(config.targetAsset, isNotEmpty);
      expect(config.draggableAssets.length, greaterThanOrEqualTo(5));
      expect(config.targetSlots.length, greaterThanOrEqualTo(10));
    }
  });

  test('all six Listen and Find missions have complete reusable configs', () {
    expect(levelThreeMissions.length, 6);
    expect(
      levelThreeMissions.map((config) => config.missionId),
      containsAll([
        'l3_bus',
        'l3_cook',
        'l3_pet',
        'l3_space',
        'l3_school',
        'l3_market'
      ]),
    );
    for (final config in levelThreeMissions) {
      expect(config.backgroundAsset, isNotEmpty);
      expect(config.objectAsset, isNotEmpty);
      expect(config.objectName, isNotEmpty);
    }
  });

  test('listening problems stay within ten and increase answer choices', () {
    final generator = ListeningProblemGenerator();
    final easy =
        generator.create(round: 1, objectName: 'cars', storyPlace: 'the road');
    final hard =
        generator.create(round: 5, objectName: 'cars', storyPlace: 'the road');

    expect(easy.answer, inInclusiveRange(2, 10));
    expect(easy.choices, hasLength(3));
    expect(easy.choices, contains(easy.answer));
    expect(hard.answer, inInclusiveRange(2, 10));
    expect(hard.choices, hasLength(4));
    expect(hard.choices, contains(hard.answer));
  });

  testWidgets('level picker starts on the learner current two-level page',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final progress = LearnerProgress(currentLevel: 3);

    await tester.pumpWidget(
      MaterialApp(
        home: AdventureMapScreen(
          progress: progress,
          engine: GameEngine(),
          storage: StorageService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.image(const AssetImage('assets/image/card_level/level_3.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/image/card_level/level_4.png')),
      findsOneWidget,
    );
    expect(find.byType(PageView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
