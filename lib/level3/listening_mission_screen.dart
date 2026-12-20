import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../game/learning_tracker.dart';
import '../game/unlock_manager.dart';
import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import 'animated_object_scene.dart';
import 'animated_road_scene.dart';
import 'level3_audio_service.dart';
import 'listening_mission_config.dart';
import 'listening_problem.dart';
import 'listening_problem_generator.dart';
import 'mission_scenario.dart';

class ListeningMissionScreen extends StatefulWidget {
  final ListeningMissionConfig config;
  final LearnerProgress progress;
  final StorageService storage;
  const ListeningMissionScreen(
      {super.key,
      required this.config,
      required this.progress,
      required this.storage});
  @override
  State<ListeningMissionScreen> createState() => _ListeningMissionScreenState();
}

class _ListeningMissionScreenState extends State<ListeningMissionScreen>
    with WidgetsBindingObserver {
  final _generator = ListeningProblemGenerator();
  final _audio = Level3AudioService();
  final _music = AudioPlayer();
  late ListeningProblem _problem;
  int _round = 1, _replay = 0, _speechToken = 0, _generation = 0;
  int? _wrong;
  bool _playing = false, _ready = false, _checking = false, _complete = false;
  bool _paused = false, _musicEnabled = true, _narrationEnabled = true;
  bool _musicAvailable = true, _allowExit = false;
  bool _musicBusy = false;
  Timer? _advance;
  String _feedback = 'Listen and watch the story.';
  String get _root => widget.config.assetRoot;
  MissionScenario get _scenario => widget.config.scenario(_round);
  bool get _canAnswer => !_paused && !_playing && !_checking && _ready;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _problem = _newProblem();
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
  }

  ListeningProblem _newProblem([ListeningProblem? previous]) =>
      _generator.create(
          round: _round,
          objectName: _scenario.name,
          storyPlace: widget.config.storyPlace,
          arrivalAction: _scenario.action,
          answerChoiceCount: 4,
          previous: previous);

  Future<void> _syncMusic() async {
    if (!_musicAvailable || _musicBusy) return;
    _musicBusy = true;
    try {
      if (_paused || !_musicEnabled || _complete) {
        await _music.pause();
        return;
      }
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(_playing ? 0.06 : 0.18);
      if (!mounted || _paused || !_musicEnabled || _complete || _allowExit) {
        return;
      }
      if (_music.state == PlayerState.paused && _music.source != null) {
        await _music.resume();
      } else if (_music.state != PlayerState.playing) {
        await _music.play(AssetSource('bg_music/level3_loop.wav'));
      }
    } catch (_) {
      if (mounted) setState(() => _musicAvailable = false);
    } finally {
      _musicBusy = false;
      if (mounted && (_paused || !_musicEnabled || _complete || _allowExit)) {
        try {
          await _music.pause();
        } catch (_) {}
      }
    }
  }

  Future<void> _listen() async {
    if (_paused || _checking || _complete) return;
    final token = ++_speechToken;
    await _audio.stop();
    if (!mounted || _paused || token != _speechToken) return;
    setState(() {
      _replay++;
      _ready = false;
      _playing = _narrationEnabled;
      _wrong = null;
      _feedback = 'Listen and watch the story.';
    });
    unawaited(_syncMusic());
    if (!mounted || _paused || token != _speechToken) return;
    final played =
        _narrationEnabled ? await _audio.speak(_problem.narration) : true;
    if (!mounted || token != _speechToken || _paused) return;
    setState(() {
      _playing = false;
      _feedback = played
          ? 'How many altogether?'
          : 'Read the story and watch the objects.';
    });
    unawaited(_syncMusic());
  }

  void _choose(int answer) {
    if (!_canAnswer) return;
    if (answer != _problem.answer) {
      setState(() {
        _wrong = answer;
        _feedback = 'Almost! Count both groups or replay the story.';
      });
      return;
    }
    setState(() {
      _checking = true;
      _wrong = null;
      _feedback = 'Great listening!';
    });
    _scheduleAdvance();
  }

  void _scheduleAdvance() {
    _advance?.cancel();
    _advance = Timer(const Duration(milliseconds: 900), _nextRound);
  }

  Future<void> _nextRound() async {
    if (!mounted || _paused) return;
    final generation = _generation;
    if (_round == 5) {
      final evidence =
          LearningTracker.evidenceFor(widget.progress, widget.config.missionId);
      evidence.understoodOralProblem = true;
      evidence.understoodPicture = true;
      evidence.identifiedQuantities = true;
      evidence.solvedCorrectly = true;
      if (widget.progress.completedMissions.add(widget.config.missionId)) {
        widget.progress.stars += 3;
      }
      widget.progress.earnedBadges.add('super_listener');
      UnlockManager.update(widget.progress);
      await widget.storage.saveProgress(widget.progress);
      if (!mounted || generation != _generation) return;
      setState(() {
        _complete = true;
        _checking = false;
      });
      await _syncMusic();
    } else {
      final previous = _problem;
      setState(() {
        _round++;
        _checking = false;
        _ready = false;
        _problem = _newProblem(previous);
      });
      await _listen();
    }
  }

  Future<void> _restart() async {
    _advance?.cancel();
    _speechToken++;
    _generation++;
    await _audio.stop();
    if (!mounted) return;
    setState(() {
      _round = 1;
      _checking = false;
      _complete = false;
      _paused = false;
      _playing = false;
      _wrong = null;
      _ready = false;
      _problem = _newProblem();
    });
    await _listen();
  }

  void _pause() {
    if (_paused || _allowExit) return;
    _speechToken++;
    _advance?.cancel();
    setState(() {
      _paused = true;
      _playing = false;
    });
    unawaited(_audio.stop());
    unawaited(_syncMusic());
  }

  void _resume() {
    setState(() => _paused = false);
    if (_checking) {
      _scheduleAdvance();
      unawaited(_syncMusic());
    } else if (!_complete) {
      _listen();
    }
  }

  Future<void> _exit({bool home = false}) async {
    _speechToken++;
    _advance?.cancel();
    await _audio.stop();
    try {
      await _music.stop();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _allowExit = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (home) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _advance?.cancel();
    _speechToken++;
    _audio.stop();
    _music.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _allowExit,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            if (_paused) {
              _resume();
            } else {
              _pause();
            }
          }
        },
        child: Scaffold(
            body: Stack(fit: StackFit.expand, children: [
          Image.asset(widget.config.backgroundAsset, fit: BoxFit.cover),
          SafeArea(child: _complete ? _completion() : _game()),
          if (_paused) _pauseMenu(),
        ])),
      );
  Widget _game() => LayoutBuilder(builder: (context, bounds) {
        final height = bounds.maxHeight < 500 ? 650.0 : bounds.maxHeight;
        final compact = height < 720;
        final content = SizedBox(
            height: height,
            child: Column(children: [
              SizedBox(
                  height: height * .13,
                  child: Row(children: [
                    _assetButton('Pause game', '${_root}back_button.png',
                        _pause, compact ? 54 : 66),
                    Expanded(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          Expanded(
                              child: widget.config.headerFile != null
                                  ? Image.asset(
                                      '$_root${widget.config.headerFile}',
                                      fit: BoxFit.contain,
                                      semanticLabel: widget.config.title)
                                  : Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 4),
                                      decoration: BoxDecoration(
                                          color: const Color(0xFFE78520),
                                          border: Border.all(
                                              color: const Color(0xFF783706),
                                              width: 3),
                                          borderRadius:
                                              BorderRadius.circular(24)),
                                      child: FittedBox(
                                          child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text(widget.config.title,
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.w900)))))),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                  5,
                                  (i) => Image.asset(
                                      'assets/image/level_3/car_mission/${i < _round - 1 || (_checking && i == _round - 1) ? 'star' : 'gray_star'}.png',
                                      width: compact ? 22 : 28,
                                      height: compact ? 22 : 28))),
                        ])),
                    Container(
                        width: compact ? 56 : 68,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            image: DecorationImage(
                                image: AssetImage('${_root}page_hud.png'),
                                fit: BoxFit.fill)),
                        child: Text('$_round/5',
                            style: const TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w900))),
                    const SizedBox(width: 8),
                  ])),
              SizedBox(
                  height: height * .18,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            width: compact ? 54 : 66,
                            child: Column(children: [
                              _roundButton(
                                  'Listen to story',
                                  Icons.volume_up_rounded,
                                  _playing ? null : _listen,
                                  compact),
                              const SizedBox(height: 5),
                              _roundButton('Replay scene', Icons.replay_rounded,
                                  _checking ? null : _listen, compact),
                            ])),
                        Expanded(
                            child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: EdgeInsets.all(compact ? 13 : 20),
                                decoration: BoxDecoration(
                                    image: DecorationImage(
                                        image: AssetImage(
                                            '${_root}text_hud_problem.png'),
                                        fit: BoxFit.fill)),
                                alignment: Alignment.center,
                                child: SingleChildScrollView(
                                    child: Text(_problem.narration,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: compact ? 15 : 19,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF46210C)))))),
                      ])),
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _scene())),
              Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .85),
                      borderRadius: BorderRadius.circular(16)),
                  child: Text(_feedback,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF46210C)))),
              SizedBox(height: height * .21, child: _answers()),
              const SizedBox(height: 10),
            ]));
        return bounds.maxHeight < 500
            ? SingleChildScrollView(child: content)
            : content;
      });
  Widget _scene() {
    void ready() {
      if (mounted && !_paused) setState(() => _ready = true);
    }

    return widget.config.missionId == 'l3_bus'
        ? AnimatedRoadScene(
            first: _problem.first,
            added: _problem.added,
            vehicleAsset: '$_root${_scenario.file}',
            replay: _replay,
            celebrating: _checking,
            paused: _paused,
            onReady: ready)
        : AnimatedObjectScene(
            first: _problem.first,
            added: _problem.added,
            replay: _replay,
            asset: '$_root${_scenario.file}',
            motion: _scenario.motion,
            paused: _paused,
            onReady: ready);
  }

  Widget _answers() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
          builder: (context, bounds) => GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: _problem.choices.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 8,
                    mainAxisExtent: (bounds.maxHeight - 8) / 2),
                itemBuilder: (context, i) {
                  final answer = _problem.choices[i];
                  final assetIndex = [1, 4, 2, 3][i];
                  return Semantics(
                      button: true,
                      label: 'Answer $answer',
                      enabled: _canAnswer,
                      child: AnimatedScale(
                          scale: _wrong == answer ? .94 : 1,
                          duration: const Duration(milliseconds: 180),
                          child: Opacity(
                              opacity: _canAnswer || _checking ? 1 : .65,
                              child: InkWell(
                                  onTap:
                                      _canAnswer ? () => _choose(answer) : null,
                                  borderRadius: BorderRadius.circular(40),
                                  child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: AssetImage(
                                                  '${_root}choice_$assetIndex.png'),
                                              fit: BoxFit.fill),
                                          border: _wrong == answer
                                              ? Border.all(
                                                  color: Colors.red, width: 3)
                                              : null,
                                          borderRadius:
                                              BorderRadius.circular(40)),
                                      child: Text('$answer',
                                          style: const TextStyle(
                                              fontSize: 30,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black)))))));
                },
              )));
  Widget _assetButton(
          String label, String asset, VoidCallback action, double size) =>
      Semantics(
          button: true,
          label: label,
          child: InkWell(
              onTap: action,
              child: Image.asset(asset,
                  width: size, height: size, excludeFromSemantics: true)));
  Widget _roundButton(
          String label, IconData icon, VoidCallback? action, bool compact) =>
      IconButton.filled(
          tooltip: label,
          onPressed: action,
          icon: Icon(icon),
          iconSize: compact ? 24 : 30,
          style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF078DEF),
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 2)));
  Widget _pauseMenu() => ColoredBox(
      color: Colors.black54,
      child: Center(
          child: SingleChildScrollView(
              child: Container(
        key: const ValueKey('pause_menu_hud'),
        width: 340,
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: const Color(0xFFFFEDB2),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFC46B19), width: 5),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 20)
            ]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('PAUSED',
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF542100))),
          SwitchListTile(
              title: const Text('Music'),
              subtitle: _musicAvailable
                  ? null
                  : const Text('Audio playback unavailable'),
              value: _musicEnabled,
              onChanged: _musicAvailable
                  ? (value) {
                      setState(() => _musicEnabled = value);
                    }
                  : null),
          SwitchListTile(
              title: const Text('Story voice'),
              value: _narrationEnabled,
              onChanged: (value) => setState(() => _narrationEnabled = value)),
          FilledButton.icon(
              key: const ValueKey('resume_button'),
              onPressed: _resume,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('RESUME')),
          FilledButton.icon(
              key: const ValueKey('restart_button'),
              onPressed: _restart,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('RESTART')),
          FilledButton.icon(
              key: const ValueKey('home_button'),
              onPressed: () => _exit(home: true),
              icon: const Icon(Icons.home_rounded),
              label: const Text('HOME')),
          TextButton(
              onPressed: () => _exit(), child: const Text('MISSION MENU')),
        ]),
      ))));
  Widget _completion() => Center(
      child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: const Color(0xFFFFEDB2),
              borderRadius: BorderRadius.circular(30)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.workspace_premium_rounded,
                size: 72, color: Colors.orange),
            const Text('Super Listener!',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            Text('${widget.config.title} complete'),
            FilledButton(onPressed: _restart, child: const Text('PLAY AGAIN')),
            TextButton(
                onPressed: () => _exit(),
                child: const Text('BACK TO LISTEN & FIND')),
          ])));
}
