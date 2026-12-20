import 'dart:math';

import 'package:flutter/material.dart';

import '../game/learning_tracker.dart';
import '../game/unlock_manager.dart';
import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import 'picture_game_config.dart';

class AdditionGameScreen extends StatefulWidget {
  final PictureGameConfig config;
  final LearnerProgress progress;
  final StorageService storage;

  const AdditionGameScreen({
    super.key,
    required this.config,
    required this.progress,
    required this.storage,
  });

  @override
  State<AdditionGameScreen> createState() => _AdditionGameScreenState();
}

class _AdditionGameScreenState extends State<AdditionGameScreen> {
  static const totalRounds = 5;
  final Random _random = Random();
  final List<String> _placedAssets = [];
  late int _startingCount;
  late int _addCount;
  late List<int> _answers;
  int _round = 1;
  int? _wrongAnswer;
  int _wrongAttempt = 0;
  String _feedback = '';
  bool _checkingAnswer = false;
  bool _complete = false;

  int get _answer => _startingCount + _addCount;
  bool get _readyToAnswer => _placedAssets.length == _addCount;

  @override
  void initState() {
    super.initState();
    _generateProblem();
  }

  void _generateProblem() {
    var nextStart = 1 + _random.nextInt(5);
    var nextAdd = 1 + _random.nextInt(5);
    while (nextStart + nextAdd > 10 ||
        (nextStart == _startingCountOrZero && nextAdd == _addCountOrZero)) {
      nextStart = 1 + _random.nextInt(5);
      nextAdd = 1 + _random.nextInt(5);
    }
    _startingCount = nextStart;
    _addCount = nextAdd;
    final answer = nextStart + nextAdd;
    final choices = <int>{answer};
    for (var distance = 1; choices.length < 4; distance++) {
      if (answer - distance > 0) choices.add(answer - distance);
      if (choices.length < 4 && answer + distance <= 10) {
        choices.add(answer + distance);
      }
    }
    _answers = choices.toList()..shuffle(_random);
    _placedAssets.clear();
    _wrongAnswer = null;
    _feedback = '';
    _checkingAnswer = false;
  }

  int get _startingCountOrZero {
    try {
      return _startingCount;
    } catch (_) {
      return 0;
    }
  }

  int get _addCountOrZero {
    try {
      return _addCount;
    } catch (_) {
      return 0;
    }
  }

  void _acceptItem(String asset) {
    if (_placedAssets.length >= _addCount) {
      setState(() => _feedback = 'Great! Now choose the answer.');
      return;
    }
    setState(() {
      _placedAssets.add(asset);
      _feedback = _readyToAnswer
          ? 'All added! Choose the correct answer.'
          : '${_placedAssets.length}/$_addCount added';
      final evidence =
          LearningTracker.evidenceFor(widget.progress, widget.config.missionId);
      evidence.understoodPicture = true;
      evidence.identifiedQuantities = true;
      if (_readyToAnswer) evidence.representedAddition = true;
    });
  }

  void _undo() {
    if (_placedAssets.isEmpty || _checkingAnswer) return;
    setState(() {
      _placedAssets.removeLast();
      _feedback = '${_placedAssets.length}/$_addCount added';
    });
  }

  Future<void> _checkAnswer(int selected) async {
    if (!_readyToAnswer || _checkingAnswer) return;
    if (selected != _answer) {
      setState(() {
        _wrongAnswer = selected;
        _wrongAttempt++;
        _feedback = 'Try again!';
      });
      return;
    }

    setState(() {
      _checkingAnswer = true;
      _wrongAnswer = null;
      _feedback = 'Great job! ⭐';
    });
    final evidence =
        LearningTracker.evidenceFor(widget.progress, widget.config.missionId);
    evidence.solvedCorrectly = true;
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;

    if (_round == totalRounds) {
      final firstCompletion =
          widget.progress.completedMissions.add(widget.config.missionId);
      widget.progress.earnedBadges.add('picture_solver');
      if (firstCompletion) widget.progress.stars += 3;
      UnlockManager.update(widget.progress);
      await widget.storage.saveProgress(widget.progress);
      if (!mounted) return;
      setState(() => _complete = true);
    } else {
      setState(() {
        _round++;
        _generateProblem();
      });
    }
  }

