class LearningEvidence {
  bool understoodOralProblem;
  bool understoodPicture;
  bool identifiedQuantities;
  bool representedAddition;
  bool solvedCorrectly;
  bool explainedAnswer;
  bool appliedSkill;

  LearningEvidence({
    this.understoodOralProblem = false,
    this.understoodPicture = false,
    this.identifiedQuantities = false,
    this.representedAddition = false,
    this.solvedCorrectly = false,
    this.explainedAnswer = false,
    this.appliedSkill = false,
  });

  Map<String, dynamic> toJson() => {
        'understoodOralProblem': understoodOralProblem,
        'understoodPicture': understoodPicture,
        'identifiedQuantities': identifiedQuantities,
        'representedAddition': representedAddition,
        'solvedCorrectly': solvedCorrectly,
        'explainedAnswer': explainedAnswer,
        'appliedSkill': appliedSkill,
      };

  factory LearningEvidence.fromJson(Map<String, dynamic> json) {
    return LearningEvidence(
      understoodOralProblem: json['understoodOralProblem'] == true,
      understoodPicture: json['understoodPicture'] == true,
      identifiedQuantities: json['identifiedQuantities'] == true,
      representedAddition: json['representedAddition'] == true,
      solvedCorrectly: json['solvedCorrectly'] == true,
      explainedAnswer: json['explainedAnswer'] == true,
      appliedSkill: json['appliedSkill'] == true,
    );
  }
}
