import 'package:flutter/material.dart';

import '../game/game_engine.dart';
import '../level3/level3_screen.dart';
import '../models/game_level.dart';
import '../models/learner_progress.dart';
import '../models/mission.dart';
import '../services/storage_service.dart';
import '../widgets/illustrated_background.dart';
import '../widgets/mission_card.dart';
import 'create_story_screen.dart';
import 'math_castle_screen.dart';
import 'mission_screen.dart';

class AdventureMapScreen extends StatefulWidget {
  final LearnerProgress progress;
  final GameEngine engine;
  final StorageService storage;

  const AdventureMapScreen({
    super.key,
    required this.progress,
    required this.engine,
    required this.storage,
  });

  @override
  State<AdventureMapScreen> createState() => _AdventureMapScreenState();
}

class _AdventureMapScreenState extends State<AdventureMapScreen> {
  static const assetRoot = 'assets/image/card_level';
  late final PageController _pageController;
  late final PageController _levelTwoController;
  late int _currentPage;
  int _levelTwoPage = 0;
  int? _selectedLevel;

  @override
  void initState() {
    super.initState();
    _currentPage = ((widget.progress.currentLevel - 1) ~/ 2).clamp(0, 3);
    _pageController = PageController(initialPage: _currentPage);
    _levelTwoController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _levelTwoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedLevel != null) {
      return _buildMissionList(widget.engine.level(_selectedLevel!));
    }
    return _buildLevelPicker();
  }

  Widget _buildLevelPicker() {
    return Scaffold(
      body: IllustratedBackground(
        asset: 'assets/image/adventure_map_bg.png',
        veilOpacity: 0.05,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      '$assetRoot/choose_your_adventure.png',
                      height: 105,
                      fit: BoxFit.contain,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Semantics(
                        button: true,
                        label: 'Back',
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(40),
                          child: Image.asset(
                            '$assetRoot/back_button.png',
                            width: 68,
                            height: 68,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 4,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemBuilder: (context, page) {
                    final firstLevel = page * 2 + 1;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: _levelCard(firstLevel)),
                          const SizedBox(height: 12),
                          Expanded(child: _levelCard(firstLevel + 1)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              _pageIndicator(),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelCard(int levelNumber) {
    final unlocked = levelNumber <= widget.progress.currentLevel;
    final completed = levelNumber < widget.progress.currentLevel ||
        (levelNumber == 8 && widget.progress.castleUnlocked);

    return Semantics(
      button: true,
      enabled: unlocked,
      label: 'Level $levelNumber${unlocked ? '' : ', locked'}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            if (!unlocked) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Complete Level ${widget.progress.currentLevel} to unlock this adventure.'),
                ),
              );
              return;
            }
            setState(() => _selectedLevel = levelNumber);
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                '$assetRoot/level_$levelNumber.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              if (!unlocked)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.46),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Center(
                      child: Icon(Icons.lock_rounded,
                          color: Colors.white, size: 52),
                    ),
                  ),
                ),
              if (completed)
                const Positioned(
                  right: 8,
                  bottom: 8,
                  child: CircleAvatar(
                    backgroundColor: Color(0xFF33B86B),
                    child: Icon(Icons.check_rounded, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pageIndicator() {
    return SizedBox(
      width: 156,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset('$assetRoot/page_indicator.png', fit: BoxFit.fill),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              return GestureDetector(
                onTap: () => _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                ),
                child: Image.asset(
                  '$assetRoot/page_${index == _currentPage ? 'active' : 'deactive'}.png',
                  width: 22,
                  height: 22,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionList(GameLevel level) {
    if (level.number == 1) return _buildLevelOne(level);
    if (level.number == 2) return _buildLevelTwo(level);
    if (level.number == 3) {
      return Level3Screen(
        progress: widget.progress,
        storage: widget.storage,
        onBack: () => setState(() => _selectedLevel = null),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: IconButton(
          tooltip: 'Back to levels',
          onPressed: () => setState(() => _selectedLevel = null),
          icon: Image.asset('$assetRoot/back_button.png'),
        ),
        title: Text('Level ${level.number}: ${level.title}'),
      ),
      body: IllustratedBackground(
        asset: 'assets/image/mission_world_bg.png',
        veilOpacity: 0.28,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: const Color(0xFFFDF6D8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('🎯', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(level.goal,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (level.number == 8) ...[
              FilledButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateStoryScreen(
                        progress: widget.progress,
                        storage: widget.storage,
                      ),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Build Your Own World'),
              ),
              const SizedBox(height: 12),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: level.missions.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final mission = level.missions[index];
                return MissionCard(
                  mission: mission,
                  completed:
                      widget.progress.completedMissions.contains(mission.id),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MissionScreen(
                          mission: mission,
                          progress: widget.progress,
                          storage: widget.storage,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                );
              },
            ),
            if (widget.progress.castleUnlocked) ...[
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MathCastleScreen(
                      progress: widget.progress,
                      storage: widget.storage,
                    ),
                  ),
                ),
                icon: const Text('🏰'),
                label: const Text('Enter Math Castle'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLevelTwo(GameLevel level) {
    const root = 'assets/image/level_2';
    const pages = [
      [('l2_pizza', 'pizza.png'), ('l2_fruit', 'fruit_market.png')],
      [('l2_home', 'home.png'), ('l2_garage', 'car_garage.png')],
      [('l2_pet', 'pet_shop.png'), ('l2_game', 'game_shop.png')],
    ];

    return Scaffold(
      body: IllustratedBackground(
        asset: 'assets/image/adventure_map_bg.png',
        veilOpacity: 0.03,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 205,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        '$root/level_2_header.png',
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 4,
                      child: Semantics(
                        button: true,
                        label: 'Back to levels',
                        child: InkWell(
                          onTap: () => setState(() => _selectedLevel = null),
                          borderRadius: BorderRadius.circular(44),
                          child: Image.asset(
                            '$root/back_button.png',
                            width: 76,
                            height: 76,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _levelTwoController,
                  itemCount: pages.length,
                  onPageChanged: (page) => setState(() => _levelTwoPage = page),
                  itemBuilder: (context, pageIndex) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          Expanded(
                            child: _levelTwoMissionCard(
                                level, pages[pageIndex][0], root),
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: _levelTwoMissionCard(
                                level, pages[pageIndex][1], root),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              _levelTwoIndicator(),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelTwoMissionCard(
    GameLevel level,
    (String, String) item,
    String root,
  ) {
    final mission = level.missions.firstWhere((entry) => entry.id == item.$1);
    final completed = widget.progress.completedMissions.contains(mission.id);
    return Semantics(
      button: true,
      label: mission.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _openMission(mission),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                '$root/${item.$2}',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              if (completed)
                const Positioned(
                  right: 10,
                  bottom: 8,
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: Color(0xFF33B86B),
                    child: Icon(Icons.check_rounded,
                        color: Colors.white, size: 23),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelTwoIndicator() {
    const indicatorRoot = 'assets/image/card_level';
    return SizedBox(
      width: 126,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset('$indicatorRoot/page_indicator.png', fit: BoxFit.fill),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              return InkWell(
                onTap: () => _levelTwoController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                ),
                child: Image.asset(
                  '$indicatorRoot/page_${index == _levelTwoPage ? 'active' : 'deactive'}.png',
                  width: 22,
                  height: 22,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelOne(GameLevel level) {
    const levelAssets = 'assets/image/level_1';
    final missionButtons = <(String, String)>[
      ('l1_build', 'build_my_house.png'),
      ('l1_toy', 'toy_room.png'),
      ('l1_pet', 'pet_Care.png'),
      ('l1_cooking', 'cooking_time.png'),
    ];

    return Scaffold(
      body: IllustratedBackground(
        asset: 'assets/image/adventure_map_bg.png',
        veilOpacity: 0.03,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 205,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        '$levelAssets/level_1_header.png',
                        height: 185,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 4,
                      child: Semantics(
                        button: true,
                        label: 'Back to levels',
                        child: InkWell(
                          onTap: () => setState(() => _selectedLevel = null),
                          borderRadius: BorderRadius.circular(44),
                          child: Image.asset(
                            '$levelAssets/back_button.png',
                            width: 76,
                            height: 76,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Image.asset(
                  '$levelAssets/choose_your_mission.png',
                  height: 52,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  itemCount: missionButtons.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = missionButtons[index];
                    final mission = level.missions.firstWhere(
                      (candidate) => candidate.id == item.$1,
                    );
                    final completed =
                        widget.progress.completedMissions.contains(mission.id);
                    return Semantics(
                      key: ValueKey('level-1-mission-${mission.id}'),
                      button: true,
                      label: mission.title,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => _openMission(mission),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                '$levelAssets/${item.$2}',
                                width: double.infinity,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                              if (completed)
                                const Positioned(
                                  right: 10,
                                  top: 8,
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Color(0xFF33B86B),
                                    child: Icon(Icons.check_rounded,
                                        color: Colors.white, size: 22),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMission(Mission mission) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MissionScreen(
          mission: mission,
          progress: widget.progress,
          storage: widget.storage,
        ),
      ),
    );
    if (mounted) setState(() {});
  }
}
