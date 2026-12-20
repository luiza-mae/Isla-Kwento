import '../models/learner_progress.dart';

class UnlockManager {
  static void update(LearnerProgress progress) {
    while (progress.currentLevel < 8) {
      final prefix = 'l${progress.currentLevel}_';
      if (!progress.completedMissions.any((id) => id.startsWith(prefix))) break;
      progress.currentLevel++;
    }
  }
}
