import 'package:flutter_test/flutter_test.dart';
import 'package:isla_kwento/game/counting_problem.dart';
import 'package:isla_kwento/game/session_difficulty.dart';
import 'package:isla_kwento/game/session_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Each session requires its own themes and passing assessment', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final learner = SessionProgress(prefs, ' Lina ');
    final reader = SessionProgress(prefs, 'LINA');
    final other = SessionProgress(prefs, 'Ali');

    for (var session = 1; session <= sessionCount; session++) {
      final difficulty = SessionDifficulty.values[(session - 1) % 4];
      expect(reader.sessionUnlocked(session), isTrue);
      expect(reader.sessionUnlocked(session + 1), isFalse);
      for (final theme in CountingTheme.values) {
        expect(reader.assessmentUnlocked(session, difficulty), isFalse);
        expect(reader.themeUnlocked(session, theme, difficulty), isTrue);
        for (final later in CountingTheme.values.skip(theme.index + 1)) {
          expect(reader.themeUnlocked(session, later, difficulty), isFalse);
        }
        await learner.completeTheme(session, theme, difficulty);
      }
      expect(reader.assessmentUnlocked(session, difficulty), isTrue);
      expect(reader.sessionUnlocked(session + 1), isFalse);
      await learner.passAssessment(session, difficulty);
      expect(reader.assessmentPassed(session, difficulty), isTrue);
      expect(other.assessmentPassed(session, difficulty), isFalse);
      expect(other.themeCompleted(session, CountingTheme.house, difficulty),
          isFalse);
    }
    expect(reader.sessionUnlocked(sessionCount + 1), isFalse);
  });

  test('Earlier practice belongs to its saved learner and difficulty',
      () async {
    SharedPreferences.setMockInitialValues({
      SessionProgress.legacyLearnerKey: 'lina',
      'isla_kwento_session_1_complete_house_building': true,
      'isla_kwento_session_2_complete_house_building_hard': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final learner = SessionProgress(prefs, 'Lina');
    final other = SessionProgress(prefs, 'Ali');
    expect(
        learner.themeCompleted(
            1, CountingTheme.house, SessionDifficulty.medium),
        isTrue);
    expect(
        learner.themeCompleted(2, CountingTheme.house, SessionDifficulty.hard),
        isTrue);
    expect(learner.themeUnlocked(1, CountingTheme.toys, SessionDifficulty.easy),
        isFalse);
    expect(learner.sessionUnlocked(2), isFalse);
    expect(
        other.themeCompleted(1, CountingTheme.house, SessionDifficulty.medium),
        isFalse);
  });

  test('Only first answers count and the pass mark rounds up to a whole answer',
      () {
    final attempt = AssessmentAttempt();
    expect(attempt.passed, isFalse);
    for (var item = 0; item < 6; item++) {
      attempt.record(item, item < 4);
      attempt.record(item, true);
    }
    expect(attempt.score, 4);
    expect(attempt.total, 6);
    expect(attempt.passed, isFalse);
    for (var item = 6; item < 9; item++) {
      attempt.record(item, true);
    }
    expect(attempt.score, 7);
    expect(attempt.total, 9);
    expect(attempt.passed, isTrue);
  });
}
