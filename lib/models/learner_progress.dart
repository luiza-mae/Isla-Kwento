import 'learning_evidence.dart';

class LearnerProgress {
  int currentLevel;
  int stars;
  final Set<String> completedMissions;
  final Set<String> earnedBadges;
  final Map<String, LearningEvidence> evidenceByMission;
  bool castleUnlocked;

  LearnerProgress({
    this.currentLevel = 1,
    this.stars = 0,
    Set<String>? completedMissions,
    Set<String>? earnedBadges,
    Map<String, LearningEvidence>? evidenceByMission,
    this.castleUnlocked = false,
  })  : completedMissions = completedMissions ?? <String>{},
        earnedBadges = earnedBadges ?? <String>{},
        evidenceByMission = evidenceByMission ?? <String, LearningEvidence>{};

  Map<String, dynamic> toJson() => {
        'currentLevel': currentLevel,
        'stars': stars,
        'completedMissions': completedMissions.toList(),
        'earnedBadges': earnedBadges.toList(),
        'evidenceByMission': evidenceByMission.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'castleUnlocked': castleUnlocked,
      };

  factory LearnerProgress.fromJson(Map<String, dynamic> json) {
    final rawEvidence =
        (json['evidenceByMission'] as Map?)?.cast<String, dynamic>() ?? {};
    return LearnerProgress(
      currentLevel: (json['currentLevel'] as num?)?.toInt() ?? 1,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      completedMissions: ((json['completedMissions'] as List?) ?? [])
          .map((e) => e.toString())
          .toSet(),
      earnedBadges: ((json['earnedBadges'] as List?) ?? [])
          .map((e) => e.toString())
          .toSet(),
      evidenceByMission: rawEvidence.map(
        (key, value) => MapEntry(
          key,
          LearningEvidence.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
      castleUnlocked: json['castleUnlocked'] == true,
    );
  }
}
