import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/addition_round.dart';
import '../game/counting_problem.dart';
import '../game/group_comparison.dart';
import '../game/number_sequence.dart';
import '../game/session_difficulty.dart';
import '../game/session_progress.dart';
import '../level3/level3_audio_service.dart';

part 'session_tutorial.dart';
part 'addition_activity.dart';
part 'session_information.dart';

const _startupAssets = 'assets/image/startupscreenfolder';
const _menuAssets = 'assets/image/mainstartscreen';
const _selectionAssets = 'assets/image/selectionsessionscreen';
const _sessionAssets = 'assets/image/session1screen';
const _visualSessionAssets = 'assets/image/session2screen';
const _comparisonAssets = 'assets/image/session3screen';
const _orderAssets = 'assets/image/session4screen';
const _numberCardColors = ['blue', 'pink', 'cyan', 'yellow'];
const _blue = Color(0xFF1C49D1);
const _navy = Color(0xFF10265C);
const _cream = Color(0xFFFFF8E8);
const _shadow = Color(0x55071828);

enum _Screen { startup, menu, sessions, themes }

enum _Session { listen, count, compare }

enum _PauseAction { exit, resume }

enum _AnswerFeedback {
  correct('Correct', 'green', Color(0xFF15733C), Color(0xFFDDF4E6),
      Icons.check_circle_rounded),
  incorrect('Incorrect', 'red', Color(0xFFB51D32), Color(0xFFFCE1E4),
      Icons.cancel_rounded);

  const _AnswerFeedback(
      this.label, this.assetColor, this.color, this.fill, this.icon);

  final String label;
  final String assetColor;
  final Color color;
  final Color fill;
  final IconData icon;

  static _AnswerFeedback checked(bool correct) =>
      correct ? _AnswerFeedback.correct : _AnswerFeedback.incorrect;

  Widget marker({double size = 25, Color? foreground}) => ExcludeSemantics(
      child: Icon(icon, size: size, color: foreground ?? color));
}

class SessionGame extends StatefulWidget {
  const SessionGame({super.key});

  @override
  State<SessionGame> createState() => _SessionGameState();
}

class _SessionGameState extends State<SessionGame> {
  static const _nameKey = 'isla_kwento_player_name';
  static const _narrationKey = 'isla_kwento_narration';
  static const _difficultyKey = 'isla_kwento_default_difficulty';
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();
  SharedPreferences? _prefs;
  _Screen _screen = _Screen.startup;
  int _sessionNumber = 1;
  int _themePage = 0;
  SessionDifficulty _difficulty = SessionDifficulty.medium;
  SessionDifficulty _defaultDifficulty = SessionDifficulty.medium;
  bool _narration = true;
  bool _openingSession = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      final savedName = prefs.getString(_nameKey) ?? '';
      if (prefs.getString(SessionProgress.legacyLearnerKey) == null &&
          savedName.trim().isNotEmpty) {
        unawaited(prefs.setString(SessionProgress.legacyLearnerKey,
            SessionProgress.idFor(savedName)));
      }
      final savedDifficulty = prefs.getString(_difficultyKey);
      setState(() {
        _prefs = prefs;
        _name.text = savedName;
        _narration = prefs.getBool(_narrationKey) ?? true;
        _defaultDifficulty = SessionDifficulty.values
                .where((difficulty) => difficulty.name == savedDifficulty)
                .firstOrNull ??
            SessionDifficulty.medium;
        _difficulty = _defaultDifficulty;
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _show(_Screen screen) {
    FocusScope.of(context).unfocus();
    setState(() => _screen = screen);
  }

  void _back() {
    switch (_screen) {
      case _Screen.startup:
        return;
      case _Screen.menu:
        _show(_Screen.startup);
      case _Screen.sessions:
        _show(_Screen.menu);
      case _Screen.themes:
        _show(_Screen.sessions);
    }
  }

  void _start() {
    if (_prefs == null || _form.currentState?.validate() != true) return;
    _prefs!.setString(_nameKey, _name.text.trim());
    _difficulty = _defaultDifficulty;
    _show(_Screen.menu);
  }

  SessionProgress get _learner => SessionProgress(_prefs!, _name.text);

  bool _completed(CountingTheme theme) =>
      _learner.themeCompleted(_sessionNumber, theme, _difficulty);

  Future<void> _openSession([CountingTheme? theme]) async {
    if (_openingSession) return;
    final session = _sessionNumber;
    final difficulty = _difficulty;
    final learner = _learner;
    if (!learner.sessionUnlocked(session)) return;
    if (theme != null && !learner.themeUnlocked(session, theme, difficulty)) {
      final previous = CountingTheme.values.take(theme.index).firstWhere(
          (earlier) => !learner.themeCompleted(session, earlier, difficulty));
      await _showLockMessage(context, '${theme.title} is locked',
          'Finish ${previous.title} on ${difficulty.label} to keep unlocking themes.');
      return;
    }
    _openingSession = true;
    final prefs = _prefs!;
    final tutorialKey = 'isla_kwento_tutorial_${session}_${learner.learnerId}';
    try {
      if (theme == null || prefs.getBool(tutorialKey) != true) {
        final learned = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _SessionTutorial(
            session: session,
            theme: theme ?? CountingTheme.house,
            narration: _narration,
            startingGame: theme != null,
          ),
        );
        if (learned != true) return;
        await prefs.setBool(tutorialKey, true);
      }
      if (!mounted || theme == null) return;

      Future<bool>? saved;
      await _playActivity(session, theme, difficulty, () {
        saved = learner.completeTheme(session, theme, difficulty);
      });
      await saved;
      if (mounted) setState(() {});
    } finally {
      _openingSession = false;
    }
  }

  Future<void> _openAssessment() async {
    if (_openingSession) return;
    final session = _sessionNumber;
    final difficulty = _difficulty;
    final learner = _learner;
    if (!learner.assessmentUnlocked(session, difficulty)) {
      await _showLockMessage(context, 'Assessment is locked',
          'Finish all four themes on ${difficulty.label} to unlock this assessment.');
      return;
    }
    _openingSession = true;
    try {
      const themes = CountingTheme.values;
      final theme = themes[Random().nextInt(themes.length)];
      final start =
          await _confirmAssessment(context, session, theme, difficulty);
      if (start != true || !mounted) return;
      final attempt = AssessmentAttempt();
      var finished = false;
      await _playActivity(session, theme, difficulty, () => finished = true,
          assessment: attempt);
      if (!mounted || !finished) return;
      if (attempt.passed) {
        await learner.passAssessment(session, difficulty);
        if (!mounted) return;
        setState(() {});
      }
      await _showAssessmentResult(context, session, theme, difficulty, attempt);
    } finally {
      _openingSession = false;
    }
  }

  Future<void> _playActivity(int session, CountingTheme theme,
          SessionDifficulty difficulty, VoidCallback complete,
          {AssessmentAttempt? assessment}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => switch (session) {
            >= 5 => _AdditionActivity(
                session: session,
                theme: theme,
                difficulty: difficulty,
                narration: _narration,
                onNarrationChanged: _setNarration,
                onCompleted: complete,
                assessment: assessment,
              ),
            4 => _OrderActivity(
                theme: theme,
                difficulty: difficulty,
                narration: _narration,
                onNarrationChanged: _setNarration,
                onCompleted: complete,
                assessment: assessment,
              ),
            _ => _CountingActivity(
                session: _Session.values[session - 1],
                theme: theme,
                difficulty: difficulty,
                narration: _narration,
                onNarrationChanged: _setNarration,
                onCompleted: complete,
                assessment: assessment,
              ),
          },
        ),
      );

  void _setNarration(bool enabled) {
    setState(() => _narration = enabled);
    _prefs!.setBool(_narrationKey, enabled);
  }

  void _settings() => _showGameSettings(
        context,
        narration: _narration,
        onChanged: _setNarration,
        learner: _name.text.trim(),
        defaultDifficulty: _defaultDifficulty,
        onDifficultyChanged: (difficulty) {
          setState(() => _defaultDifficulty = _difficulty = difficulty);
          unawaited(_prefs!.setString(_difficultyKey, difficulty.name));
        },
        onChangeName: () => _show(_Screen.startup),
      );

