import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/game_engine.dart';
import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import 'adventure_map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final storage = StorageService();
  final engine = GameEngine();

  LearnerProgress? progress;

  @override
  void initState() {
    super.initState();
    _preferLandscape();
    _load();
  }

  void _preferLandscape() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _load() async {
    final p = await storage.loadProgress();

    if (mounted) {
      setState(() {
        progress = p;
      });
    }
  }

  // ============================================================
  // START GAME
  // ============================================================

  void _startGame() {
    if (progress == null) return;

    SystemChrome.setPreferredOrientations(const []);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdventureMapScreen(
          progress: progress!,
          engine: engine,
          storage: storage,
        ),
      ),
    ).then((_) {
      if (!mounted) return;
      _preferLandscape();
      _load();
    });
  }

  // ============================================================
  // SETTINGS
  // ============================================================

  void _openSettings() {
    final learner = progress!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBFF),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 24),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings_rounded, color: Color(0xFF5869D8)),
                    SizedBox(width: 8),
                    Text('Settings',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE7EDFF), Color(0xFFFFF2C7)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _progressStat('⭐', '${learner.stars}', 'Stars'),
                      _progressStat(
                          '🗺️', '${learner.currentLevel}', 'Current level'),
                      _progressStat(
                          '🏅', '${learner.earnedBadges.length}', 'Badges'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _settingsTile(
                  icon: Icons.help_outline_rounded,
                  color: const Color(0xFF38A3A5),
                  title: 'How to Play',
                  subtitle: 'Learn about missions and unlocking levels',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showHowToPlay();
                  },
                ),
                _settingsTile(
                  icon: Icons.info_outline_rounded,
                  color: const Color(0xFF7C5CFC),
                  title: 'About ISLA KWENTO',
                  subtitle: 'A choose-your-adventure math game',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showAbout();
                  },
                ),
                _settingsTile(
                  icon: Icons.restart_alt_rounded,
                  color: const Color(0xFFE85D75),
                  title: 'Reset Progress',
                  subtitle: 'Start again from Level 1',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmResetProgress();
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('DONE'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _progressStat(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        Text(value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }

  void _showHowToPlay() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.explore_rounded, size: 42),
        title: const Text('How to Play'),
        content: const Text(
          '1. Choose any mission in your current level.\n\n'
          '2. Listen, see, build, solve, and explain the addition problem.\n\n'
          '3. Complete one mission to unlock the next level.\n\n'
          '4. Create your own story at Level 8 and reach Math Castle!',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('GOT IT'),
          ),
        ],
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'ISLA KWENTO',
      applicationVersion: '1.0.0',
      applicationIcon: const Text('🏝️', style: TextStyle(fontSize: 42)),
      children: const [
        Text(
            'An offline choose-your-adventure addition game for young learners.'),
      ],
    );
  }

  Future<void> _confirmResetProgress() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded,
            color: Color(0xFFE85D75), size: 44),
        title: const Text('Reset all progress?'),
        content: const Text(
          'Your levels, stars, badges, and completed missions will be removed. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('KEEP PROGRESS'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE85D75),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('RESET'),
          ),
        ],
      ),
    );

    if (shouldReset != true) return;
    await storage.clearProgress();
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Game progress has been reset.')),
    );
  }

  // ============================================================
  // EXIT
  // ============================================================

  void _exitGame() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Exit ISLA KWENTO?',
            style: TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'Are you sure you want to leave the game?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);

                // Works on Android/iOS.
                // On Web, browsers normally do not allow
                // an app to close its own tab.
                SystemNavigator.pop();
              },
              child: const Text('EXIT'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // IMAGE BUTTON
  // ============================================================

  Widget _menuButton({
    required String asset,
    required VoidCallback onPressed,
    double width = 330,
  }) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onPressed,
        child: SizedBox(
          width: width,
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HOME SCREEN
  // ============================================================

  Widget _menuHeader(double width) {
    return Image.asset(
      'assets/image/main_header_picture.png',
      width: width,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }

  Widget _menuActions(double width, double gap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _menuButton(
          asset: 'assets/image/start_button.png',
          width: width,
          onPressed: _startGame,
        ),
        SizedBox(height: gap),
        _menuButton(
          asset: 'assets/image/setting_button.png',
          width: width,
          onPressed: _openSettings,
        ),
        SizedBox(height: gap),
        _menuButton(
          asset: 'assets/image/exit_button.png',
          width: width,
          onPressed: _exitGame,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (progress == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/image/main_menu_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = constraints.maxWidth > constraints.maxHeight;
              if (isLandscape) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          _menuHeader(410),
                          const SizedBox(width: 36),
                          _menuActions(240, 12),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final screenWidth = constraints.maxWidth;
              return Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _menuHeader(
                            screenWidth < 500 ? screenWidth * 0.78 : 390),
                        const SizedBox(height: 45),
                        _menuActions(
                            screenWidth < 500 ? screenWidth * 0.68 : 330, 22),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
