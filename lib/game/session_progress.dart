import 'package:shared_preferences/shared_preferences.dart';

import 'counting_problem.dart';
import 'session_difficulty.dart';

const sessionCount = 8;

class SessionProgress {
  SessionProgress(this._prefs, String learner) : learnerId = idFor(learner);

  static const legacyLearnerKey = 'isla_kwento_legacy_progress_learner';
  static String idFor(String name) =>
      Uri.encodeComponent(name.trim().toLowerCase());

  final SharedPreferences _prefs;
  final String learnerId;

  String _practiceKey(
          int session, CountingTheme theme, SessionDifficulty level) =>
      'isla_kwento_learner_${learnerId}_session_${session}_${level.name}_${theme.folder}';

  String _assessmentKey(int session, SessionDifficulty level) =>
      'isla_kwento_learner_${learnerId}_assessment_${session}_${level.name}';

  bool themeCompleted(
      int session, CountingTheme theme, SessionDifficulty level) {
    if (_prefs.getBool(_practiceKey(session, theme, level)) == true) {
      return true;
    }
    if (_prefs.getString(legacyLearnerKey) != learnerId) return false;
    final suffix = level == SessionDifficulty.medium ? '' : '_${level.name}';
    return _prefs.getBool(
            'isla_kwento_session_${session}_complete_${theme.folder}$suffix') ??
        false;
  }

  Future<bool> completeTheme(
          int session, CountingTheme theme, SessionDifficulty level) =>
      _prefs.setBool(_practiceKey(session, theme, level), true);

  bool assessmentPassed(int session, SessionDifficulty level) =>
      _prefs.getBool(_assessmentKey(session, level)) ?? false;

  Future<bool> passAssessment(int session, SessionDifficulty level) =>
      _prefs.setBool(_assessmentKey(session, level), true);

  bool sessionUnlocked(int session) {
    if (session < 1 || session > sessionCount) return false;
    for (var previous = 1; previous < session; previous++) {
      if (!SessionDifficulty.values
          .any((level) => assessmentPassed(previous, level))) {
        return false;
      }
    }
    return true;
  }

  bool themeUnlocked(
          int session, CountingTheme theme, SessionDifficulty level) =>
      sessionUnlocked(session) &&
      CountingTheme.values
          .take(theme.index)
          .every((earlier) => themeCompleted(session, earlier, level));

  bool assessmentUnlocked(int session, SessionDifficulty level) =>
      sessionUnlocked(session) &&
      CountingTheme.values
          .every((theme) => themeCompleted(session, theme, level));
}

class AssessmentAttempt {
  final _answers = <int, bool>{};

  void record(int item, bool correct) =>
      _answers.putIfAbsent(item, () => correct);

  int get score => _answers.values.where((correct) => correct).length;
  int get total => _answers.length;
  bool get passed => total > 0 && score * 4 >= total * 3;
}