  void _exit() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Isla Kwento?'),
        actions: [
          _dialogButton('CANCEL', () => Navigator.of(context).pop()),
          _dialogButton(
            'EXIT',
            () {
              Navigator.of(context).pop();
              _show(_Screen.startup);
              SystemNavigator.pop();
            },
          ),
        ],
      ),
    );
  }

  void _progress() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            '${_name.text.trim()}’s Session $_sessionNumber · ${_difficulty.label}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final theme in CountingTheme.values)
              ListTile(
                dense: true,
                leading: Icon(_completed(theme)
                    ? Icons.check_circle
                    : _learner.themeUnlocked(_sessionNumber, theme, _difficulty)
                        ? Icons.radio_button_unchecked
                        : Icons.lock_outline_rounded),
                title: Text(theme.title),
              ),
            ListTile(
              dense: true,
              leading:
                  Icon(_learner.assessmentPassed(_sessionNumber, _difficulty)
                      ? Icons.emoji_events_rounded
                      : _learner.assessmentUnlocked(_sessionNumber, _difficulty)
                          ? Icons.assignment_outlined
                          : Icons.lock_outline_rounded),
              title: Text(_learner.assessmentPassed(_sessionNumber, _difficulty)
                  ? 'Assessment passed'
                  : 'Assessment'),
            ),
          ],
        ),
        scrollable: true,
        actions: [
          _dialogButton('DONE', () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _screen == _Screen.startup,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: switch (_screen) {
        _Screen.startup => _startup(),
        _Screen.menu => _mainMenu(),
        _Screen.sessions => _SessionPicker(
            onBack: _back,
            isUnlocked: _learner.sessionUnlocked,
            onPlay: (session) {
              if (!_learner.sessionUnlocked(session)) return;
              _sessionNumber = session;
              _themePage = 0;
              _show(_Screen.themes);
            },
          ),
        _Screen.themes => _themes(),
      },
    );
  }

  Widget _startup() => _Slide(
        background: '$_startupAssets/island_background.png',
        children: [
          _at(454, 40, 372, 212,
              _image('$_startupAssets/isla_kwento_logo.png')),
          _at(
            372,
            304,
            536,
            96,
            Form(
              key: _form,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                        color: _shadow, offset: Offset(0, 5), blurRadius: 12),
                  ],
                ),
                child: TextFormField(
                  controller: _name,
                  enabled: _prefs != null,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800, color: _navy),
                  decoration: InputDecoration(
                    hintText: 'ENTER YOUR NAME',
                    filled: true,
                    fillColor: _cream,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    errorStyle: const TextStyle(
                      color: _navy,
                      backgroundColor: _cream,
                      fontSize: 17,
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name to start.'
                      : null,
                  onFieldSubmitted: (_) => _start(),
                ),
              ),
            ),
          ),
          _at(450, 482, 380, 88,
              _button('START', _prefs == null ? null : _start)),
          _at(
              340,
              635,
              600,
              48,
              const Center(
                child: Text(
                  'Isla Kwento 2.0  •  BEED Application',
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800, color: _navy),
                ),
              )),
        ],
      );

  Widget _mainMenu() => _Slide(
        background: '$_menuAssets/island_background.png',
        children: [
          _at(340, 64, 600, 330, _image('$_menuAssets/isla_kwento_logo.png')),
          _at(
              560,
              404,
              160,
              55,
              const Center(
                child: Text('V2.0',
                    style: TextStyle(
                        color: _navy,
                        fontSize: 38,
                        fontWeight: FontWeight.w900)),
              )),
          _at(101, 493, 334, 135, _button('SETTING', _settings)),
          _at(
              482,
              642,
              316,
              62,
              _button('ABOUT THE GAME', () => _showGameAbout(context),
                  fontSize: 27)),
          _at(
              473,
              493,
              334,
              135,
              _button('PLAY', () => _show(_Screen.sessions),
                  color: const Color(0xFF00A64D),
                  shadow: const Color(0xFF07522B))),
          _at(
              845,
              493,
              334,
              135,
              _button('EXIT', _exit,
                  color: const Color(0xFFA0174E),
                  shadow: const Color(0xFF5D1431))),
        ],
      );

  Widget _themes() {
    final themes = CountingTheme.values.skip(_themePage * 2).take(2).toList();
    final assessmentReady =
        _learner.assessmentUnlocked(_sessionNumber, _difficulty);
    final assessmentPassed =
        _learner.assessmentPassed(_sessionNumber, _difficulty);
    final finishedThemes = CountingTheme.values.where(_completed).length;
    return _Slide(
      background: '$_sessionAssets/island_background.png',
      children: [
        _at(40, 28, 154, 70, _button('BACK', _back)),
        _at(
            40,
            108,
            245,
            70,
            _button('ASSESSMENT', _openAssessment,
                fontSize: 27,
                color: assessmentReady ? const Color(0xFF14663C) : _navy,
                semanticLabel:
                    assessmentReady ? 'Assessment' : 'Assessment locked')),
        _at(
            40,
            182,
            245,
            47,
            _label(
                assessmentPassed
                    ? 'Assessment passed'
                    : '$finishedThemes of ${CountingTheme.values.length} themes finished',
                fontSize: 21)),
        _at(517, 8, 246, 139, _image('$_sessionAssets/isla_kwento_logo.png')),
        _at(382, 151, 516, 85, _label('PICK YOUR THEME TO LEARN')),
        _at(
            1115,
            14,
            120,
            96,
            _imageButton(
              'Learn how to play',
              '$_sessionAssets/theme_selection/blue_book.png',
              () => _openSession(),
            )),
        _at(
            1024,
            32,
            75,
            62,
            _button('Session progress', _progress,
                icon: Icons.emoji_events_rounded, fontSize: 30, depth: 6)),
        _at(
          246,
          245,
          788,
          58,
          Semantics(
            label: 'Difficulty',
            explicitChildNodes: true,
            child: Row(
              children: [
                for (final difficulty in SessionDifficulty.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Semantics(
                        selected: _difficulty == difficulty,
                        child: _button(
                          difficulty.label,
                          () => setState(() => _difficulty = difficulty),
                          color: _difficulty == difficulty
                              ? const Color(0xFF14663C)
                              : _blue,
                          fontSize: 29,
                          depth: 6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        for (var i = 0; i < themes.length; i++)
          _at(
              132 + i * 566,
              312,
              450,
              339,
              _artCard(
                label: _learner.themeUnlocked(
                        _sessionNumber, themes[i], _difficulty)
                    ? themes[i].title
                    : '${themes[i].title} locked',
                artwork: _image(
                  '$_sessionAssets/theme_selection/${themes[i].folder}.png',
                ),
                onTap: () => _openSession(themes[i]),
                caption: themes[i].title,
                completed: _completed(themes[i]),
                locked: !_learner.themeUnlocked(
                    _sessionNumber, themes[i], _difficulty),
              )),
        if (_themePage > 0)
          _at(
              35,
              420,
              76,
              78,
              _button('‹', () => setState(() => _themePage--),
                  semanticLabel: 'Previous themes')),
        if (_themePage == 0)
          _at(
              1169,
              420,
              76,
              78,
              _button('›', () => setState(() => _themePage++),
                  semanticLabel: 'More themes')),
        _at(
            580,
            662,
            120,
            34,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _PageDot(active: _themePage == 0),
                _PageDot(active: _themePage == 1)
              ],
            )),
      ],
    );
  }
}

class _SessionPicker extends StatefulWidget {
  const _SessionPicker({
    required this.onBack,
    required this.onPlay,
    required this.isUnlocked,
  });

  final VoidCallback onBack;
  final ValueChanged<int> onPlay;
  final bool Function(int) isUnlocked;

  @override
  State<_SessionPicker> createState() => _SessionPickerState();
}

class _SessionPickerState extends State<_SessionPicker> {
  static const _artwork = [
    'session_01_listen_and_count',
    'session_02_count_mangoes',
    'session_03_compare_coconuts',
    'session_04_order_numbers',
    'missing_number',
    'fruit_basket',
    'counting_frame',
    'island_story',
  ];
  static const _cardsPerPage = 3;
  static const _pageCount = 3;

  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _openSession(int session) {
    if (widget.isUnlocked(session)) {
      widget.onPlay(session);
      return;
    }

    unawaited(_showLockMessage(context, 'Session $session is locked',
        'Pass the Session ${session - 1} assessment to unlock this session.'));
  }

  void _goToPage(int page) {
    if (page < 0 || page >= _pageCount || !_pages.hasClients) return;
    unawaited(_pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    ));
  }

  void _scrollPages(PointerSignalEvent event) {
    if (event is! PointerScrollEvent ||
        event.scrollDelta.dy.abs() <= event.scrollDelta.dx.abs()) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (!_pages.hasClients || _pages.position.isScrollingNotifier.value) {
        return;
      }
      _goToPage(_page + (event.scrollDelta.dy > 0 ? 1 : -1));
    });
  }

  @override
  Widget build(BuildContext context) {
    return _Slide(
      background: '$_selectionAssets/island_background.png',
      children: [
        _at(37, 34, 156, 74, _button('BACK', widget.onBack, fontSize: 25)),
        _at(436, 27, 408, 227,
            _image('$_selectionAssets/isla_kwento_logo.png')),
        _at(
          0,
          245,
          1280,
          406,
          Listener(
            onPointerSignal: _scrollPages,
            child: PageView.builder(
              key: const ValueKey('session_pages'),
              controller: _pages,
              itemCount: _pageCount,
              onPageChanged: (page) => setState(() => _page = page),
              scrollBehavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.stylus,
                  PointerDeviceKind.trackpad
                },
              ),
              itemBuilder: (context, page) {
                final first = page * _cardsPerPage;
                final artwork =
                    _artwork.skip(first).take(_cardsPerPage).toList();
                // Keep incomplete pages centered at the same card spacing.
                final left = (1280 - (356 + (artwork.length - 1) * 424)) / 2;
                return Stack(
                  children: [
                    for (var index = 0; index < artwork.length; index++)
                      _at(
                        left + index * 424,
                        12,
                        356,
                        385,
                        _sessionCard(
                          number: first + index + 1,
                          artwork: '$_selectionAssets/${artwork[index]}.png',
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        _at(
            567,
            655,
            162,
            48,
            Row(
              children: [
                for (var page = 0; page < _pageCount; page++)
                  Expanded(
                      child: Semantics(
                    label: 'Session page ${page + 1} of $_pageCount',
                    selected: _page == page,
                    button: true,
                    child: Material(
                      color: Colors.transparent,
                      child: _MotionInkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _goToPage(page),
                        child: Center(child: _PageDot(active: _page == page)),
                      ),
                    ),
                  )),
              ],
            )),
      ],
    );
  }

  Widget _sessionCard({required int number, required String artwork}) {
    final locked = !widget.isUnlocked(number);
    final artworkSize =
        number == 1 ? const Size(294, 310) : const Size(316, 338);
    return Semantics(
      label: locked ? 'Session $number locked' : 'Session $number',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: _MotionInkWell(
          onTap: () => _openSession(number),
          child: Stack(
            children: [
              _at(
                  0,
                  48,
                  356,
                  317,
                  _frame(
                    radius: 54,
                    inset: 12,
                    depth: 22,
                    child: OverflowBox(
                      minWidth: artworkSize.width,
                      maxWidth: artworkSize.width,
                      minHeight: artworkSize.height,
                      maxHeight: artworkSize.height,
                      child: _Picture(
                        provider: AssetImage(artwork),
                        fit: BoxFit.fill,
                        whiteBackground: true,
                      ),
                    ),
                  )),
              if (locked) _at(34, 83, 287, 247, const _LockBadge()),
              _at(
                  129,
                  0,
                  98,
                  86,
                  ExcludeSemantics(
                    child: _label('$number',
                        fontSize: 43,
                        numeral: true,
                        radius: 15,
                        depth: 10,
                        showBorder: false),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountingActivity extends StatefulWidget {
  const _CountingActivity({
    required this.session,
    required this.theme,
    required this.difficulty,
    required this.narration,
    required this.onNarrationChanged,
    required this.onCompleted,
    this.assessment,
  });

  final _Session session;
  final CountingTheme theme;
  final SessionDifficulty difficulty;
  final bool narration;
  final ValueChanged<bool> onNarrationChanged;
  final VoidCallback onCompleted;
  final AssessmentAttempt? assessment;

  @override
  State<_CountingActivity> createState() => _CountingActivityState();
}

const _guideFrames = [
  'guide_neutral',
  'guide_pursed_lips',
  'guide_surprised',
  'guide_pursed_lips',
  'guide_open_smile',
  'guide_smiling',
];

ImageProvider _guideImage(String frame) => ResizeImage(
      AssetImage('$_sessionAssets/guide/$frame.png'),
      width: 640,
    );

void _precacheGuide(BuildContext context) {
  for (final frame in _guideFrames.toSet()) {
    unawaited(precacheImage(_guideImage(frame), context));
  }
}

Widget _animatedGuide(AnimationController talk, String restingFrame) =>
    IgnorePointer(
      child: AnimatedBuilder(
        animation: talk,
        builder: (context, _) {
          final index = (talk.value * _guideFrames.length).floor();
          final frame = talk.isAnimating
              ? _guideFrames[index % _guideFrames.length]
              : restingFrame;
          return _Picture(provider: _guideImage(frame), gaplessPlayback: true);
        },
      ),
    );

class _CountingActivityState extends State<_CountingActivity>
    with SingleTickerProviderStateMixin {
  final _audio = Level3AudioService();
  late final AnimationController _talk;
  late final _problems = CountingProblem.generateSet(widget.theme, Random(),
      difficulty: widget.difficulty);
  late final _comparisons = GroupComparison.generateSet(widget.theme, Random(),
      difficulty: widget.difficulty);
  int _speechRequest = 0;
  int _round = 0;
  int? _choice;
  bool _speaking = false;
  bool _paused = false;
  late bool _narration = widget.narration;
  bool _showTranscript = false;
  bool _showObjects = false;

  CountingProblem get _problem => _problems[_round];
  GroupComparison get _comparison => _comparisons[_round];
  String get _themeAssets => '$_sessionAssets/${widget.theme.folder}';
  bool get _isComparison => widget.session == _Session.compare;
  int get _roundCount => _isComparison ? _comparisons.length : _problems.length;
  bool get _correct =>
      _choice == (_isComparison ? _comparison.answer.value : _problem.answer);
  _AnswerFeedback? _answerFeedback(int option) =>
      _choice == option ? _AnswerFeedback.checked(_correct) : null;
  bool get _finished => _correct && _round == _roundCount - 1;
  String get _comparisonQuestion =>
      'Which symbol belongs between ${_comparison.left.count} and ${_comparison.right.count}?';

  @override
  void initState() {
    super.initState();
    _talk = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 115 * _guideFrames.length),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheGuide(context);
      if (_narration && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(_listen());
      }
    });
  }

  @override
  void dispose() {
    _speechRequest++;
    _talk.dispose();
    if (_speaking) unawaited(_audio.stop());
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_narration) {
      setState(() => _showTranscript = true);
      return;
    }
    final request = ++_speechRequest;
    _talk.reset();
    setState(() => _speaking = true);
    final played = await _audio.speak(
      switch (widget.session) {
        _Session.listen => _problem.prompt,
        _Session.count => _problem.question,
        _Session.compare => _comparisonQuestion,
      },
      onStart: () {
        if (mounted && request == _speechRequest) _talk.repeat();
      },
    );
    if (!mounted || request != _speechRequest) return;
    _talk.stop();
    setState(() {
      _speaking = false;
      if (!played) _showTranscript = true;
    });
  }

  void _stopNarration() {
    _speechRequest++;
    _talk.stop();
    unawaited(_audio.stop());
    if (_speaking) setState(() => _speaking = false);
  }

  void _next() {
    if (!_correct) return;
    if (_finished) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _round++;
      _choice = null;
      _showTranscript = false;
      _showObjects = false;
    });
    if (_narration) unawaited(_listen());
  }

  void _answer(int choice) {
    if (_correct) return;
    setState(() => _choice = choice);
    widget.assessment?.record(_round, _correct);
    if (_finished) widget.onCompleted();
  }

  Future<void> _pause() async {
    _stopNarration();
    setState(() => _paused = true);
    final action = await _showPauseHud(
      context,
      narration: () => _narration,
      onNarrationChanged: (enabled) {
        setState(() => _narration = enabled);
        widget.onNarrationChanged(enabled);
      },
    );
    if (!mounted) return;
    if (action == _PauseAction.exit) {
      Navigator.of(context).pop();
    } else {
      setState(() => _paused = false);
    }
  }

  Widget _guide() {
    final restingFrame = _correct
        ? (_finished ? 'guide_open_smile' : 'guide_smiling')
        : _choice != null
            ? 'guide_surprised'
            : 'guide_neutral';
    return _animatedGuide(_talk, restingFrame);
  }

  @override
  Widget build(BuildContext context) {
    final status = _finished
        ? 'Great job! You finished ${widget.theme.title}.'
        : _correct
            ? (_isComparison
                ? 'That’s right! ${_comparison.left.count} ${_comparison.answer.symbol} ${_comparison.right.count}.'
                : 'That’s right! You found ${_problem.answer}.')
            : _choice != null
                ? (_isComparison
                    ? 'Try again. Compare the left group with the right group.'
                    : 'Try again. Listen or count the objects.')
                : 'Round ${_round + 1} of $_roundCount';

    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _stopNarration();
      },
      child: _Slide(
        background: '$_themeAssets/background.png',
        children: [
          _at(15, 14, 205, 135,
              _image('$_sessionAssets/grade_1_counting_logo.png')),
          if (widget.assessment != null)
            _at(17, 153, 203, 38, _label('ASSESSMENT', fontSize: 21, depth: 3)),
          _at(1041, 26, 107, 50, _label(widget.difficulty.label, fontSize: 22)),
          ...switch (widget.session) {
            _Session.listen => _listenLayout(status),
            _Session.count => _visualLayout(status),
            _Session.compare => _comparisonLayout(status),
          },
        ],
      ),
    );
  }

  List<Widget> _listenLayout(String status) {
    final expandedPrompt = _showObjects || _showTranscript || !_narration;
    return [
      _at(300, 0, 728, 224,
          _image('$_sessionAssets/listen_and_find_the_number_title.png')),
      _at(1168, 25, 82, 72,
          _button('Pause', _pause, icon: Icons.pause_rounded)),
      _at(386, expandedPrompt ? 238 : 268, 853, expandedPrompt ? 153 : 116,
          _promptPanel()),
      for (final (i, answer) in _problem.choices.indexed)
        _at(
          386 + 217.0 * i,
          399,
          221,
          242,
          _visualAnswer(answer, _numberCardColors[i]),
        ),
      _at(-76, 181, 578, 570, _guide()),
      _at(420, 649, _correct ? 575 : 817, 54,
          Semantics(liveRegion: true, child: _label(status, fontSize: 24))),
      if (_correct)
        _at(1022, 644, 215, 63, _button(_finished ? 'DONE' : 'NEXT', _next)),
    ];
  }

  List<Widget> _visualLayout(String status) {
    return [
      _at(350, 1, 560, 187,
          _image('$_visualSessionAssets/count_the_objects_title.png')),
      _at(1152, 33, 88, 75,
          _button('Pause', _pause, icon: Icons.pause_rounded)),
      _at(265, 187, 722, 40, _visualQuestion()),
      _at(
          245,
          232,
          762,
          288,
          Stack(
            fit: StackFit.expand,
            children: [
              _image('$_visualSessionAssets/object_hud.png',
                  fit: BoxFit.fill, shadow: false),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 25, 32, 38),
                child: _CountingScene(
                  key: ValueKey(_round),
                  groups: _problem.groups,
                  spriteAssets: _themeAssets,
                  paused: _paused,
                  joinGroups: true,
                ),
              ),
            ],
          )),
      _at(
          1010,
          202,
          261,
          290,
          _visualInstructions(
            'Count the ${_problem.target.plural}. Choose the matching number.',
            status,
          )),
      for (final (index, answer) in _problem.choices.indexed)
        _at(240 + 199.0 * index, 528, 202, 171,
            _visualAnswer(answer, _numberCardColors[index])),
      _at(-171, 187, 553, 553, _guide()),
      _at(248, 159, 90, 87, _speaker()),
    ];
  }

  List<Widget> _comparisonLayout(String status) {
    final selected = ComparisonRelation.values
        .where((relation) => relation.value == _choice)
        .firstOrNull;
    return [
      _at(225, 4, 799, 137,
          _image('$_comparisonAssets/compare_the_groups.png')),
      _at(1152, 33, 88, 75,
          _button('Pause', _pause, icon: Icons.pause_rounded)),
      _at(181, 195, 391, 335, _comparisonGroup(_comparison.left)),
      _at(620, 195, 391, 335, _comparisonGroup(_comparison.right)),
      _at(
          300,
          154,
          142,
          123,
          _comparisonBadge(
            color: 'pink',
            value: '${_comparison.left.count}',
            label:
                'Left group: ${_comparison.left.count} ${_comparison.left.object.plural}',
          )),
      _at(
          744,
          151,
          142,
          123,
          _comparisonBadge(
            color: 'red',
            value: '${_comparison.right.count}',
            label:
                'Right group: ${_comparison.right.count} ${_comparison.right.object.plural}',
          )),
      _at(
          500,
          286,
          166,
          144,
          _comparisonBadge(
            color: selected == null
                ? 'cyan'
                : _answerFeedback(selected.value)!.assetColor,
            value: selected?.symbol ?? '?',
            label:
                selected == null ? 'Choose a comparison sign' : selected.label,
          )),
      _at(
          1009,
          258,
          262,
          290,
          _visualInstructions(
            'Compare the left group with the right group. Choose the sign that belongs between them.',
            status,
          )),
      _at(
          298,
          524,
          608,
          60,
          _frame(
            radius: 30,
            inset: 4,
            depth: 0,
            child: Row(
              children: [
                SizedBox(
                    width: 58,
                    child: _imageButton(
                      'Listen',
                      '$_comparisonAssets/speaker.png',
                      _listen,
                    )),
                Expanded(
                    child: Center(
                        child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(_comparisonQuestion,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      )),
                ))),
                const SizedBox(width: 14),
              ],
            ),
          )),
      for (final (index, relation) in ComparisonRelation.values.indexed)
        _at(345 + 177.0 * index, 584, 172, 132, _comparisonButton(relation)),
      _at(-237, 191, 553, 553, _guide()),
    ];
  }

  Widget _comparisonGroup(CountingGroup group) => Stack(
        fit: StackFit.expand,
        children: [
          _image('$_comparisonAssets/group_hud.png',
              fit: BoxFit.fill, shadow: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 67, 25, 25),
            child: _CountingScene(
              key: ValueKey(_round),
              groups: [group],
              spriteAssets: _comparisonAssets,
              paused: _paused,
              joinGroups: group.count > 9,
            ),
          ),
        ],
      );

  Widget _comparisonBadge({
    required String color,
    required String value,
    required String label,
  }) =>
      Semantics(
        label: label,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _image('$_visualSessionAssets/number_$color.png',
                fit: BoxFit.fill, shadow: false),
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 19, 25, 23),
              child: _answerNumber(value),
            ),
          ],
        ),
      );

  Widget _comparisonButton(ComparisonRelation relation) {
    final feedback = _answerFeedback(relation.value);
    return Semantics(
      label: relation.label,
      hint: feedback?.label,
      button: true,
      enabled: !_correct,
      child: Material(
        color: Colors.transparent,
        child: _MotionInkWell(
          onTap: _correct ? null : () => _answer(relation.value),
          child: feedback == null
              ? _image('$_comparisonAssets/${relation.name}.png',
                  fit: BoxFit.fill, shadow: false)
              : _answerCard(relation.symbol, feedback.assetColor, feedback),
        ),
      ),
    );
  }

  Widget _visualInstructions(String instruction, String status) => _frame(
        radius: 45,
        inset: 5,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_correct) ...[
                    Text(
                      instruction,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Semantics(
                    liveRegion: true,
                    child: Text(status,
                        style: const TextStyle(color: _navy, fontSize: 20)),
                  ),
                  if (_correct) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 55,
                      child: _button(_finished ? 'DONE' : 'NEXT', _next,
                          fontSize: 29),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  Widget _visualAnswer(int answer, String color) {
    final feedback = _answerFeedback(answer);
    return Semantics(
      label: 'Answer $answer',
      hint: feedback?.label,
      button: true,
      enabled: !_correct,
      child: Material(
        color: Colors.transparent,
        child: _MotionInkWell(
          onTap: _correct ? null : () => _answer(answer),
          borderRadius: BorderRadius.circular(24),
          child:
              _answerCard('$answer', feedback?.assetColor ?? color, feedback),
        ),
      ),
    );
  }

  Widget _answerCard(String value, String color, _AnswerFeedback? feedback) =>
      Stack(
        fit: StackFit.expand,
        children: [
          _image('$_visualSessionAssets/number_$color.png',
              fit: BoxFit.fill, shadow: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 15, 22, 28),
            child: _answerNumber(value),
          ),
          if (feedback != null)
            Positioned(top: 16, right: 19, child: feedback.marker()),
        ],
      );

  Widget _answerNumber(String number) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ExcludeSemantics(
            child: _BeveledNumber(number, size: 110),
          ),
        ),
      );

  Widget _speaker() => _imageButton(
        'Listen',
        '$_sessionAssets/listen_and_find/speaker.png',
        _listen,
      );

  Widget _visualQuestion() => _frame(
        radius: 21,
        inset: 3,
        depth: 2,
        child: Padding(
          padding: const EdgeInsets.only(left: 62, right: 12),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _problem.question,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _promptPanel() {
    final controls = Row(
      children: [
        SizedBox(width: 112, child: _speaker()),
        Expanded(
          child: _showObjects
              ? _CountingScene(
                  groups: _problem.groups,
                  spriteAssets: _themeAssets,
                  paused: _paused,
                  hintTarget: _problem.target,
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Text(
                        _showTranscript || !_narration
                            ? _problem.prompt
                            : (_speaking
                                ? 'Listen carefully…'
                                : 'Tap the speaker to listen.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 22,
                          height: 1.16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        SizedBox(
          width: 125,
          child: Center(
            child: SizedBox(
              width: 123,
              height: 49,
              child: _button(
                _showObjects ? 'HIDE OBJECTS' : 'SHOW OBJECTS',
                () => setState(() => _showObjects = !_showObjects),
                fontSize: 17,
                depth: 5,
              ),
            ),
          ),
        ),
      ],
    );
    if (_showObjects) return _frame(child: controls);
    return Stack(
      fit: StackFit.expand,
      children: [
        _image('$_sessionAssets/prompt_hud.png',
            fit: BoxFit.fill, shadow: false),
        Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 19, 15),
            child: controls),
      ],
    );
  }
}

class _CountingScene extends StatefulWidget {
  const _CountingScene({
    super.key,
    required this.groups,
    required this.spriteAssets,
    required this.paused,
    this.hintTarget,
    this.joinGroups = false,
    this.maxObjectSize,
  });

  final List<CountingGroup> groups;
  final String spriteAssets;
  final bool paused;
  final CountingObject? hintTarget;
  final bool joinGroups;
  final double? maxObjectSize;

  @override
  State<_CountingScene> createState() => _CountingSceneState();
}

class _CountingSceneState extends State<_CountingScene>
    with SingleTickerProviderStateMixin {
  static const _staggerMs = 120;
  static const _appearMs = 300;

  late final AnimationController _reveal;
  late final int _durationMs;

  @override
  void initState() {
    super.initState();
    final total = widget.groups.fold<int>(
      0,
      (sum, group) => sum + group.count,
    );
    _durationMs = (total - 1) * _staggerMs + _appearMs;
    _reveal = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _durationMs),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else if (_reveal.isDismissed && !widget.paused) {
      _reveal.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _CountingScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paused == oldWidget.paused) return;
    if (widget.paused) {
      _reveal.stop();
    } else if (!_reveal.isCompleted) {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.hintTarget;
    final objectGroups = widget.joinGroups
        ? [
            [
              for (final group in widget.groups)
                ...List.filled(group.count, group.object),
            ],
          ]
        : [
            for (final group in widget.groups)
              List.filled(group.count, group.object),
          ];
    var firstIndex = 0;
    final groups = <Widget>[];
    for (final group in objectGroups) {
      groups.add(Expanded(child: _buildGroup(group, firstIndex)));
      firstIndex += group.length;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        image: target != null
            ? DecorationImage(
                image: AssetImage('${widget.spriteAssets}/background.png'),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            if (target != null) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _cream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Count the ${target.plural}',
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
            ],
            Expanded(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: groups),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroup(List<CountingObject> group, int firstIndex) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: widget.hintTarget == null
            ? Colors.transparent
            : const Color(0xDCFFFCF3),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final count = group.length;
          final columns = count <= 4
              ? count
              : widget.joinGroups
                  ? min(7, (count + 1) ~/ 2)
                  : 3;
          final rows = (count + columns - 1) ~/ columns;
          final size = min(
                  widget.maxObjectSize ?? (widget.joinGroups ? 150.0 : 104.0),
                  min(bounds.maxWidth / columns, bounds.maxHeight / rows))
              .floorToDouble();
          return Center(
            child: SizedBox(
              width: size * columns,
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < count; i++)
                    SizedBox.square(
                      dimension: size,
                      child: _appearingObject(group[i], firstIndex + i),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _appearingObject(CountingObject object, int index) => AnimatedBuilder(
        animation: _reveal,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: _image('${widget.spriteAssets}/${object.asset}.png'),
        ),
        builder: (context, child) {
          final elapsed = _reveal.value * _durationMs - index * _staggerMs;
          if (elapsed <= 0) return const SizedBox.shrink();
          final progress = (elapsed / _appearMs).clamp(0.0, 1.0);
          if (progress >= 1) return child!;
          final settling = 1 - Curves.easeOut.transform(progress);
          final offset = switch (object.asset) {
            'toy_car' => Offset(-18 * settling, 0),
            'beach_ball' ||
            'tennis_ball' =>
              Offset(0, -22 * (1 - Curves.bounceOut.transform(progress))),
            _ => Offset(0, 10 * settling),
          };
          return Opacity(
            opacity: Curves.easeOut.transform(progress),
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(
                scale: .7 + .3 * Curves.easeOutBack.transform(progress),
                child: child,
              ),
            ),
          );
        },
      );
}

class _OrderActivity extends StatefulWidget {
  const _OrderActivity({
    required this.theme,
    required this.difficulty,
    required this.narration,
    required this.onNarrationChanged,
    required this.onCompleted,
    this.assessment,
  });

  final CountingTheme theme;
  final SessionDifficulty difficulty;
  final bool narration;
  final ValueChanged<bool> onNarrationChanged;
  final VoidCallback onCompleted;
  final AssessmentAttempt? assessment;

  @override
  State<_OrderActivity> createState() => _OrderActivityState();
}

class _OrderActivityState extends State<_OrderActivity>
    with SingleTickerProviderStateMixin {
  static const _tokenColors = [
    Color(0xFF1855B8),
    Color(0xFF7A2CA3),
    Color(0xFFA61E55),
    Color(0xFF0C6477),
    Color(0xFF854605),
  ];

  final _audio = Level3AudioService();
  late final _talk = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 115 * _guideFrames.length),
  );
  late final _rounds =
      NumberSequence.generateSet(widget.theme, widget.difficulty, Random());
  late List<int?> _slots = List<int?>.filled(_total, null);
  final _slotFeedback = <int, _AnswerFeedback>{};

  late bool _narration = widget.narration;
  int _round = 0;
  int? _activeSlot;
  int _neighborRound = 0;
  int? _neighborChoice;
  int _speechRequest = 0;
  bool _ordered = false;
  bool _done = false;
  String? _feedback;

  NumberSequence get _sequence => _rounds[_round];
  int get _total => _sequence.values.length;
  int get _placed => _slots.whereType<int>().length;
  bool get _last => _round == _rounds.length - 1;
  bool get _after => _neighborRound == 1;
  bool get _neighborCorrect =>
      _neighborChoice == _sequence.neighbor(after: _after);

  String get _question => _neighborRound == 0
      ? 'Which number comes before ${_sequence.anchor} on this path?'
      : 'Which number comes after ${_sequence.anchor} on this path?';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheGuide(context);
      if (ModalRoute.of(context)?.isCurrent == true) unawaited(_listen());
    });
  }

  @override
  void dispose() {
    _stopNarration();
    _talk.dispose();
    super.dispose();
  }

  void _place(int index, int number) {
    if (_ordered ||
        !_sequence.cards.contains(number) ||
        _slots[index] != null ||
        _slots.contains(number)) {
      return;
    }
    setState(() {
      _slots[index] = number;
      _activeSlot = null;
      _feedback = null;
    });
  }

  void _tapSlot(int index) {
    if (_ordered) return;
    setState(() {
      _slots[index] = null;
      _slotFeedback.remove(index);
      _activeSlot = index;
      _feedback = null;
    });
  }

  void _tapCard(int number) {
    if (_ordered) return;
    final index = _activeSlot ?? _slots.indexOf(null);
    if (index >= 0) _place(index, number);
  }

  void _check() {
    if (_ordered || _placed != _total) return;
    setState(() {
      _slotFeedback
        ..clear()
        ..addAll({
          for (final (index, number) in _slots.indexed)
            index: _AnswerFeedback.checked(number == _sequence.values[index]),
        });
      final correct = _slotFeedback.values
          .where((status) => status == _AnswerFeedback.correct)
          .length;
      if (correct == _total) {
        _ordered = true;
        _feedback = 'Great! You ordered all $_total numbers.';
      } else {
        _feedback =
            '$correct of $_total in order. Tap the cards with an X to try again.';
      }
    });
    widget.assessment?.record(_round * 3, _ordered);
    if (_ordered) unawaited(_listen());
  }

  void _answerNeighbor(int number) {
    if (_neighborCorrect) return;
    setState(() {
      _neighborChoice = number;
      if (!_neighborCorrect) {
        _feedback = 'Try again. Follow the number path below.';
      } else if (!_after) {
        _feedback = 'That’s right!';
      } else {
        _done = true;
        _feedback = _last
            ? 'Great work! You finished all ${_rounds.length} number paths.'
            : 'Great work! You found both neighbors. Try the next path.';
      }
    });
    widget.assessment?.record(_round * 3 + (_after ? 2 : 1), _neighborCorrect);
    if (_neighborCorrect) {
      _stopNarration();
      if (_done && _last) widget.onCompleted();
    }
  }

  void _nextNeighbor() {
    if (_after || !_neighborCorrect) return;
    setState(() {
      _neighborRound++;
      _neighborChoice = null;
      _feedback = 'Find the number after ${_sequence.anchor}.';
    });
    unawaited(_listen());
  }

  void _next() {
    if (!_done) return;
    if (_last) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _round++;
      _slots = List<int?>.filled(_total, null);
      _slotFeedback.clear();
      _activeSlot = null;
      _neighborRound = 0;
      _neighborChoice = null;
      _ordered = false;
      _done = false;
      _feedback = null;
    });
    unawaited(_listen());
  }

  Future<void> _pause() async {
    _stopNarration();
    final action = await _showPauseHud(
      context,
      narration: () => _narration,
      onNarrationChanged: (enabled) {
        setState(() => _narration = enabled);
        widget.onNarrationChanged(enabled);
      },
    );
    if (mounted && action == _PauseAction.exit) Navigator.of(context).pop();
  }

  void _stopNarration() {
    _speechRequest++;
    _talk.reset();
    unawaited(_audio.stop());
  }

  Future<void> _listen() async {
    if (!_narration) return;
    final request = ++_speechRequest;
    _talk.reset();
    final prompt = _done
        ? _sequence.values.join(', ')
        : _ordered
            ? _question
            : _sequence.instruction;
    await _audio.speak(prompt, onStart: () {
      if (mounted && request == _speechRequest) _talk.repeat();
    });
    if (mounted && request == _speechRequest) _talk.reset();
  }

  @override
  Widget build(BuildContext context) => _Slide(
        background: '$_sessionAssets/${widget.theme.folder}/background.png',
        children: [
          _at(15, 14, 205, 135,
              _image('$_sessionAssets/grade_1_counting_logo.png')),
          _at(397, -18, 486, 161,
              _image('$_orderAssets/order_title.png', shadow: false)),
          _at(
              905,
              33,
              224,
              50,
              _label(
                  '${widget.difficulty.label} · Path ${_round + 1} of ${_rounds.length}',
                  fontSize: 23)),
          if (widget.assessment != null)
            _at(905, 88, 224, 32, _label('ASSESSMENT', fontSize: 19, depth: 3)),
          _at(1152, 33, 88, 75,
              _button('Pause', _pause, icon: Icons.pause_rounded)),
          _at(192, 121, 343, 303, _instructions()),
          _at(544, 120, 647, 296, _board()),
          _at(181, _total > 10 ? 421 : 489, 1023, 132, _tray(0)),
          if (_total > 10) _at(181, 557, 1023, 132, _tray(10)),
          _at(-237, 191, 553, 553,
              _animatedGuide(_talk, _done ? 'guide_smiling' : 'guide_neutral')),
        ],
      );

  Widget _instructions() => Stack(
        fit: StackFit.expand,
        children: [
          _image('$_orderAssets/instruction_panel.png',
              fit: BoxFit.fill, shadow: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 25, 25, 21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _feedback ??
                              '${_sequence.instruction} Tap or drag the cards.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _navy,
                              fontSize: 25,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!_ordered)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          _BeveledNumber('$_placed / $_total', size: 27),
                          const SizedBox(width: 6),
                          const Text('placed',
                              style: TextStyle(
                                color: _navy,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              )),
                        ],
                      ),
                    ),
                  ),
                if (_ordered && !_neighborCorrect)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text('Choose a number on the board.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _navy, fontSize: 20)),
                  ),
                SizedBox(
                  height: 57,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_narration)
                        SizedBox(
                          width: 60,
                          child: _imageButton(
                              'Listen',
                              '$_sessionAssets/listen_and_find/speaker.png',
                              _listen),
                        ),
                      if (!_ordered || _done)
                        Expanded(
                          child: _button(
                              _done ? (_last ? 'DONE' : 'NEXT') : 'CHECK ORDER',
                              _done
                                  ? _next
                                  : (_placed == _total ? _check : null),
                              fontSize: 23),
                        ),
                      if (_neighborCorrect && !_done)
                        Expanded(
                          child: _button('NEXT QUESTION', _nextNeighbor,
                              fontSize: 23),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _board() => Stack(
        fit: StackFit.expand,
        children: [
          _image('$_orderAssets/card_board.png',
              fit: BoxFit.fill, shadow: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 31),
            child: Center(
              child: _ordered
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: _navy,
                                fontSize: 31,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          children: [
                            for (final number in _sequence.neighborChoices)
                              _tapToken(
                                  number,
                                  _neighborCorrect
                                      ? null
                                      : () => _answerNeighbor(number),
                                  label: 'Answer $number',
                                  feedback: _neighborChoice == number
                                      ? _AnswerFeedback.checked(
                                          _neighborCorrect)
                                      : null),
                          ],
                        ),
                      ],
                    )
                  : Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 7,
                      children: [
                        for (final number in _sequence.cards)
                          if (!_slots.contains(number))
                            Draggable<int>(
                              key: ValueKey((_round, number)),
                              data: number,
                              feedback: Material(
                                color: Colors.transparent,
                                child: _token(number),
                              ),
                              childWhenDragging:
                                  const SizedBox(width: 71, height: 61),
                              child: _tapToken(number, () => _tapCard(number),
                                  label: 'Number card $number'),
                            ),
                      ],
                    ),
            ),
          ),
        ],
      );

  Widget _tray(int first) => Stack(
        fit: StackFit.expand,
        children: [
          _image('$_orderAssets/number_tray.png',
              fit: BoxFit.fill, shadow: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 23),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var index = first;
                    index < min(first + 10, _total);
                    index++)
                  _slot(index),
              ],
            ),
          ),
        ],
      );

  Widget _slot(int index) => DragTarget<int>(
        onWillAcceptWithDetails: (data) =>
            !_ordered &&
            _slots[index] == null &&
            _sequence.cards.contains(data.data) &&
            !_slots.contains(data.data),
        onAcceptWithDetails: (data) => _place(index, data.data),
        builder: (context, candidates, _) {
          final value = _slots[index];
          final feedback = _slotFeedback[index];
          final border = feedback?.color ??
              (_activeSlot == index || candidates.isNotEmpty
                  ? const Color(0xFFFFD45B)
                  : Colors.transparent);
          return Semantics(
            label: value == null
                ? 'Position ${index + 1}, empty'
                : 'Position ${index + 1}, number $value',
            hint: feedback?.label,
            button: true,
            enabled: !_ordered,
            child: Material(
              color: Colors.transparent,
              child: _MotionInkWell(
                customBorder: const CircleBorder(),
                onTap: _ordered ? null : () => _tapSlot(index),
                child: SizedBox.square(
                  dimension: 84,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (value == null)
                        _image('$_orderAssets/empty_slot.png', shadow: false)
                      else
                        _token(value, circle: true, feedback: feedback),
                      DecoratedBox(
                          decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: border, width: 5),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );

  Widget _tapToken(int number, VoidCallback? onTap,
          {required String label, _AnswerFeedback? feedback}) =>
      Semantics(
        label: label,
        hint: feedback?.label,
        button: true,
        enabled: onTap != null,
        child: Material(
          color: Colors.transparent,
          child: _MotionInkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: _token(number, feedback: feedback),
          ),
        ),
      );

  Widget _token(int number, {bool circle = false, _AnswerFeedback? feedback}) =>
      SizedBox(
        width: 71,
        height: 61,
        child: _BeveledSurface(
          color: feedback?.color ??
              _tokenColors[(number - 1) % _tokenColors.length],
          circle: circle,
          radius: 14,
          depth: 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: ExcludeSemantics(
                  child:
                      _BeveledNumber('$number', size: 38, color: Colors.white),
                ),
              ),
              if (feedback != null)
                Positioned(
                  top: 4,
                  right: circle ? 0 : 5,
                  left: circle ? 0 : null,
                  child: feedback.marker(size: 16, foreground: Colors.white),
                ),
            ],
          ),
        ),
      );
}

