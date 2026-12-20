import 'listening_mission_config.dart';

enum ObjectMotion { slide, drop, bounce, fly }

class MissionScenario {
  final String name;
  final String file;
  final String action;
  final ObjectMotion motion;
  const MissionScenario(this.name, this.file, this.action, this.motion);
}

extension MissionArtwork on ListeningMissionConfig {
  String get assetRoot =>
      backgroundAsset.substring(0, backgroundAsset.lastIndexOf('/') + 1);
  String? get headerFile => switch (missionId) {
        'l3_bus' || 'l3_cook' || 'l3_market' => 'header_text.png',
        'l3_pet' => 'pet_mission.png',
        _ => null,
      };
  MissionScenario scenario(int round) {
    final scenarios = switch (missionId) {
      'l3_bus' => const [
          MissionScenario('blue cars', 'car_blue.png', 'drive onto the road',
              ObjectMotion.slide),
          MissionScenario('red cars', 'car_red.png', 'drive onto the road',
              ObjectMotion.slide),
          MissionScenario('trucks', 'truck_blue.png', 'drive onto the road',
              ObjectMotion.slide),
          MissionScenario(
              'taxis', 'taxi.png', 'drive onto the road', ObjectMotion.slide),
          MissionScenario('green cars', 'car_green.png', 'drive onto the road',
              ObjectMotion.slide),
        ],
      'l3_cook' => const [
          MissionScenario('spoons', 'spoon.png', 'are placed on the table',
              ObjectMotion.drop),
          MissionScenario('apples', 'apple.png', 'are placed on the table',
              ObjectMotion.drop),
          MissionScenario('carrots', 'carrot.png', 'are placed on the table',
              ObjectMotion.drop),
          MissionScenario('bananas', 'banana.png', 'are placed on the table',
              ObjectMotion.drop),
          MissionScenario(
              'pots', 'pot.png', 'are placed on the table', ObjectMotion.drop),
        ],
      'l3_pet' => const [
          MissionScenario('balls', 'ball.png', 'bounce into the garden',
              ObjectMotion.bounce),
          MissionScenario('bones', 'bone.png', 'are placed in the garden',
              ObjectMotion.drop),
          MissionScenario('duck toys', 'duck_toy.png',
              'are placed in the garden', ObjectMotion.drop),
          MissionScenario('rubber toys', 'rubber_toy.png',
              'bounce into the garden', ObjectMotion.bounce),
          MissionScenario('bowls', 'bowl.png', 'are placed in the garden',
              ObjectMotion.drop),
        ],
      'l3_market' => const [
          MissionScenario('bananas', 'banana.png',
              'are placed on the market stall', ObjectMotion.drop),
          MissionScenario('oranges', 'orange.png',
              'are placed on the market stall', ObjectMotion.drop),
          MissionScenario('grapes', 'grapes.png',
              'are placed on the market stall', ObjectMotion.drop),
          MissionScenario('mangoes', 'manggo.png',
              'are placed on the market stall', ObjectMotion.drop),
          MissionScenario('strawberries', 'strawberry.png',
              'are placed on the market stall', ObjectMotion.drop),
        ],
      'l3_space' => const [
          MissionScenario('rockets', 'object.png', 'fly into the spaceport',
              ObjectMotion.fly)
        ],
      _ => const [
          MissionScenario('school bags', 'object.png',
              'are placed at the school', ObjectMotion.slide)
        ],
    };
    return scenarios[(round - 1) % scenarios.length];
  }
}
