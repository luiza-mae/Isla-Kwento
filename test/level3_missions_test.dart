import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isla_kwento/level3/animated_object_scene.dart';
import 'package:isla_kwento/level3/animated_road_scene.dart';
import 'package:isla_kwento/level3/listening_mission_configs.dart';
import 'package:isla_kwento/level3/listening_mission_screen.dart';
import 'package:isla_kwento/level3/mission_scenario.dart';
import 'package:isla_kwento/models/learner_progress.dart';
import 'package:isla_kwento/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events'
    ]) {
      messenger.setMockMethodCallHandler(
          MethodChannel(channel), (_) async => null);
    }
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method == 'create') {
        final id = (call.arguments as Map)['playerId'];
        messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$id'),
            (_) async => null);
      }
      // Exercise the supported fallback when music cannot play on a device.
      if (call.method == 'setReleaseMode') {
        throw PlatformException(code: 'unavailable');
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'), (_) async => 1);
  });

  test('all mission HUDs and five round scenarios reference supplied assets',
      () {
    for (final config in levelThreeMissions) {
      for (final file in [
        'background.png',
        'back_button.png',
        'page_hud.png',
        'text_hud_problem.png',
        'choice_1.png',
        'choice_2.png',
        'choice_3.png',
        'choice_4.png',
        if (config.headerFile != null) config.headerFile!
      ]) {
        expect(File('${config.assetRoot}$file').existsSync(), isTrue,
            reason: '${config.missionId}: $file');
      }
      for (var round = 1; round <= 5; round++) {
        expect(
            File('${config.assetRoot}${config.scenario(round).file}')
                .existsSync(),
            isTrue);
      }
    }
    expect(
        File('assets/bg_music/level3_loop.wav').lengthSync(), greaterThan(44));
  });

  testWidgets('every mission uses the sample layout and pauses its scene',
      (tester) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final config in levelThreeMissions) {
      await tester.pumpWidget(MaterialApp(
          home: ListeningMissionScreen(
              config: config,
              progress: LearnerProgress(),
              storage: StorageService())));
      await tester.pump();
      await tester.pump();
      expect(find.text('1/5'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.textContaining(config.scenario(1).name), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Pause game'));
      await tester.pump();
      expect(find.byKey(const ValueKey('pause_menu_hud')), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      expect(find.byKey(const ValueKey('home_button')), findsOneWidget);
      if (config.missionId == 'l3_bus') {
        expect(
            tester
                .widget<AnimatedRoadScene>(find.byType(AnimatedRoadScene))
                .paused,
            isTrue);
      } else {
        expect(
            tester
                .widget<AnimatedObjectScene>(find.byType(AnimatedObjectScene))
                .paused,
            isTrue);
      }
      await tester.pump(const Duration(seconds: 8));
      expect(find.text('1/5'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('resume_button')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('pause_menu_hud')), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    }
  });

  testWidgets('five scenarios save completion and unlock the next level',
      (tester) async {
    final config = levelThreeMissions[1];
    final progress = LearnerProgress(
        currentLevel: 3, completedMissions: {'l1_car', 'l2_garage'});
    await tester.pumpWidget(MaterialApp(
        home: ListeningMissionScreen(
            config: config, progress: progress, storage: StorageService())));
    for (var round = 1; round <= 5; round++) {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(find.text('$round/5'), findsOneWidget);
      expect(find.textContaining(config.scenario(round).name), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 6200));
      await tester.pump(const Duration(milliseconds: 100));
      final scene =
          tester.widget<AnimatedObjectScene>(find.byType(AnimatedObjectScene));
      expect(scene.asset, '${config.assetRoot}${config.scenario(round).file}');
      await tester.tap(find.text('${scene.first + scene.added}'));
      await tester.pump();
      expect(find.text('Great listening!'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    }
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.text('Super Listener!'), findsOneWidget);
    expect(progress.completedMissions, contains(config.missionId));
    expect(progress.stars, 3);
    expect(progress.currentLevel, 4);
    final saved = await StorageService().loadProgress();
    expect(saved.completedMissions, contains(config.missionId));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('correct answer waits while paused and restart resets the round',
      (tester) async {
    final config = levelThreeMissions[1];
    await tester.pumpWidget(MaterialApp(
        home: ListeningMissionScreen(
            config: config,
            progress: LearnerProgress(),
            storage: StorageService())));
    await tester.pump();
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 6200));
    await tester.pump(const Duration(milliseconds: 100));
    final scene =
        tester.widget<AnimatedObjectScene>(find.byType(AnimatedObjectScene));
    await tester.tap(find.text('${scene.first + scene.added}'));
    await tester.pump();
    expect(find.text('Great listening!'), findsOneWidget,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => text.data)
            .join(' | '));
    await tester.tap(find.bySemanticsLabel('Pause game'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1/5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('resume_button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('2/5'), findsOneWidget);
    expect(find.textContaining('apples'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pause game'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('restart_button')));
    await tester.pump();
    await tester.pump();
    expect(find.text('1/5'), findsOneWidget);
    expect(find.textContaining('spoons'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