class _Slide extends StatelessWidget {
  const _Slide({required this.background, required this.children});

  final String background;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      body: _SlideCanvas(
        children: [
          _image(background, fit: BoxFit.cover, shadow: false),
          ...children,
        ],
      ),
    );
  }
}

class _SlideCanvas extends StatelessWidget {
  const _SlideCanvas({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 1280,
              height: 720,
              child: Stack(fit: StackFit.expand, children: children),
            ),
          ),
        ),
      );
}

Future<_PauseAction?> _showPauseHud(
  BuildContext context, {
  required bool Function() narration,
  required ValueChanged<bool> onNarrationChanged,
}) =>
    showGeneralDialog<_PauseAction>(
      context: context,
      barrierColor: Colors.transparent,
      pageBuilder: (dialogContext, _, __) => _PauseHud(
        onExit: () => Navigator.of(dialogContext).pop(_PauseAction.exit),
        onSettings: () => _showGameSettings(
          dialogContext,
          narration: narration(),
          onChanged: onNarrationChanged,
        ),
        onResume: () => Navigator.of(dialogContext).pop(_PauseAction.resume),
      ),
    );

class _PauseHud extends StatelessWidget {
  const _PauseHud({
    required this.onExit,
    required this.onSettings,
    required this.onResume,
  });

