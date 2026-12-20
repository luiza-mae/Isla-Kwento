part of 'session_game.dart';

class _SessionTutorial extends StatefulWidget {
  const _SessionTutorial({
    required this.session,
    required this.theme,
    required this.narration,
    required this.startingGame,
  });

  final int session;
  final CountingTheme theme;
  final bool narration;
  final bool startingGame;

  @override
  State<_SessionTutorial> createState() => _SessionTutorialState();
}

class _SessionTutorialState extends State<_SessionTutorial>
    with SingleTickerProviderStateMixin {
  late final _audio = Level3AudioService();
  late final _talk = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 115 * _guideFrames.length),
  );
  var _practice = false;
  var _objectsShown = false;
  var _speaking = false;
  var _speechRequest = 0;
  var _leftBuilt = 0;
  var _rightBuilt = 0;
  String? _answer;

  CountingObject get _object => widget.theme.objects.first;
  String get _themeAssets => '$_sessionAssets/${widget.theme.folder}';

  late final _lesson = switch (widget.session) {
    1 => (
        title: 'Listen and Find the Number',
        directions:
            'Tap the speaker and listen to the whole clue. Count only the objects named in the question. If you need help, tap Show Objects. Then choose the matching number.',
        question:
            'I see 2 ${_object.plural} ${widget.theme.places[0]} and 1 more ${widget.theme.places[1]}. How many ${_object.plural} are there altogether?',
        choices: const ['2', '3', '4'],
        correct: '3',
        hint: 'Count both groups together. Tap Show Objects if you need help.',
        explanation: '2 and 1 make 3.',
      ),
    2 => (
        title: 'Count the Objects',
        directions:
            'Look at the objects on the board. Count each object once. The last number you say tells you how many there are. Tap that number on an answer card.',
        question: 'How many ${_object.plural} can you count on the board?',
        choices: const ['3', '4', '5'],
        correct: '4',
        hint: 'Start with the first picture and count each one once.',
        explanation: 'There are 4 ${_object.plural}.',
      ),
    3 => (
        title: 'Compare the Groups',
        directions:
            'Compare the left group with the right group. Choose greater than (>) when the left group has more, less than (<) when it has fewer, or equal to (=) when both groups have the same number.',
        question:
            'The left group has 4 and the right group has 2. Which sign belongs between 4 and 2?',
        choices: const ['>', '<', '='],
        correct: '>',
        hint:
            'Look from left to right. Is 4 greater than, less than, or equal to 2?',
        explanation: '4 is greater than 2, so choose >.',
      ),
    4 => (
        title: 'Order the Numbers',
        directions:
            'Follow the rule for each path. Count up or down by the step shown. Tap or drag cards into circles, and tap a filled circle to take its card back. Some paths have extra cards. Check your order, then find the numbers before and after the number shown.',
        question:
            'Which card goes in the empty spot between 5 and 7? Tap a card or drag it into the gap.',
        choices: const ['5', '6', '8'],
        correct: '6',
        hint: 'Count up one from 5. Which number do you say next?',
        explanation: '6 comes after 5 and before 7.',
      ),
    5 => (
        title: 'Add the Groups',
        directions:
            'Count the pictures in the left group and the right group. Put the two groups together to find the total. Tap the empty number box, enter the total, and tap Check.',
        question:
            'There are 2 ${_object.plural} in the first group and 3 in the second. How many are there altogether?',
        choices: const ['4', '5', '6'],
        correct: '5',
        hint: 'Start at 2 and count three more.',
        explanation: '2 plus 3 makes 5.',
      ),
    6 => (
        title: 'Match the Equation',
        directions:
            'Count each group. The left group gives the first number, and the right group gives the second. Choose the equation whose numbers and total match the pictures, then tap Check.',
        question:
            'Find the equation that matches the group of 2 and the group of 3.',
        choices: const ['2 + 3 = 4', '2 + 3 = 5', '2 + 2 = 4'],
        correct: '2 + 3 = 5',
        hint:
            'Check both numbers before the equals sign, then count the total.',
        explanation: 'The groups match 2 + 3 = 5.',
      ),
    7 => (
        title: 'Build the Sum',
        directions:
            'Read the two numbers on the equation board. Drag pictures into the input boxes, or tap a box to add one. The total box shows the two groups together. Tap Reset to clear both groups or Check when each group matches its number.',
        question:
            'Build groups of 2 and 3. Then choose how many pictures you put together.',
        choices: const ['4', '5', '6'],
        correct: '5',
        hint:
            'Build 2 in the left box and 3 in the right box, then count them together.',
        explanation: 'You built 2 and 3. Together they make 5.',
      ),
    _ => (
        title: 'Solve the Story',
        directions:
            'Read or listen to the story. Put Together shows all the pictures in one group. Count Up starts at the first number and takes one step for every picture in the second group. Enter the total and tap Check.',
        question:
            'You find 2 ${_object.plural}, then find 3 more. How many do you have now?',
        choices: const ['4', '5', '6'],
        correct: '5',
        hint: 'Start at 2. Count up three steps: 3, 4, 5.',
        explanation: 'Putting 2 and 3 together makes 5.',
      ),
  };

  bool get _correct =>
      _answer == _lesson.correct &&
      (widget.session != 7 || (_leftBuilt == 2 && _rightBuilt == 3));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheGuide(context);
      _narrate();
    });
  }

  @override
  void dispose() {
    _stopNarration();
    _talk.dispose();
    super.dispose();
  }

  void _stopNarration() {
    if (!_speaking) return;
    _speechRequest++;
    _speaking = false;
    _talk.stop();
    unawaited(_audio.stop());
  }

  void _narrate() {
    final message = _practice ? _lesson.question : _lesson.directions;
    unawaited(_speak(message));
  }

  Future<void> _speak(String message) async {
    if (!widget.narration) return;
    final request = ++_speechRequest;
    _speaking = true;
    _talk.reset();
    await _audio.speak(message, onStart: () {
      if (mounted && request == _speechRequest) _talk.repeat();
    });
    if (!mounted || request != _speechRequest) return;
    _speaking = false;
    _talk.stop();
    setState(() {});
  }

  void _showPractice(bool practice) {
    setState(() => _practice = practice);
    _narrate();
  }

  void _choose(String answer) {
    if (_correct) return;
    setState(() => _answer = answer);
  }

  @override
  Widget build(BuildContext context) {
    final heading = _practice ? 'Try an example' : _lesson.title;
    return PopScope<bool>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _stopNarration();
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        constraints: const BoxConstraints(maxWidth: 1120),
        backgroundColor: _navy,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: _SlideCanvas(
            children: [
              _image('$_themeAssets/background.png',
                  fit: BoxFit.cover, shadow: false),
              _at(18, 13, 205, 137,
                  _image('$_sessionAssets/grade_1_counting_logo.png')),
              _at(369, 32, 749, 77,
                  _label('Session ${widget.session} · Learn', fontSize: 37)),
              _at(
                  1150,
                  36,
                  64,
                  64,
                  _button('Close lesson', () => Navigator.of(context).pop(),
                      icon: Icons.close_rounded, fontSize: 36, depth: 6)),
              _at(
                  -54,
                  167,
                  492,
                  553,
                  _animatedGuide(
                      _talk,
                      _practice && _correct
                          ? 'guide_smiling'
                          : 'guide_neutral')),
              _at(
                385,
                135,
                828,
                453,
                _frame(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 15, 22, 13),
                    child: Column(
                      children: [
                        Text(heading,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: _navy,
                                fontSize: 38,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _practice
                              ? _practiceContent()
                              : _directionsContent(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _at(
                385,
                611,
                144,
                68,
                _button(
                    'BACK',
                    () => _practice
                        ? _showPractice(false)
                        : Navigator.of(context).pop(),
                    fontSize: 26),
              ),
              if (widget.narration)
                _at(546, 611, 158, 68,
                    _button('LISTEN', _narrate, fontSize: 25)),
              _at(
                720,
                611,
                140,
                62,
                _label(_practice ? '2 of 2' : '1 of 2', fontSize: 24),
              ),
              _at(
                892,
                611,
                321,
                68,
                _button(
                  !_practice
                      ? 'NEXT'
                      : (widget.startingGame ? 'START SESSION' : 'DONE'),
                  () => _practice
                      ? Navigator.of(context).pop(true)
                      : _showPractice(true),
                  fontSize: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _directionsContent() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                _lesson.directions,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: _navy, fontSize: 30, height: 1.24),
              ),
            ),
          ),
          const SizedBox(height: 19),
          SizedBox(
            height: 116,
            child: switch (widget.session) {
              1 => _image('$_sessionAssets/listen_and_find/speaker.png'),
              2 => _pictures([CountingGroup(_object, 2)]),
              3 => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final relation in ComparisonRelation.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: SizedBox(
                          width: 94,
                          child:
                              _image('$_comparisonAssets/${relation.name}.png'),
                        ),
                      ),
                  ],
                ),
              4 => _numberPath(const ['1', '2', '3', '4']),
              _ => _numberPath(const ['2', '+', '3', '=', '?']),
            },
          ),
        ],
      );

  Widget _practiceContent() => Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 109),
            child: SingleChildScrollView(
              child: Text(_lesson.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: _navy, fontSize: 27, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _practiceBoard()),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final choice in _lesson.choices)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _choiceCard(choice),
                ),
            ],
          ),
          SizedBox(
            height: 51,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 748,
                    child: Text(
                      _answer == null
                          ? ''
                          : _correct
                              ? 'That’s right! ${_lesson.explanation}'
                              : _lesson.hint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _correct ? const Color(0xFF14613C) : _navy,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _practiceBoard() {
    switch (widget.session) {
      case 1:
        return _objectsShown
            ? _pictures([CountingGroup(_object, 2), CountingGroup(_object, 1)])
            : Center(
                child: SizedBox(
                  width: 250,
                  height: 64,
                  child: _button('SHOW OBJECTS',
                      () => setState(() => _objectsShown = true),
                      fontSize: 26),
                ),
              );
      case 2:
        return _pictures([CountingGroup(_object, 4)]);
      case 3:
        return Row(
          children: [
            Expanded(
                child:
                    _pictures([CountingGroup(_object, 4)], maxObjectSize: 76)),
            SizedBox(
                width: 90,
                child: Center(
                    child: _BeveledNumber(_correct ? '>' : '?', size: 64))),
            Expanded(
                child:
                    _pictures([CountingGroup(_object, 2)], maxObjectSize: 76)),
          ],
        );
      case 4:
        return _numberPath(['4', '5', _correct ? '6' : '', '7'],
            correctIndex: _correct ? 2 : null);
      case 7:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _practiceInput(left: true),
            Draggable<int>(
              data: 1,
              maxSimultaneousDrags: _correct ? 0 : 1,
              feedback: SizedBox.square(
                  dimension: 63,
                  child: _image('$_themeAssets/${_object.asset}.png')),
              child: SizedBox.square(
                  dimension: 82,
                  child: _image('$_themeAssets/${_object.asset}.png')),
            ),
            _practiceInput(left: false),
          ],
        );
      default:
        return Row(
          children: [
            Expanded(
                child:
                    _pictures([CountingGroup(_object, 2)], maxObjectSize: 75)),
            SizedBox(width: 67, height: 67, child: _additionSign('+')),
            Expanded(
                child:
                    _pictures([CountingGroup(_object, 3)], maxObjectSize: 75)),
          ],
        );
    }
  }

  Widget _practiceInput({required bool left}) {
    final count = left ? _leftBuilt : _rightBuilt;
    final target = left ? 2 : 3;
    final add = !_correct && count < target;
    void addPicture() {
      setState(() {
        if (left) {
          _leftBuilt++;
        } else {
          _rightBuilt++;
        }
      });
    }

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => add,
      onAcceptWithDetails: (_) => addPicture(),
      builder: (_, __, ___) => SizedBox(
        width: 208,
        height: 78,
        child: _button('$count / $target placed', add ? addPicture : null,
            semanticLabel: 'Practice ${left ? 'left' : 'right'} input',
            fontSize: 26,
            depth: 6),
      ),
    );
  }

  Widget _pictures(List<CountingGroup> groups, {double? maxObjectSize}) =>
      Semantics(
        label: groups
            .map((group) => '${group.count} ${group.object.plural}')
            .join(', then '),
        child: _CountingScene(
          groups: groups,
          spriteAssets: _themeAssets,
          paused: false,
          maxObjectSize: maxObjectSize,
        ),
      );

  Widget _numberPath(List<String> numbers, {int? correctIndex}) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (index, number) in numbers.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: number.isEmpty
                  ? Semantics(
                      key: const ValueKey('tutorial_empty_slot'),
                      container: true,
                      label: 'Practice empty spot',
                      excludeSemantics: true,
                      child: DragTarget<String>(
                        onWillAcceptWithDetails: (_) => !_correct,
                        onAcceptWithDetails: (details) => _choose(details.data),
                        builder: (context, candidates, _) => _pathCard(
                          '?',
                          color: candidates.isEmpty
                              ? _blue
                              : const Color(0xFF148361),
                        ),
                      ),
                    )
                  : _pathCard(number,
                      color: index == correctIndex
                          ? _AnswerFeedback.correct.color
                          : _blue),
            ),
        ],
      );

  Widget _pathCard(String number, {Color color = _blue}) => SizedBox(
        width: 91,
        height: 76,
        child: _BeveledSurface(
          color: color,
          child: Center(
              child: _BeveledNumber(number, size: 45, color: Colors.white)),
        ),
      );

  Widget _choiceCard(String choice) {
    final feedback =
        _answer == choice ? _AnswerFeedback.checked(_correct) : null;
    final card = SizedBox(
      width: widget.session == 6 ? 206 : 132,
      height: 80,
      child: _artCard(
        label: 'Practice answer $choice',
        hint: feedback?.label,
        artwork: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _BeveledNumber(choice, size: 52),
                ),
              ),
            ),
            if (feedback != null)
              Positioned(top: 0, right: 0, child: feedback.marker(size: 17)),
          ],
        ),
        onTap: _correct ? null : () => _choose(choice),
        color: feedback?.color ?? _blue,
      ),
    );
    if (widget.session != 4 || _correct) return card;
    return Draggable<String>(
      data: choice,
      feedback: Material(color: Colors.transparent, child: _pathCard(choice)),
      child: card,
    );
  }
}
