import 'package:flutter/material.dart';

import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import 'listening_mission_config.dart';
import 'listening_mission_configs.dart';
import 'listening_mission_screen.dart';

class Level3Screen extends StatefulWidget {
  final LearnerProgress progress;
  final StorageService storage;
  final VoidCallback onBack;

  const Level3Screen({
    super.key,
    required this.progress,
    required this.storage,
    required this.onBack,
  });

  @override
  State<Level3Screen> createState() => _Level3ScreenState();
}

class _Level3ScreenState extends State<Level3Screen> {
  Future<void> _open(ListeningMissionConfig config) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListeningMissionScreen(
          config: config,
          progress: widget.progress,
          storage: widget.storage,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/image/level_3/level_3_bg.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 720;
                return Column(
                  children: [
                    _header(compact),
                    _goalBanner(compact),
                    SizedBox(height: compact ? 6 : 10),
                    Expanded(
                      child: GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 12 : 18,
                          2,
                          compact ? 12 : 18,
                          18,
                        ),
                        itemCount: levelThreeMissions.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: compact ? 9 : 13,
                          mainAxisSpacing: compact ? 9 : 13,
                          childAspectRatio: compact ? 1.25 : 1.08,
                        ),
                        itemBuilder: (_, index) =>
                            _missionCard(levelThreeMissions[index]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(bool compact) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 5, 10, 4),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back to levels',
            child: InkWell(
              onTap: widget.onBack,
              borderRadius: BorderRadius.circular(40),
              child: Image.asset(
                'assets/image/level_2/back_button.png',
                width: compact ? 58 : 68,
                height: compact ? 58 : 68,
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'LEVEL 3',
                  style: TextStyle(
                    color: const Color(0xFFFFC928),
                    fontSize: compact ? 25 : 31,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(
                          color: Color(0xFF5C2100),
                          blurRadius: 2,
                          offset: Offset(2, 2)),
                    ],
                  ),
                ),
                Text(
                  'LISTEN & FIND',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 22 : 28,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(
                          color: Color(0xFF174E9A),
                          blurRadius: 4,
                          offset: Offset(2, 2))
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 58 : 68),
        ],
      ),
    );
  }

  Widget _goalBanner(bool compact) {
    return Semantics(
      image: true,
      label: 'Listen to the story, then find the total.',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Image.asset(
          'assets/image/level_3/text_board.png',
          width: double.infinity,
          height: compact ? 66 : 82,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
        ),
      ),
    );
  }

  Widget _missionCard(ListeningMissionConfig config) {
    final completed =
        widget.progress.completedMissions.contains(config.missionId);
    return Semantics(
      button: true,
      label: config.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _open(config),
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                config.cardAsset,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
              if (completed)
                const Positioned(
                  top: 5,
                  right: 5,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Color(0xFF36B966),
                    child: Icon(Icons.check_rounded,
                        color: Colors.white, size: 21),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
