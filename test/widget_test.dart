import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isla_kwento/app/app.dart';
import 'package:isla_kwento/game/counting_problem.dart';
import 'package:isla_kwento/game/group_comparison.dart';
import 'package:isla_kwento/game/number_sequence.dart';
import 'package:isla_kwento/game/session_difficulty.dart';
import 'package:isla_kwento/game/session_progress.dart';

Future<SessionProgress> _unlockSessionsForPractice(int lastSession) async {
  final progress =
      SessionProgress(await SharedPreferences.getInstance(), 'Lina');
  for (var session = 1; session < lastSession; session++) {
    await progress.passAssessment(session, SessionDifficulty.medium);
  }
  return progress;
}

Future<void> _unlockThemeForPractice(SessionProgress progress, int session,
    CountingTheme theme, SessionDifficulty difficulty) async {
  for (final earlier in CountingTheme.values.take(theme.index)) {
    await progress.completeTheme(session, earlier, difficulty);
  }
}

Future<void> _finishLearn(
  WidgetTester tester,
  int session,
  String answer, {
  bool startingGame = true,
}) async {
  expect(find.text('Session $session · Learn'), findsOneWidget);
  expect(find.byType(Dialog), findsOneWidget);
  await tester.tap(find.text('NEXT'));
  await tester.pumpAndSettle();
  expect(find.text('Try an example'), findsOneWidget);
  if (session == 1) {
    await tester.tap(find.text('SHOW OBJECTS'));
    await tester.pumpAndSettle();
  }
  if (session == 7) {
    for (final (side, count) in [('left', 2), ('right', 3)]) {
      for (var i = 0; i < count; i++) {
        await tester.tap(find.bySemanticsLabel('Practice $side input'));
        await tester.pump();
      }
    }
  }
  final card = find.bySemanticsLabel('Practice answer $answer');
  if (session == 4) {
    final slot = find.byKey(const ValueKey('tutorial_empty_slot'));
    await tester.drag(card, tester.getCenter(slot) - tester.getCenter(card));
  } else {
    await tester.tap(card);
  }
  await tester.pumpAndSettle();
  expect(find.textContaining('That’s right!'), findsOneWidget);
  expect(tester.getSemantics(card).hint, 'Correct');
  await tester.tap(find.text(startingGame ? 'START SESSION' : 'DONE'));
  await tester.pumpAndSettle();
  expect(find.text('Session $session · Learn'), findsNothing);
}

CountingObject _targetIn(String prompt, CountingTheme theme) =>
    theme.objects.singleWhere(
      (object) => prompt.contains('How many ${object.plural} '),
    );

int _countIn(String prompt, CountingObject object) =>
    RegExp(r'\b(\d+) ' + RegExp.escape(object.plural) + r'\b')
        .allMatches(prompt)
        .fold(0, (total, match) => total + int.parse(match[1]!));