  final VoidCallback onExit;
  final VoidCallback onSettings;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) => _SlideCanvas(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                    'assets/image/session_pause/overlay_texture.png'),
                repeat: ImageRepeat.repeat,
                scale: .78,
                opacity: .70,
              ),
            ),
          ),
          _at(
              422,
              31,
              397,
              63,
              _label('PAUSE',
                  fontSize: 38, depth: 11, radius: 11, showBorder: false)),
          _at(422, 268, 397, 74, _button('EXIT', onExit, fontSize: 38)),
          _at(422, 355, 397, 74, _button('SETTING', onSettings, fontSize: 38)),
          _at(422, 443, 397, 74, _button('RESUME', onResume, fontSize: 38)),
        ],
      );
}

class _PageDot extends StatelessWidget {
  const _PageDot({this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 28,
        height: 28,
        child: _BeveledSurface(
          circle: true,
          depth: 2,
          outlined: true,
          color: active ? Colors.white : const Color(0xFF20365C),
          child: const SizedBox.expand(),
        ),
      );
}

Widget _at(
        double left, double top, double width, double height, Widget child) =>
    Positioned(
        left: left, top: top, width: width, height: height, child: child);

Widget _image(String asset,
        {BoxFit fit = BoxFit.contain, bool shadow = true}) =>
    _Picture(provider: AssetImage(asset), fit: fit, shadow: shadow);

class _Picture extends StatelessWidget {
  const _Picture({
    required this.provider,
    this.fit = BoxFit.contain,
    this.shadow = true,
    this.whiteBackground = false,
    this.gaplessPlayback = false,
  });