  void _playAgain() {
    setState(() {
      _round = 1;
      _complete = false;
      _generateProblem();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.config.backgroundAsset, fit: BoxFit.cover),
          SafeArea(
            child: _complete ? _completionPanel() : _gameLayout(),
          ),
        ],
      ),
    );
  }

  Widget _gameLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 700;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 14, 4),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(38),
                    child: Image.asset(
                      'assets/image/level_2/back_button.png',
                      width: compact ? 58 : 68,
                      height: compact ? 58 : 68,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.config.gameName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: compact ? 25 : 30,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF552200),
                        shadows: const [
                          Shadow(color: Colors.white, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                  _progressBadge(),
                ],
              ),
            ),
            _board(
              child: Text(
                'Add $_addCount ${widget.config.instructionObjectName}.',
                style: TextStyle(
                    fontSize: compact ? 19 : 22, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 5),
            _board(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$_startingCount + $_addCount = ?',
                      style: TextStyle(
                          fontSize: compact ? 21 : 25,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(width: 12),
                  Text('${_placedAssets.length}/$_addCount',
                      style: const TextStyle(
                          color: Color(0xFF5869D8),
                          fontWeight: FontWeight.w900)),
                  IconButton(
                    tooltip: 'Undo last item',
                    onPressed: _placedAssets.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                ],
              ),
            ),
            Expanded(child: _dropTarget()),
            SizedBox(height: compact ? 70 : 86, child: _draggableItems()),
            if (_feedback.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(_feedback,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            const SizedBox(height: 5),
            _answerButtons(compact),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  Widget _progressBadge() {
    return SizedBox(
      width: 76,
      height: 52,
      child: Stack(alignment: Alignment.center, children: [
        Positioned.fill(
            child: Image.asset('assets/image/level_2/page_board.png',
                fit: BoxFit.fill, excludeFromSemantics: true)),
        Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('$_round/$totalRounds',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF552200),
                    fontSize: 17,
                    fontWeight: FontWeight.w900))),
      ]),
    );
  }

  Widget _board({required Widget child}) {
    return SizedBox(
      height: 62,
      width: MediaQuery.sizeOf(context).width * 0.84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child:
                Image.asset('assets/image/level_2/board.png', fit: BoxFit.fill),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 0), child: child),
        ],
      ),
    );
  }

  Widget _dropTarget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => _placedAssets.length < _addCount,
        onAcceptWithDetails: (details) => _acceptItem(details.data),
        builder: (context, candidates, rejected) {
          return AnimatedScale(
            scale: candidates.isNotEmpty ? 1.04 : 1,
            duration: const Duration(milliseconds: 160),
            child: LayoutBuilder(
              builder: (context, size) {
                final objectSize = min(size.maxWidth, size.maxHeight) * 0.18;
                final allAssets = [
                  ...List.filled(
                      _startingCount, widget.config.draggableAssets.first),
                  ..._placedAssets,
                ];
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Image.asset(widget.config.targetAsset,
                          fit: BoxFit.contain),
                    ),
                    ...List.generate(allAssets.length, (index) {
                      final slot = widget.config.targetSlots[
                          index % widget.config.targetSlots.length];
                      return Align(
                        alignment: slot,
                        child: GestureDetector(
                          onTap: index >= _startingCount &&
                                  index == allAssets.length - 1
                              ? _undo
                              : null,
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey(
                                '${allAssets[index]}-$index-${_placedAssets.length}'),
                            tween: Tween(begin: 0.65, end: 1),
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.elasticOut,
                            builder: (context, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: Image.asset(allAssets[index],
                                width: objectSize,
                                height: objectSize,
                                fit: BoxFit.contain),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _draggableItems() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemCount: widget.config.draggableAssets.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final asset = widget.config.draggableAssets[index];
        final enabled = _placedAssets.length < _addCount;
        final image =
            Image.asset(asset, width: 66, height: 66, fit: BoxFit.contain);
        if (!enabled) return Opacity(opacity: 0.45, child: image);
        return Draggable<String>(
          data: asset,
          feedback: Material(
            color: Colors.transparent,
            child:
                Image.asset(asset, width: 82, height: 82, fit: BoxFit.contain),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: image),
          child: image,
        );
      },
    );
  }

  Widget _answerButtons(bool compact) {
    const colors = [
      Color(0xFF02B8F0),
      Color(0xFF46D910),
      Color(0xFFFFD600),
      Color(0xFFB62CED),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: List.generate(_answers.length, (index) {
          final answer = _answers[index];
          final wrong = _wrongAnswer == answer;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TweenAnimationBuilder<double>(
                key: ValueKey('$answer-${wrong ? _wrongAttempt : 0}'),
                tween: Tween(begin: wrong ? -1 : 0, end: 0),
                duration: const Duration(milliseconds: 380),
                builder: (context, value, child) => Transform.translate(
                  offset: Offset(sin(value * pi * 5) * 7, 0),
                  child: child,
                ),
                child: FilledButton(
                  onPressed: _readyToAnswer ? () => _checkAnswer(answer) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors[index],
                    disabledBackgroundColor:
                        colors[index].withValues(alpha: 0.42),
                    foregroundColor: Colors.white,
                    minimumSize: Size.fromHeight(compact ? 52 : 64),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                          color: wrong ? Colors.red : Colors.white, width: 3),
                    ),
                  ),
                  child: Text('$answer',
                      style: const TextStyle(
                          fontSize: 25, fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _completionPanel() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8DB),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFFFFB300), width: 4),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⭐ 🎉 ⭐', style: TextStyle(fontSize: 44)),
            const Text('Great Job!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
            Text('${widget.config.gameName} Complete',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _playAgain,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('PLAY AGAIN'),
            ),
            TextButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('BACK TO PICTURE WORLD'),
            ),
          ],
        ),
      ),
    );
  }
}
