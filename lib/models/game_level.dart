import 'mission.dart';

class GameLevel {
  final int number;
  final String title;
  final String goal;
  final List<Mission> missions;

  const GameLevel({
    required this.number,
    required this.title,
    required this.goal,
    required this.missions,
  });
}