  final ImageProvider provider;
  final BoxFit fit;
  final bool shadow;
  final bool whiteBackground;
  final bool gaplessPlayback;

  @override
  Widget build(BuildContext context) {
    final picture = Image(
      image: provider,
      fit: fit,
      gaplessPlayback: gaplessPlayback,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (!shadow) return picture;

    // Session illustrations have white baked into the original crops.
    // Use their darker pixels for the shadow so the crop edges stay white.
    const inkMask = ColorFilter.matrix([
      0,
      0,
      0,
      0,
      7,
      0,
      0,
      0,
      0,
      24,
      0,
      0,
      0,
      0,
      40,
      -.22,
      -.64,
      -.14,
      0,
      250,
    ]);
    final castShadow = Positioned.fill(
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(0, whiteBackground ? 5 : 4),
          child: Opacity(
            opacity: whiteBackground ? .24 : .8,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: provider,
                    fit: fit,
                    colorFilter: whiteBackground
                        ? inkMask
                        : const ColorFilter.mode(_shadow, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: whiteBackground ? [picture, castShadow] : [castShadow, picture],
    );
  }
}

Color _tone(Color color, double amount) =>
    Color.lerp(color, amount < 0 ? Colors.black : Colors.white, amount.abs())!;

class _BeveledNumber extends StatelessWidget {
  const _BeveledNumber(this.value, {required this.size, this.color = _blue});

  final String value;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final light = color.computeLuminance() > .55;
    return Text(
      value,
      style: TextStyle(
        fontFamily: 'Nunito',
        fontVariations: const [ui.FontVariation('wght', 900)],
        fontSize: size,
        height: 1.08,
        foreground: Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size * 1.08),
            [_tone(color, .32), color, _tone(color, light ? -.10 : -.28)],
            const [0, .43, 1],
          ),
        shadows: [
          Shadow(color: _tone(color, .68), offset: Offset(0, -size * .016)),
          Shadow(
            color: _navy.withValues(alpha: light ? .8 : .55),
            offset: Offset(0, size * .027),
            blurRadius: size * .024,
          ),
        ],
      ),
    );
  }
}

class _BeveledSurface extends StatelessWidget {
  const _BeveledSurface({
    required this.color,
    required this.child,
    this.radius = 11,
    this.depth = 6,
    this.base,
    this.circle = false,
    this.outlined = false,
  });

