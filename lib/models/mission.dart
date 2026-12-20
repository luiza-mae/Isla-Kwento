import 'problem.dart';

class Mission {
  final String id;
  final String title;
  final String icon;
  final String description;
  final MathProblem problem;
  final String badgeId;

  const Mission({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
    required this.problem,
    required this.badgeId,
  });
}