void main() {
  testWidgets('Landscape startup opens all three session activities',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final progress = await _unlockSessionsForPractice(8);
    await _unlockThemeForPractice(
        progress, 1, CountingTheme.cooking, SessionDifficulty.medium);
    await tester.pumpWidget(const IslaKwentoApp());
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      for (final path in [
        'assets/image/main_menu_bg.png',
        'assets/image/main_header_picture.png',
        'assets/image/start_button.png',
        'assets/image/setting_button.png',
        'assets/image/exit_button.png',
        'assets/image/adventure_map_bg.png',
        'assets/image/mission_world_bg.png',
        'assets/image/story_workshop_bg.png',
        'assets/image/math_castle_bg.png',
        'assets/image/math_hero_guide.png',
        'assets/image/reward_badges.png',
        'assets/image/card_level/choose_your_adventure.png',
        'assets/image/card_level/back_button.png',
        'assets/image/card_level/page_indicator.png',
        'assets/image/card_level/page_active.png',
        'assets/image/card_level/page_deactive.png',
        'assets/image/card_level/level_1.png',
        'assets/image/card_level/level_2.png',
        'assets/image/card_level/level_3.png',
        'assets/image/card_level/level_4.png',
        'assets/image/card_level/level_5.png',
        'assets/image/card_level/level_6.png',
        'assets/image/card_level/level_7.png',
        'assets/image/card_level/level_8.png',
        'assets/image/level_1/back_button.png',
        'assets/image/level_1/level_1_header.png',
        'assets/image/level_1/choose_your_mission.png',
        'assets/image/level_1/build_my_house.png',
        'assets/image/level_1/toy_room.png',
        'assets/image/level_1/pet_Care.png',
        'assets/image/level_1/cooking_time.png',
        'assets/image/ingame_buttons/back_button.png',
        'assets/image/ingame_buttons/board.png',
        'assets/image/ingame_buttons/build_button.png',
        'assets/image/ingame_buttons/listen_selected.png',
        'assets/image/ingame_buttons/listen_unselect.png',
        'assets/image/ingame_buttons/see_selected.png',
        'assets/image/ingame_buttons/see_unselect.png',
        'assets/image/ingame_buttons/build_selected.png',
        'assets/image/ingame_buttons/build_unselect.png',
        'assets/image/ingame_buttons/solve_selected.png',
        'assets/image/ingame_buttons/solve_unselect.png',
        'assets/image/ingame_buttons/explain_selected.png',
        'assets/image/ingame_buttons/explain_unselect.png',
        'assets/image/build_image/build_my_house_header.png',
        'assets/image/build_image/toy_room_header.png',
        'assets/image/build_image/pet_care_header.png',
        'assets/image/build_image/cooking_time_header.png',
        'assets/image/build_image/block.png',
        'assets/image/build_image/toy.png',
        'assets/image/build_image/bone.png',
        'assets/image/build_image/apple.png',
        'assets/image/level_2/back_button.png',
        'assets/image/level_2/level_2_header.png',
        'assets/image/level_2/pizza.png',
        'assets/image/level_2/fruit_market.png',
        'assets/image/level_2/home.png',
        'assets/image/level_2/car_garage.png',
        'assets/image/level_2/pet_shop.png',
        'assets/image/level_2/game_shop.png',
        'assets/image/level_2/board.png',
        'assets/image/level_2/page_board.png',
        'assets/image/level_2/pizza_shop/pizza_shop_bg.png',
        'assets/image/level_2/pizza_shop/pizza.png',
        'assets/image/level_2/pizza_shop/pepperoni.png',
        'assets/image/level_2/fruit_market/fruit_market_bg.png',
        'assets/image/level_2/fruit_market/basket.png',
        'assets/image/level_2/fruit_market/apple.png',
        'assets/image/level_2/car_garage/car_garage_bg.png',
        'assets/image/level_2/car_garage/garage.png',
        'assets/image/level_2/car_garage/red.png',
        'assets/image/level_2/game_shop/game_shop_bg.png',
        'assets/image/level_2/game_shop/box.png',
        'assets/image/level_2/game_shop/gold_coin.png',
        'assets/image/level_2/pet_shop/pet_shop_bg.png',
        'assets/image/level_2/pet_shop/pet_bed.png',
        'assets/image/level_2/pet_shop/ball.png',
        'assets/image/level_2/home/home_bg.png',
        'assets/image/level_2/home/householder.png',
        'assets/image/level_2/home/book.png',
      ]) {
        final bytes = await rootBundle.load(path);
        final image = await decodeImageFromList(bytes.buffer.asUint8List());
        expect(image.width, greaterThan(0));
        expect(image.height, greaterThan(0));
        image.dispose();
      }
    });

    await tester.pumpAndSettle();
    final start = find.text('START');
    double buttonWidth() =>
        tester.getBottomRight(start).dx - tester.getTopLeft(start).dx;
    final restingWidth = buttonWidth();
    final press = await tester.startGesture(tester.getCenter(start));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(buttonWidth(), lessThan(restingWidth));
    await press.up();
    await tester.pumpAndSettle();
    expect(buttonWidth(), closeTo(restingWidth, .1));
    expect(find.text('Enter your name to start.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Lina');
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();
    final settings = find.text('SETTING');
    expect(tester.getCenter(settings).dx,
        lessThan(tester.getCenter(find.text('PLAY')).dx));
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Voice narration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Session 3'), findsOneWidget);
    final pages = find.byKey(const ValueKey('session_pages'));
    await tester.drag(pages, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Session 4'), findsOneWidget);
    tester.binding.handlePointerEvent(PointerScrollEvent(
      kind: PointerDeviceKind.mouse,
      position: tester.getCenter(pages),
      scrollDelta: const Offset(0, 100),
    ));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Session 8'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Session page 1 of 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Session 1'));
    await tester.pumpAndSettle();

    Future<void> openTheme(CountingTheme theme, {int? firstSession}) async {
      await tester.tap(find.text(theme.title));
      await tester.pumpAndSettle();
      if (firstSession != null) {
        await _finishLearn(
            tester, firstSession, ['3', '4', '>'][firstSession - 1]);
      } else {
        expect(find.textContaining('· Learn'), findsNothing);
      }
      final background = find.image(AssetImage(
        'assets/image/session1screen/${theme.folder}/background.png',
      ));
      expect(background, findsOneWidget);
      expect(tester.getRect(background).width, closeTo(320 * 16 / 9, 1));
    }

    Future<void> backToThemes() async {
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EXIT'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('House Building'));
    await tester.pumpAndSettle();
    expect(find.text('Session 1 · Learn'), findsOneWidget);
    expect(find.text('PICK YOUR THEME TO LEARN'), findsOneWidget);
    final modal = tester.getRect(find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(AspectRatio),
    ));
    expect(modal.width, lessThan(640));
    expect(modal.height, lessThan(320));
    await tester.tapAt(Offset(modal.left / 2, modal.center.dy));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close lesson'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('isla_kwento_tutorial_1_lina'), isNull);

    await openTheme(CountingTheme.house, firstSession: 1);
    await backToThemes();
    await tester.tap(find.bySemanticsLabel('Learn how to play'));
    await tester.pumpAndSettle();
    await _finishLearn(tester, 1, '3', startingGame: false);
    expect(find.text('PICK YOUR THEME TO LEARN'), findsOneWidget);
    await openTheme(CountingTheme.toys);
    await backToThemes();
    await tester.tap(find.bySemanticsLabel('More themes'));
    await tester.pumpAndSettle();
    await openTheme(CountingTheme.cooking);
    await backToThemes();
    await openTheme(CountingTheme.pets);

    for (var round = 0; round < 4; round++) {
      final prompt = tester.widget<Text>(find.textContaining('How many')).data!;
      const theme = CountingTheme.pets;
      final target = _targetIn(prompt, theme);
      final answer = _countIn(prompt, target);
      final counts = {
        for (final object in theme.objects) object: _countIn(prompt, object),
      };
      final sceneObjects = find.byWidgetPredicate((widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          theme.objects.any((object) =>
              (widget.image as AssetImage).assetName ==
              'assets/image/session1screen/${theme.folder}/${object.asset}.png'));
      await tester.tap(find.text('SHOW OBJECTS'));
      await tester.pump();
      expect(sceneObjects, findsNothing);
      await tester.pump(const Duration(milliseconds: 90));
      expect(sceneObjects, findsOneWidget);
      await tester.pumpAndSettle();
      for (final entry in counts.entries) {
        expect(
          find.image(AssetImage(
            'assets/image/session1screen/pet_care/${entry.key.asset}.png',
          )),
          findsNWidgets(entry.value),
        );
      }
      if (round == 0) {
        final wrong =
            Iterable<int>.generate(20, (index) => index + 1).firstWhere(
          (choice) =>
              choice != answer && find.text('$choice').evaluate().isNotEmpty,
        );
        await tester.tap(find.bySemanticsLabel('Answer $wrong'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Try again'), findsOneWidget);
        final wrongCard = find.bySemanticsLabel('Answer $wrong');
        expect(tester.getSemantics(wrongCard).hint, 'Incorrect');
        expect(
            find.descendant(
                of: wrongCard,
                matching: find.image(const AssetImage(
                    'assets/image/session2screen/number_red.png'))),
            findsOneWidget);
      }
      final answerCard = find.bySemanticsLabel('Answer $answer');
      await tester.tap(answerCard);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(answerCard).hint, 'Correct');
      expect(
          find.descendant(
              of: answerCard,
              matching: find.image(const AssetImage(
                  'assets/image/session2screen/number_green.png'))),
          findsOneWidget);
      await tester.tap(find.text(round == 3 ? 'DONE' : 'NEXT'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.bySemanticsLabel('Session progress'));
    await tester.pumpAndSettle();
    expect(find.text('Lina’s Session 1 · Medium'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(prefs.getBool('isla_kwento_tutorial_1_lina'), isTrue);
    expect(prefs.getString('isla_kwento_player_name'), 'Lina');
    expect(
        progress.themeCompleted(
            1, CountingTheme.pets, SessionDifficulty.medium),
        isTrue);

    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Session 2'));
    await tester.pumpAndSettle();
    await openTheme(CountingTheme.house, firstSession: 2);
    expect(prefs.getBool('isla_kwento_tutorial_2_lina'), isTrue);
    expect(find.text('SHOW OBJECTS'), findsNothing);
    for (final asset in [
      'count_the_objects_title',
      'object_hud',
      'number_blue',
      'number_pink',
      'number_cyan',
      'number_yellow',
    ]) {
      expect(
        find.image(AssetImage('assets/image/session2screen/$asset.png')),
        findsOneWidget,
      );
    }
    expect(find.textContaining('Choose the matching number.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('PAUSE'), findsOneWidget);
    expect(find.text('EXIT'), findsOneWidget);
    await tester.tap(find.text('SETTING'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voice narration'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('isla_kwento_narration'), isTrue);
    await tester.tap(find.text('Voice narration'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RESUME'));
    await tester.pumpAndSettle();

    for (var round = 0; round < 4; round++) {
      final question = find.textContaining('How many');
      final target =
          _targetIn(tester.widget<Text>(question).data!, CountingTheme.house);
      final objects = find.image(AssetImage(
        'assets/image/session1screen/house_building/${target.asset}.png',
      ));
      final count = objects.evaluate().length;
      expect(count, greaterThan(0));
      final answer = find.bySemanticsLabel('Answer $count');
      expect(tester.getRect(question).bottom,
          lessThan(tester.getRect(objects.first).top));
      expect(tester.getRect(objects.first).bottom,
          lessThan(tester.getRect(answer).top));
      await tester.tap(answer);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(answer).hint, 'Correct');
      await tester.tap(find.text(round == 3 ? 'DONE' : 'NEXT'));
      await tester.pumpAndSettle();
    }
    expect(
        progress.themeCompleted(
            2, CountingTheme.house, SessionDifficulty.medium),
        isTrue);
    expect(
        progress.themeCompleted(
            2, CountingTheme.toys, SessionDifficulty.medium),
        isFalse);
    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Session 3'));
    await tester.pumpAndSettle();
    await openTheme(CountingTheme.house, firstSession: 3);
    expect(prefs.getBool('isla_kwento_tutorial_3_lina'), isTrue);

    final relations = <ComparisonRelation>{};
    for (var round = 0; round < 4; round++) {
      final counts = <int>[];
      for (final side in ['Left', 'Right']) {
        final badge = find.bySemanticsLabel(RegExp('^$side group: '));
        final label = tester.getSemantics(badge).label;
        final content = label.split(': ').last;
        final count = int.parse(content.split(' ').first);
        counts.add(count);
        final object = CountingTheme.house.objects
            .singleWhere((object) => content.endsWith(object.plural));
        expect(
            find.image(
                AssetImage('assets/image/session3screen/${object.asset}.png')),
            findsNWidgets(count));
      }
      final correct = ComparisonRelation.values.singleWhere(
        (relation) => relation.value == (counts[0] - counts[1]).sign,
      );
      relations.add(correct);
      if (round == 0) {
        final wrong = ComparisonRelation.values
            .firstWhere((relation) => relation != correct);
        await tester.tap(find.bySemanticsLabel(wrong.label));
        await tester.pumpAndSettle();
        expect(find.textContaining('Try again'), findsOneWidget);
        expect(
            tester.getSemantics(find.bySemanticsLabel(wrong.label).last).hint,
            'Incorrect');
      }
      await tester.tap(find.bySemanticsLabel(correct.label).last);
      await tester.pumpAndSettle();
      expect(
          tester.getSemantics(find.bySemanticsLabel(correct.label).last).hint,
          'Correct');
      await tester.tap(find.text(round == 3 ? 'DONE' : 'NEXT'));
      await tester.pumpAndSettle();
    }
    expect(relations, unorderedEquals(ComparisonRelation.values));
    expect(
        progress.themeCompleted(
            3, CountingTheme.house, SessionDifficulty.medium),
        isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Session 4 orders multiple paths, checks neighbors and saves each difficulty',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'isla_kwento_player_name': 'Lina',
      'isla_kwento_narration': false,
    });
    final progress = await _unlockSessionsForPractice(4);
    await _unlockThemeForPractice(
        progress, 4, CountingTheme.toys, SessionDifficulty.extreme);
    await tester.pumpWidget(const IslaKwentoApp());
    await tester.pumpAndSettle();
    for (final label in ['START', 'PLAY']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.bySemanticsLabel('Session page 2 of 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Session 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('House Building'));
    await tester.pumpAndSettle();
    await _finishLearn(tester, 4, '6');

    expect(find.bySemanticsLabel(RegExp(r'^Position \d+, empty$')),
        findsNWidgets(20));
    final card = find.bySemanticsLabel('Number card 2');
    final slot = find.bySemanticsLabel('Position 1, empty');
    await tester.drag(card, tester.getCenter(slot) - tester.getCenter(card));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Position 1, number 2'), findsOneWidget);
    for (final number in [1, ...List.generate(18, (index) => index + 3)]) {
      await tester.tap(find.bySemanticsLabel('Number card $number'));
      await tester.pump();
    }
    await tester.tap(find.text('CHECK ORDER'));
    await tester.pumpAndSettle();
    expect(find.textContaining('18 of 20 in order'), findsOneWidget);
    expect(
        tester.getSemantics(find.bySemanticsLabel('Position 1, number 2')).hint,
        'Incorrect');
    expect(
        tester.getSemantics(find.bySemanticsLabel('Position 3, number 3')).hint,
        'Correct');
    await tester.tap(find.bySemanticsLabel('Position 1, number 2'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Position 2, number 1'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Number card 2'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Number card 1'));
    await tester.pump();
    await tester.tap(find.text('CHECK ORDER'));
    await tester.pumpAndSettle();

    Future<void> answerNeighbors(int step) async {
      for (final (direction, offset) in [('before', -step), ('after', step)]) {
        final prompt =
            tester.widget<Text>(find.textContaining('comes $direction')).data!;
        final anchor = int.parse(RegExp(r'\d+').firstMatch(prompt)![0]!);
        final wrong = find.bySemanticsLabel('Answer $anchor');
        await tester.tap(wrong);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(wrong).hint, 'Incorrect');
        final answer = find.bySemanticsLabel('Answer ${anchor + offset}');
        await tester.tap(answer);
        await tester.pumpAndSettle();
        expect(tester.getSemantics(answer).hint, 'Correct');
        if (direction == 'before') {
          await tester.tap(find.text('NEXT QUESTION'));
          await tester.pumpAndSettle();
          expect(tester.getSemantics(answer).hint, isEmpty);
        }
      }
    }

    Future<void> orderPath(NumberSequence path) async {
      expect(find.textContaining(path.instruction), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Number card \d+$')),
          findsNWidgets(path.cards.length));
      for (final number in path.values) {
        await tester.tap(find.bySemanticsLabel('Number card $number'));
        await tester.pump();
      }
      await tester.tap(find.text('CHECK ORDER'));
      await tester.pumpAndSettle();
      await answerNeighbors(path.step);
    }

    await answerNeighbors(1);
    expect(find.textContaining('found both neighbors'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
        progress.themeCompleted(
            4, CountingTheme.house, SessionDifficulty.medium),
        isFalse);
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    final medium = NumberSequence.generateSet(
        CountingTheme.house, SessionDifficulty.medium, Random(0));
    await orderPath(medium.last);
    expect(find.textContaining('finished all 2 number paths'), findsOneWidget);
    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('isla_kwento_tutorial_4_lina'), isTrue);
    expect(
        progress.themeCompleted(
            4, CountingTheme.house, SessionDifficulty.medium),
        isTrue);

    await tester.tap(find.text('Extreme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toy Room'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    final extreme = NumberSequence.generateSet(
        CountingTheme.toys, SessionDifficulty.extreme, Random(0));
    for (final (index, path) in extreme.indexed) {
      await orderPath(path);
      await tester
          .tap(find.text(index == extreme.length - 1 ? 'DONE' : 'NEXT'));
      await tester.pumpAndSettle();
    }
    expect(
        progress.themeCompleted(
            4, CountingTheme.toys, SessionDifficulty.extreme),
        isTrue);
    expect(
        progress.themeCompleted(
            4, CountingTheme.toys, SessionDifficulty.medium),
        isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sessions 5 through 8 teach, play and save addition progress',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'isla_kwento_player_name': 'Lina',
      'isla_kwento_narration': false,
    });
    final progress = await _unlockSessionsForPractice(8);
    for (var session = 5; session <= 8; session++) {
      await _unlockThemeForPractice(progress, session, CountingTheme.cooking,
          SessionDifficulty.values[session - 5]);
    }
    await tester.pumpWidget(const IslaKwentoApp());
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    int numberFrom(String text, [int index = 0]) =>
        int.parse(RegExp(r'\d+').allMatches(text).elementAt(index)[0]!);
    int labeledNumber(String prefix) => numberFrom(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^$prefix'))).label);

    Finder answerFill(Color color) => find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == color);

    Future<void> enterTotal(int total, {bool keypad = false}) async {
      await tap(find.bySemanticsLabel('Enter total'));
      expect(find.text('Enter the total'), findsOneWidget);
      if (keypad) {
        for (final digit in '$total'.split('')) {
          await tap(find.descendant(
              of: find.byType(AlertDialog), matching: find.text(digit)));
        }
      } else {
        await tester.enterText(find.byType(TextField), '$total');
        await tester.pump();
      }
      await tap(find.text('USE TOTAL'));
    }

    await tap(find.text('START'));
    await tap(find.text('PLAY'));
    final prefs = await SharedPreferences.getInstance();
    for (var session = 5; session <= 8; session++) {
      final difficulty = SessionDifficulty.values[session - 5];
      await tap(
          find.bySemanticsLabel('Session page ${session <= 6 ? 2 : 3} of 3'));
      await tap(find.bySemanticsLabel('Session $session'));
      await tap(find.text(difficulty.label));
      await tap(find.bySemanticsLabel('More themes'));
      await tap(find.text('Cooking'));
      await _finishLearn(tester, session, session == 6 ? '2 + 3 = 5' : '5');
      expect(prefs.getBool('isla_kwento_tutorial_${session}_lina'), isTrue);
      for (var round = 0; round < 4; round++) {
        late final int left;
        late final int right;
        const enterTotalLabel = 'Enter total';
        if (session == 7) {
          left = numberFrom(tester
              .widget<Text>(find.textContaining('Left group · Need'))
              .data!);
          right = numberFrom(tester
              .widget<Text>(find.textContaining('Right group · Need'))
              .data!);
          if (round == 0) {
            final picture = find.byType(Draggable<int>).first;
            final target = find.byType(DragTarget<int>).first;
            await tester.drag(
                picture, tester.getCenter(target) - tester.getCenter(picture));
            await tester.pumpAndSettle();
            expect(find.text('1 placed'), findsOneWidget);
            await tap(find.text('RESET'));
            expect(find.text('0 placed'), findsNWidgets(2));
            await tap(find.text('CHECK'));
            expect(find.text('Check the number of pictures in each input box.'),
                findsOneWidget);
          }
          for (final (side, count) in [('left', left), ('right', right)]) {
            for (var i = 0; i < count; i++) {
              await tester.tap(find.bySemanticsLabel('Add to $side group'));
              await tester.pump();
            }
            if (side == 'left' && round == 0) {
              await tap(find.text('CHECK'));
              expect(
                  tester
                      .getSemantics(find.bySemanticsLabel('Add to left group'))
                      .hint,
                  'Correct');
              expect(
                  tester
                      .getSemantics(find.bySemanticsLabel('Add to right group'))
                      .hint,
                  'Incorrect');
              expect(answerFill(const Color(0xFFDDF4E6)), findsOneWidget);
              expect(answerFill(const Color(0xFFFCE1E4)), findsOneWidget);
            }
          }
        } else if (session == 8) {
          final story =
              tester.widget<Text>(find.textContaining('How many')).data!;
          left = numberFrom(story);
          right = numberFrom(story, 1);
          if (round == 0) {
            await tap(find.text('COUNT UP'));
            expect(find.text('?'), findsWidgets);
            await tap(find.text('PUT TOGETHER'));
            await enterTotal(left + right - 1, keypad: true);
            await tap(find.text('CHECK'));
            expect(
                tester
                    .getSemantics(find.bySemanticsLabel(enterTotalLabel))
                    .hint,
                'Incorrect');
          }
          await enterTotal(left + right, keypad: round == 0);
        } else {
          left = labeledNumber('First number ');
          right = labeledNumber('Second number ');
          final total = left + right;
          if (session == 5) {
            if (round == 0) {
              await enterTotal(total - 1, keypad: true);
              await tap(find.text('CHECK'));
              expect(find.textContaining('Try again'), findsOneWidget);
              expect(
                  tester
                      .getSemantics(find.bySemanticsLabel(enterTotalLabel))
                      .hint,
                  'Incorrect');
            }
            await enterTotal(total);
          } else {
            if (round == 0) {
              final wrong = total == 20 ? total - 1 : total + 1;
              final wrongChoice =
                  find.bySemanticsLabel('Equation $left + $right = $wrong');
              await tap(wrongChoice);
              expect(tester.getSemantics(wrongChoice).hint, isEmpty);
              await tap(find.text('CHECK'));
              expect(find.textContaining('Try again'), findsOneWidget);
              expect(tester.getSemantics(wrongChoice).hint, 'Incorrect');
            }
            await tap(
                find.bySemanticsLabel('Equation $left + $right = $total'));
          }
        }

        await tap(find.text('CHECK'));
        expect(find.text('That’s right! $left + $right = ${left + right}'),
            findsOneWidget);
        final checkedLabels = switch (session) {
          6 => ['Equation $left + $right = ${left + right}'],
          7 => ['Add to left group', 'Add to right group'],
          _ => [enterTotalLabel],
        };
        for (final label in checkedLabels) {
          expect(tester.getSemantics(find.bySemanticsLabel(label)).hint,
              'Correct');
        }
        expect(answerFill(const Color(0xFFDDF4E6)),
            findsNWidgets(session == 6 || session == 7 ? 2 : 1));
        await tap(find.text(round == 3 ? 'DONE' : 'NEXT'));
      }
      expect(
          progress.themeCompleted(session, CountingTheme.cooking, difficulty),
          isTrue);
      if (session == 8) {
        await tap(find.bySemanticsLabel('Learn how to play'));
        await _finishLearn(tester, session, '5', startingGame: false);
        await tap(find.text('Cooking'));
        expect(find.text('Solve the Story'), findsOneWidget);
        expect(find.byType(Dialog), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tap(find.text('BACK'));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Themes and assessments unlock in order for the active learner',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'isla_kwento_player_name': 'Lina',
      'isla_kwento_narration': false,
    });
    await tester.pumpWidget(const IslaKwentoApp());
    await tester.pumpAndSettle();

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> playRounds(CountingTheme theme, {int mistakes = 0}) async {
      for (var round = 0; round < 4; round++) {
        final prompt =
            tester.widget<Text>(find.textContaining('How many')).data!;
        final answer = _countIn(prompt, _targetIn(prompt, theme));
        expect(answer, lessThanOrEqualTo(9));
        if (round < mistakes) {
          final wrong = Iterable<int>.generate(20, (index) => index + 1)
              .firstWhere((number) =>
                  number != answer &&
                  find
                      .bySemanticsLabel('Answer $number')
                      .evaluate()
                      .isNotEmpty);
          await tap(find.bySemanticsLabel('Answer $wrong'));
          expect(find.textContaining('Try again'), findsOneWidget);
        }
        await tap(find.bySemanticsLabel('Answer $answer'));
        await tap(find.text(round == 3 ? 'DONE' : 'NEXT'));
      }
    }

    await tap(find.text('START'));
    await tap(find.text('SETTING'));
    await tap(find.byType(DropdownButton<SessionDifficulty>));
    await tap(find.text('Easy').last);
    await tap(find.text('ABOUT'));
    expect(find.text('About the Game'), findsOneWidget);
    await tap(find.text('DONE').last);
    await tap(find.text('DONE'));
    await tap(find.text('PLAY'));
    expect(find.bySemanticsLabel('Session 2 locked'), findsOneWidget);
    await tap(find.bySemanticsLabel('Session 2 locked'));
    expect(find.text('Session 2 is locked'), findsOneWidget);
    await tap(find.text('OK'));
    await tap(find.bySemanticsLabel('Session page 3 of 3'));
    expect(find.bySemanticsLabel('Session 8 locked'), findsOneWidget);
    await tap(find.bySemanticsLabel('Session page 1 of 3'));
    await tap(find.bySemanticsLabel('Session 1'));
    await tap(find.bySemanticsLabel('Toy Room locked'));
    expect(
        find.textContaining('Finish House Building on Easy'), findsOneWidget);
    await tap(find.text('OK'));
    await tap(find.bySemanticsLabel('Assessment locked'));
    expect(
        find.textContaining('Finish all four themes on Easy'), findsOneWidget);
    await tap(find.text('OK'));

    for (final theme in CountingTheme.values) {
      if (theme == CountingTheme.pets) {
        await tap(find.bySemanticsLabel('More themes'));
        expect(find.bySemanticsLabel('Cooking locked'), findsOneWidget);
      }
      await tap(find.bySemanticsLabel(theme.title));
      if (theme == CountingTheme.house) await _finishLearn(tester, 1, '3');
      await playRounds(theme);
    }
    await tap(find.text('Medium'));
    expect(find.bySemanticsLabel('Assessment locked'), findsOneWidget);
    await tap(find.text('Easy'));

    Future<void> completeAssessment(int mistakes) async {
      await tap(find.bySemanticsLabel('Assessment'));
      final details = tester
          .widget<Text>(find.textContaining('was picked at random'))
          .data!;
      final theme = CountingTheme.values
          .singleWhere((theme) => details.contains(theme.title));
      expect(details, startsWith('Easy'));
      await tap(find.text('START ASSESSMENT'));
      expect(find.text('ASSESSMENT'), findsOneWidget);
      expect(
          find.image(AssetImage(
              'assets/image/session1screen/${theme.folder}/background.png')),
          findsOneWidget);
      await playRounds(theme, mistakes: mistakes);
      expect(find.text('${4 - mistakes} / 4'), findsWidgets);
    }

    final prefs = await SharedPreferences.getInstance();
    final progress = SessionProgress(prefs, 'Lina');
    await completeAssessment(2);
    expect(find.text('Try the assessment again'), findsOneWidget);
    expect(progress.sessionUnlocked(2), isFalse);
    await tap(find.text('DONE'));
    await completeAssessment(1);
    expect(find.text('Assessment passed!'), findsOneWidget);
    expect(progress.assessmentPassed(1, SessionDifficulty.easy), isTrue);
    expect(progress.assessmentPassed(1, SessionDifficulty.medium), isFalse);
    expect(
        SessionProgress(prefs, 'Another learner').sessionUnlocked(2), isFalse);
    await tap(find.text('DONE'));
    await tap(find.text('BACK'));
    await tap(find.bySemanticsLabel('Session 2'));
    expect(find.bySemanticsLabel('House Building'), findsOneWidget);
    expect(find.bySemanticsLabel('Toy Room locked'), findsOneWidget);
    expect(find.bySemanticsLabel('Assessment locked'), findsOneWidget);
  });

  testWidgets('Guide animates during automatic narration and speaker replays',
      (tester) async {
    const channel = MethodChannel('flutter_tts');
    final messenger = tester.binding.defaultBinaryMessenger;
    final prompts = <String>[];
    Completer<int>? speech;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'speak') {
        final args = call.arguments;
        prompts.add(args is String ? args : args['text'] as String);
        final pending = Completer<int>();
        speech = pending;
        return pending.future;
      }
      if (call.method == 'stop' && speech != null) {
        speech!.complete(0);
        speech = null;
      }
      return 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> sendSpeechEvent(String method) async {
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall(method)),
        (_) {},
      );
      await tester.pump();
    }

    Finder guide(String frame) => find.image(ResizeImage(
          AssetImage('assets/image/session1screen/guide/$frame.png'),
          width: 640,
        ));

    Future<void> finishSpeech() async {
      speech!.complete(1);
      speech = null;
      await tester.pumpAndSettle();
    }

    SharedPreferences.setMockInitialValues({'isla_kwento_player_name': 'Lina'});
    await tester.pumpWidget(const IslaKwentoApp());
    await tester.pumpAndSettle();
    for (final label in ['START', 'PLAY']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.bySemanticsLabel('Session 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('House Building'));
    await tester.pumpAndSettle();

    expect(prompts.single, contains('listen to the whole clue'));
    await sendSpeechEvent('speak.onStart');
    await tester.pump(const Duration(milliseconds: 125));
    expect(guide('guide_pursed_lips'), findsOneWidget);
    await finishSpeech();
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(prompts.last, contains('How many building blocks'));
    prompts.clear();
    await tester.tap(find.text('START SESSION'));
    await tester.pumpAndSettle();

    expect(prompts, hasLength(1));
    expect(prompts.single, contains('How many'));
    final firstAnswer = _countIn(
      prompts.single,
      _targetIn(prompts.single, CountingTheme.house),
    );
    expect(guide('guide_neutral'), findsOneWidget);
    await sendSpeechEvent('speak.onStart');
    await tester.pump(const Duration(milliseconds: 125));
    expect(guide('guide_pursed_lips'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 115));
    expect(guide('guide_surprised'), findsOneWidget);
    await finishSpeech();
    expect(guide('guide_neutral'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Listen'));
    await tester.pump();
    expect(prompts, [prompts.first, prompts.first]);
    await sendSpeechEvent('speak.onStart');
    await tester.pump(const Duration(milliseconds: 125));
    expect(guide('guide_pursed_lips'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(speech, isNull);
    expect(guide('guide_neutral'), findsOneWidget);

    await tester.tap(find.text('RESUME'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Answer $firstAnswer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(prompts.last, isNot(prompts.first));
    expect(prompts.last, contains('How many'));
    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec()
          .encodeMethodCall(const MethodCall('speak.onError', 'unavailable')),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text(prompts.last), findsOneWidget);
    await finishSpeech();
  });
}