  final Color color;
  final Widget child;
  final double radius;
  final double depth;
  final Color? base;
  final bool circle;
  final bool outlined;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
          boxShadow: [
            if (depth > 0) ...[
              BoxShadow(
                  color: _shadow,
                  blurRadius: depth * .85,
                  offset: Offset(0, depth)),
              BoxShadow(
                  color: base ?? _tone(color, -.58), offset: Offset(0, depth)),
            ],
          ],
        ),
        child: CustomPaint(
          painter: _BevelPainter(
              color: color, radius: radius, circle: circle, outlined: outlined),
          child: child,
        ),
      );
}

class _BevelPainter extends CustomPainter {
  const _BevelPainter({
    required this.color,
    required this.radius,
    this.circle = false,
    this.outlined = false,
    this.recessed = false,
  });

  final Color color;
  final double radius;
  final bool circle;
  final bool outlined;
  final bool recessed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 3) return;
    final bounds = Offset.zero & size;
    final corner = circle ? size.shortestSide / 2 : radius;
    final outer = RRect.fromRectAndRadius(bounds, Radius.circular(corner));
    final rim = (size.shortestSide * .075).clamp(2.0, 7.0);
    final face = outer.deflate(rim);
    final paint = Paint();

    if (!recessed) {
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_tone(color, .67), _tone(color, .27), _tone(color, -.56)],
        stops: const [0, .38, 1],
      );
      canvas.drawRRect(outer, paint..shader = gradient.createShader(bounds));
      final faceGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _tone(color, .31),
          _tone(color, .09),
          color,
          _tone(color, -.22)
        ],
        stops: const [0, .20, .53, 1],
      );
      canvas.drawRRect(face, paint..shader = faceGradient.createShader(bounds));
    }

    final edge = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: recessed
          ? [
              const Color(0x660D2140),
              const Color(0x180D2140),
              const Color(0xCCFFFFFF)
            ]
          : [
              const Color(0xBBFFFFFF),
              const Color(0x35FFFFFF),
              const Color(0x53031027)
            ],
    );
    canvas.drawRRect(
      (recessed ? outer : face).deflate(recessed ? 1.4 : .45),
      paint
        ..shader = edge.createShader(bounds)
        ..style = PaintingStyle.stroke
        ..strokeWidth = recessed ? 2.5 : 1.35,
    );
    if (outlined) {
      canvas.drawRRect(
        outer.deflate(.8),
        paint
          ..shader = null
          ..color = _navy.withValues(alpha: .7)
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BevelPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.circle != circle ||
      oldDelegate.outlined != outlined ||
      oldDelegate.recessed != recessed;
}

class _ButtonMotion extends StatefulWidget {
  const _ButtonMotion({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_ButtonMotion> createState() => _ButtonMotionState();
}

class _ButtonMotionState extends State<_ButtonMotion> {
  int? _pointer;
  bool _hovered = false;

  @override
  void didUpdateWidget(covariant _ButtonMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _pointer = null;
      _hovered = false;
    }
  }

  void _release(PointerEvent event) {
    if (_pointer == event.pointer) setState(() => _pointer = null);
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointer != null;
    final motion = widget.enabled && !MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      hitTestBehavior: HitTestBehavior.deferToChild,
      cursor: motion ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: motion ? (_) => setState(() => _hovered = true) : null,
      onExit: motion ? (_) => setState(() => _hovered = false) : null,
      child: Listener(
        onPointerDown: motion
            ? (event) {
                if (_pointer == null && (event.buttons & kPrimaryButton) != 0) {
                  setState(() => _pointer = event.pointer);
                }
              }
            : null,
        onPointerUp: _release,
        onPointerCancel: _release,
        child: TweenAnimationBuilder<double>(
          duration: motion
              ? Duration(milliseconds: pressed ? 85 : 165)
              : Duration.zero,
          tween: Tween<double>(
              begin: 1,
              end: motion
                  ? (pressed
                      ? .94
                      : _hovered
                          ? 1.025
                          : 1)
                  : 1),
          curve: pressed ? Curves.easeOut : Curves.easeOutCubic,
          builder: (_, scale, child) => Transform.scale(
            scale: scale,
            transformHitTests: false,
            child: child,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _MotionInkWell extends StatelessWidget {
  const _MotionInkWell({
    required this.onTap,
    required this.child,
    this.borderRadius,
    this.customBorder,
  });

  final VoidCallback? onTap;
  final Widget child;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;

  @override
  Widget build(BuildContext context) => _ButtonMotion(
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          customBorder: customBorder,
          child: child,
        ),
      );
}

Widget _dialogButton(String label, VoidCallback onTap) => SizedBox(
      width: label.length > 7 ? 138 : 100,
      height: 47,
      child: _button(label, onTap, fontSize: 18, depth: 5),
    );

Widget _button(
  String label,
  VoidCallback? onTap, {
  Color color = _blue,
  Color shadow = _navy,
  String? semanticLabel,
  IconData? icon,
  double fontSize = 42,
  double depth = 10,
}) =>
    Padding(
      padding: EdgeInsets.only(bottom: depth),
      child: _ButtonMotion(
        enabled: onTap != null,
        child: _BeveledSurface(
          color: onTap == null ? _tone(color, -.25) : color,
          base: shadow,
          radius: 14,
          depth: depth,
          child: FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.transparent,
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: icon == null
                  ? Text(label,
                      semanticsLabel: semanticLabel,
                      style: TextStyle(
                          fontSize: fontSize, fontWeight: FontWeight.w800))
                  : Icon(icon, size: fontSize, semanticLabel: label),
            ),
          ),
        ),
      ),
    );

Widget _label(
  String text, {
  double fontSize = 30,
  double radius = 15,
  double depth = 5,
  bool showBorder = true,
  bool numeral = false,
}) =>
    _BeveledSurface(
      color: _blue,
      base: _navy,
      radius: radius,
      depth: depth,
      outlined: showBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: numeral
                ? _BeveledNumber(text, size: fontSize, color: Colors.white)
                : Text(text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w900)),
          ),
        ),
      ),
    );

