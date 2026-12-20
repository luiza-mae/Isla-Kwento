import '../data/game_data.dart';
import '../models/game_level.dart';
import '../models/mission.dart';

class GameEngine {
  final List<GameLevel> levels = buildLevels();

  GameLevel level(int number) =>
      levels.firstWhere((item) => item.number == number);

  Mission mission(String id) {
    for (final level in levels) {
      for (final mission in level.missions) {
        if (mission.id == id) return mission;
      }
    }
    throw StateError('Mission not found: $id');
  }

  bool sumAllowed(int a, int b) => a >= 0 && b >= 0 && a + b <= 20;
}
