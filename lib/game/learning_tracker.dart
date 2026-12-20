import '../models/learning_evidence.dart';
import '../models/learner_progress.dart';

class LearningTracker {
  static LearningEvidence evidenceFor(
      LearnerProgress progress, String missionId) {
    return progress.evidenceByMission.putIfAbsent(
      missionId,
      () => LearningEvidence(),
    );
  }

  static bool missionShowsStrongEvidence(LearningEvidence e) {
    return e.solvedCorrectly && e.representedAddition && e.explainedAnswer;
  }

  static bool meetsLevelGoal(int level, LearningEvidence e) {
    switch (level) {
      case 1:
      case 4:
        return e.representedAddition && e.solvedCorrectly;
      case 2:
        return e.understoodPicture && e.solvedCorrectly;
      case 3:
        return e.understoodOralProblem && e.solvedCorrectly;
      case 5:
        return e.solvedCorrectly && e.explainedAnswer;
      case 6:
        return e.identifiedQuantities &&
            e.representedAddition &&
            e.solvedCorrectly;
      case 7:
        return missionShowsStrongEvidence(e);
      default:
        return false;
    }
  }
}