Widget _frame({
  required Widget child,
  Color color = _blue,
  double radius = 32,
  double inset = 12,
  double depth = 10,
}) =>
    _BeveledSurface(
      color: color,
      radius: radius,
      depth: depth,
      base: _navy,
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius - inset),
          child: CustomPaint(
            foregroundPainter: _BevelPainter(
              color: Colors.white,
              radius: radius - inset,
              recessed: true,
            ),
            child: ColoredBox(color: Colors.white, child: child),
          ),
        ),
      ),
    );

Widget _imageButton(String label, String image, VoidCallback onTap) =>
    Semantics(
      label: label,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: _MotionInkWell(onTap: onTap, child: _image(image)),
      ),
    );

Widget _artCard({
  required String label,
  required Widget artwork,
  required VoidCallback? onTap,
  String? hint,
  String? caption,
  bool completed = false,
  bool locked = false,
  Color color = _blue,
}) =>
    _ButtonMotion(
      enabled: onTap != null,
      child: _frame(
        color: color,
        child: Semantics(
          label: label,
          hint: hint,
          button: true,
          enabled: onTap != null,
          child: Material(
            color: Colors.white,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.fromLTRB(9, 8, 9, caption == null ? 8 : 42),
                    child: artwork,
                  ),
                  if (caption != null)
                    Positioned(
                      bottom: 7,
                      left: 0,
                      right: 0,
                      child: ExcludeSemantics(
                        child: Text(caption,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: _navy,
                                fontSize: 33,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                  if (completed)
                    const Positioned(
                      right: 12,
                      bottom: 12,
                      child: Icon(Icons.check_circle_rounded,
                          size: 42, color: Color(0xFF15803D)),
                    ),
                  if (locked)
                    Positioned.fill(
                        bottom: caption == null ? 0 : 39,
                        child: const _LockBadge()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
