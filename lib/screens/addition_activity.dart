part of 'session_game.dart';

const _additionAssets = 'assets/image/addition_sessions';

enum _AdditionStrategy { putTogether, countUp }

String _equationText(AdditionEquation equation) =>
    '${equation.left} + ${equation.right} = ${equation.total}';

class _AdditionActivity extends StatefulWidget {
  const _AdditionActivity({
    required this.session,
    required this.theme,
    required this.difficulty,
    required this.narration,
    required this.onNarrationChanged,
    required this.onCompleted,
    this.assessment,
  });

  final int session;
  final CountingTheme theme;
  final SessionDifficulty difficulty;
  final bool narration;
  final ValueChanged<bool> onNarrationChanged;
  final VoidCallback onCompleted;
  final AssessmentAttempt? assessment;

  @override
  State<_AdditionActivity> createState() => _AdditionActivityState();
}

class _AdditionActivityState extends State<_AdditionActivity>
    with SingleTickerProviderStateMixin {
  late final _rounds = AdditionRound.generateSet(widget.theme, Random(),
      difficulty: widget.difficulty);
  late final _audio = Level3AudioService();
  late final _talk = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 115 * _guideFrames.length),
  );
  late bool _narration = widget.narration;
  int _index = 0;
  int _left = 0;
  int _right = 0;
  int _speechRequest = 0;
  int? _answer;
  AdditionEquation? _selectedEquation;
  final _groupFeedback = <bool, _AnswerFeedback>{};
  _AdditionStrategy _strategy = _AdditionStrategy.putTogether;
  bool _correct = false;
  bool _paused = false;
  bool _speaking = false;
  String? _feedback;

  AdditionRound get _round => _rounds[_index];
  AdditionEquation get _equation => _round.equation;
  String get _themeAssets => '$_sessionAssets/${widget.theme.folder}';
  bool get _last => _index == _rounds.length - 1;
  bool get _storyMode => widget.session == 8;
  _AnswerFeedback? get _checkedAnswer {
    final hasAnswer =
        widget.session == 6 ? _selectedEquation != null : _answer != null;
    return _feedback != null && hasAnswer
        ? _AnswerFeedback.checked(_correct)
        : null;
  }

  String get _title => switch (widget.session) {
        5 => 'Add the Groups',
        6 => 'Match the Equation',
        7 => 'Build the Sum',
        _ => 'Solve the Story',
      };

  String get _instructions => switch (widget.session) {
        5 => 'Count both groups, then enter the total.',
        6 => 'Pick the equation that matches the two groups.',
        7 => 'Drag a picture to a group, or tap an input box to add one.',
        _ => 'Read the story, choose a strategy, and enter the total.',
      };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheGuide(context);
      unawaited(_listen());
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
    _speaking = false;
    _speechRequest++;
    _talk.stop();
    unawaited(_audio.stop());
  }

  Future<void> _listen() async {
    if (!_narration) return;
    final request = ++_speechRequest;
    _speaking = true;
    _talk.reset();
    await _audio.speak(_storyMode ? _round.story : _instructions, onStart: () {
      if (mounted && request == _speechRequest) _talk.repeat();
    });
    if (!mounted || request != _speechRequest) return;
    _speaking = false;
    _talk.stop();
    setState(() {});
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
    setState(() => _paused = false);
    if (action == _PauseAction.exit) Navigator.of(context).pop();
  }

  Future<void> _enterTotal() async {
    if (_correct) return;
    final total = await showDialog<int>(
      context: context,
      builder: (_) => _AdditionNumberPad(initial: _answer),
    );
    if (!mounted || total == null) return;
    setState(() {
      _answer = total;
      _feedback = null;
    });
  }

  void _check() {
    if (_correct) {
      _next();
      return;
    }
    final (correct, hint) = switch (widget.session) {
      6 => (
          _selectedEquation == _equation,
          _selectedEquation == null
              ? 'Choose one equation first.'
              : 'Try again. Check both group numbers and the total.',
        ),
      7 => (
          _left == _equation.left && _right == _equation.right,
          'Check the number of pictures in each input box.',
        ),
      _ => (
          _answer == _equation.total,
          _answer == null
              ? 'Tap the answer box to enter a total.'
              : 'Try again. Count all the pictures from both groups.',
        ),
    };
    setState(() {
      _correct = correct;
      if (widget.session == 7) {
        _groupFeedback[true] = _AnswerFeedback.checked(_left == _equation.left);
        _groupFeedback[false] =
            _AnswerFeedback.checked(_right == _equation.right);
      }
      _feedback = correct ? 'That’s right! ${_equationText(_equation)}' : hint;
    });
    if (widget.session == 7 || _answer != null || _selectedEquation != null) {
      widget.assessment?.record(_index, correct);
    }
    if (correct && _last) widget.onCompleted();
  }

  void _next() {
    if (_last) {
      Navigator.of(context).pop();
      return;
    }
    _stopNarration();
    setState(() {
      _index++;
      _left = 0;
      _right = 0;
      _answer = null;
      _selectedEquation = null;
      _groupFeedback.clear();
      _strategy = _AdditionStrategy.putTogether;
      _correct = false;
      _feedback = null;
    });
    if (_storyMode) _listen();
  }

  void _changeGroup({required bool left, required int delta}) {
    if (_correct) return;
    setState(() {
      if (left) {
        _left = (_left + delta).clamp(0, 10);
      } else {
        _right = (_right + delta).clamp(0, 10);
      }
      _groupFeedback.remove(left);
      _feedback = null;
    });
  }

  void _resetGroups() {
    setState(() {
      _left = 0;
      _right = 0;
      _groupFeedback.clear();
      _feedback = null;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _stopNarration();
        },
        child: _Slide(
          background: '$_themeAssets/background.png',
          children: [
            if (!_storyMode)
              _at(15, 12, 205, 135,
                  _image('$_sessionAssets/grade_1_counting_logo.png')),
            _at(
                267,
                17,
                696,
                61,
                _label(
                    widget.assessment == null ? _title : 'Assessment · $_title',
                    fontSize: 37)),
            _at(
                975,
                22,
                169,
                49,
                _label(
                    '${widget.difficulty.label} · ${_index + 1} of ${_rounds.length}',
                    fontSize: 21)),
            _at(1152, 20, 88, 68,
                _button('Pause', _pause, icon: Icons.pause_rounded)),
            _at(
                262,
                88,
                857,
                41,
                Semantics(
                  liveRegion: true,
                  child: _label(_feedback ?? _instructions, fontSize: 26),
                )),
            if (_narration)
              _at(
                  1135,
                  88,
                  64,
                  49,
                  _imageButton('Listen',
                      '$_sessionAssets/listen_and_find/speaker.png', _listen)),
            if (!_storyMode)
              _at(
                  -183,
                  202,
                  527,
                  518,
                  _animatedGuide(
                      _talk, _correct ? 'guide_smiling' : 'guide_neutral')),
            ...switch (widget.session) {
              5 => _addLayout(),
              6 => _matchLayout(),
              7 => _buildLayout(),
              _ => _storyLayout(),
            },
          ],
        ),
      );

  Widget _checkButton() => _button(
        _correct ? (_last ? 'DONE' : 'NEXT') : 'CHECK',
        _check,
        fontSize: 33,
      );

  List<Widget> _addLayout() => [
        _at(193, 158, 414, 343, _groupBoard(_equation.left)),
        _at(609, 266, 124, 124, _additionSign('+')),
        _at(738, 158, 414, 343, _groupBoard(_equation.right)),
        ..._bottomEquation(_equation,
            offset: 0, total: _answer?.toString() ?? '?', editable: true),
        _at(1108, 533, 148, 139, _checkButton()),
      ];

  List<Widget> _matchLayout() => [
        _at(187, 125, 774, 368,
            _additionFrame('equation_board', child: _picturePair())),
        for (final (index, equation) in _round.choices.indexed)
          _at(968, 136 + 114.0 * index, 295, 106, _equationChoice(equation)),
        ..._bottomEquation(
          _selectedEquation ?? _equation,
          offset: 72,
          total: _selectedEquation?.total.toString() ?? '?',
        ),
        _at(1108, 533, 148, 139, _checkButton()),
      ];

  List<Widget> _bottomEquation(
    AdditionEquation equation, {
    required double offset,
    required String total,
    bool editable = false,
  }) =>
      [
        _at(
            258 + offset,
            503,
            198,
            180,
            _numberCard('${equation.left}',
                label: 'First number ${equation.left}')),
        _at(460 + offset, 550, 80, 80, _additionSign('+')),
        _at(
            545 + offset,
            503,
            198,
            180,
            _numberCard('${equation.right}',
                label: 'Second number ${equation.right}')),
        _at(751 + offset, 562, 67, 69, _additionSign('=')),
        _at(
            823 + offset,
            503,
            198,
            180,
            _numberCard(total,
                label: editable ? 'Enter total' : 'Selected total $total',
                feedback: _checkedAnswer,
                onTap: editable && !_correct ? _enterTotal : null)),
      ];

  List<Widget> _buildLayout() => [
        _at(
            129,
            138,
            707,
            107,
            _additionFrame('build_header',
                child: _inlineEquation(_equation.left, _equation.right,
                    _correct ? '${_equation.total}' : '?'))),
        _at(116, 245, 328, 304, _inputGroup(left: true)),
        _at(421, 323, 107, 115, IgnorePointer(child: _additionSign('+'))),
        _at(505, 245, 328, 304, _inputGroup(left: false)),
        _at(
            848,
            134,
            417,
            414,
            _additionFrame(
              'build_total',
              child: Column(
                children: [
                  Text(
                      _correct
                          ? 'Total: ${_equation.total}'
                          : 'Both groups together',
                      style: _boardText(28)),
                  Expanded(child: _pictures(_left + _right)),
                ],
              ),
            )),
        _at(166, 559, 753, 147,
            _additionFrame('build_shelf', child: _supply())),
        _at(
            936,
            562,
            148,
            139,
            _button(
                'RESET', !_correct && _left + _right > 0 ? _resetGroups : null,
                fontSize: 32)),
        _at(1108, 562, 148, 139, _checkButton()),
      ];

  List<Widget> _storyLayout() => [
        _at(
            25,
            9,
            217,
            181,
            _animatedGuide(
                _talk, _correct ? 'guide_smiling' : 'guide_neutral')),
        _at(
            610,
            218,
            646,
            350,
            _additionFrame('story_right',
                padding: const EdgeInsets.fromLTRB(47, 23, 23, 30),
                child: _storyStrategy())),
        _at(
            12,
            178,
            632,
            419,
            _additionFrame(
              'story_left',
              padding: const EdgeInsets.fromLTRB(36, 35, 36, 35),
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 156),
                    child: SingleChildScrollView(
                      child: Text(_round.story,
                          textAlign: TextAlign.center, style: _boardText(27)),
                    ),
                  ),
                  Expanded(child: _picturePair()),
                ],
              ),
            )),
        _at(
            623,
            570,
            646,
            137,
            _additionFrame(
              'story_answer',
              child: Row(
                children: [
                  Expanded(
                      child: _numberCard(
                    _answer?.toString() ?? 'ENTER TOTAL',
                    label: 'Enter total',
                    size: _answer == null ? 30 : 62,
                    onTap: _correct ? null : _enterTotal,
                    feedback: _checkedAnswer,
                    wide: true,
                  )),
                  const SizedBox(width: 12),
                  SizedBox(width: 166, child: _checkButton()),
                ],
              ),
            )),
      ];

  Widget _storyStrategy() => Column(
        children: [
          Row(
            children: [
              for (final (strategy, label) in [
                (_AdditionStrategy.putTogether, 'PUT TOGETHER'),
                (_AdditionStrategy.countUp, 'COUNT UP'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: SizedBox(
                      height: 57,
                      child: _button(
                          label, () => setState(() => _strategy = strategy),
                          color: _strategy == strategy
                              ? const Color(0xFF14663C)
                              : _blue,
                          fontSize: 26,
                          depth: 5),
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: _strategy == _AdditionStrategy.putTogether
                ? _pictures(_equation.total)
                : _countUp(),
          ),
          SizedBox(
            height: 71,
            child: _inlineEquation(
                _equation.left, _equation.right, _answer?.toString() ?? '?'),
          ),
        ],
      );

  Widget _countUp() => Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i <= _equation.right; i++)
              SizedBox(
                width: 45,
                height: 42,
                child: _BeveledSurface(
                  color: i == 0 ? const Color(0xFF14663C) : _blue,
                  depth: 3,
                  child: Center(
                    child: _BeveledNumber(
                      i == _equation.right && !_correct
                          ? '?'
                          : '${_equation.left + i}',
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _inlineEquation(int left, int right, String total) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _BeveledNumber('$left', size: 64),
          SizedBox(width: 55, height: 55, child: _additionSign('+')),
          _BeveledNumber('$right', size: 64),
          SizedBox(width: 55, height: 53, child: _additionSign('=')),
          _BeveledNumber(total, size: 64),
        ],
      );

  Widget _groupBoard(int count) =>
      _additionFrame('group_board', child: _pictures(count));

  Widget _picturePair() => Row(
        children: [
          Expanded(child: _pictures(_equation.left)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(width: 54, height: 54, child: _additionSign('+')),
          ),
          Expanded(child: _pictures(_equation.right)),
        ],
      );

  Widget _equationChoice(AdditionEquation equation) {
    final selected = _selectedEquation == equation;
    final feedback = selected ? _checkedAnswer : null;
    return _additionFrame(
      'equation_choice',
      padding: const EdgeInsets.fromLTRB(17, 13, 17, 18),
      child: Semantics(
        label: 'Equation ${_equationText(equation)}',
        hint: feedback?.label,
        button: true,
        selected: selected,
        enabled: !_correct,
        child: _answerPanel(
          feedback: feedback,
          highlighted: selected,
          child: _MotionInkWell(
            onTap: _correct
                ? null
                : () => setState(() {
                      _selectedEquation = equation;
                      _feedback = null;
                    }),
            child: Center(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _BeveledNumber(_equationText(equation), size: 42),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberCard(
    String value, {
    required String label,
    VoidCallback? onTap,
    _AnswerFeedback? feedback,
    double size = 86,
    bool wide = false,
  }) =>
      _additionFrame(
        wide ? 'equation_choice' : 'number_card',
        folder: wide ? 'assets/image/session6screen' : _additionAssets,
        padding: wide
            ? const EdgeInsets.fromLTRB(17, 8, 17, 13)
            : const EdgeInsets.fromLTRB(17, 14, 17, 22),
        child: Semantics(
          label: label,
          value: onTap != null || feedback != null ? value : null,
          hint: feedback?.label,
          button: onTap != null,
          child: _answerPanel(
            feedback: feedback,
            child: _MotionInkWell(
              onTap: onTap,
              child: Center(
                child: ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _BeveledNumber(value, size: size),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _inputGroup({required bool left}) {
    final placed = left ? _left : _right;
    final target = left ? _equation.left : _equation.right;
    final label = left ? 'Left' : 'Right';
    final feedback = _groupFeedback[left];
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !_correct && placed < 10,
      onAcceptWithDetails: (_) => _changeGroup(left: left, delta: 1),
      builder: (context, candidates, _) => _additionFrame(
        'build_group',
        child: _answerPanel(
          feedback: feedback,
          highlighted: candidates.isNotEmpty,
          markerAlignment: Alignment.bottomRight,
          child: Column(
            children: [
              Text('$label group · Need $target', style: _boardText(25)),
              Expanded(
                child: Semantics(
                  label: 'Add to ${label.toLowerCase()} group',
                  hint: feedback?.label,
                  button: true,
                  enabled: !_correct && placed < 10,
                  child: _MotionInkWell(
                    onTap: !_correct && placed < 10
                        ? () => _changeGroup(left: left, delta: 1)
                        : null,
                    child: placed == 0
                        ? const Center(
                            child: Icon(Icons.add_circle_outline_rounded,
                                color: _blue, size: 52))
                        : ExcludeSemantics(child: _pictures(placed)),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ButtonMotion(
                    enabled: placed > 0 && !_correct,
                    child: IconButton(
                      tooltip: 'Remove from ${label.toLowerCase()} group',
                      onPressed: placed > 0 && !_correct
                          ? () => _changeGroup(left: left, delta: -1)
                          : null,
                      icon:
                          const Icon(Icons.remove_circle_outline, color: _blue),
                    ),
                  ),
                  Text('$placed placed', style: _boardText(22)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _supply() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            Draggable<int>(
              data: i,
              maxSimultaneousDrags: _correct ? 0 : 1,
              feedback: SizedBox.square(dimension: 64, child: _objectImage()),
              child: SizedBox.square(dimension: 83, child: _objectImage()),
            ),
          const SizedBox(width: 14),
          Flexible(
              child:
                  Text('Drag ${_round.object.plural}', style: _boardText(28))),
        ],
      );

  Widget _objectImage() => _image('$_themeAssets/${_round.object.asset}.png');

  Widget _answerPanel({
    required Widget child,
    required _AnswerFeedback? feedback,
    bool highlighted = false,
    Alignment markerAlignment = Alignment.topRight,
  }) =>
      Material(
        color: feedback?.fill ??
            (highlighted ? const Color(0xFFE2ECFF) : Colors.transparent),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: feedback == null
              ? BorderSide.none
              : BorderSide(color: feedback.color, width: 3),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (feedback != null)
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Align(
                    alignment: markerAlignment,
                    child: feedback.marker(size: 21),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _additionFrame(
    String name, {
    required Widget child,
    String? folder,
    EdgeInsets padding = const EdgeInsets.fromLTRB(23, 23, 23, 30),
  }) {
    final assets = folder ?? 'assets/image/session${widget.session}screen';
    return Stack(
      fit: StackFit.expand,
      children: [
        _image('$assets/$name.png', fit: BoxFit.fill, shadow: false),
        Padding(padding: padding, child: child),
      ],
    );
  }

  Widget _pictures(int count) {
    if (count == 0) {
      return Center(child: Text('Empty', style: _boardText(23)));
    }
    if (widget.session != 7) {
      return Semantics(
        label: '$count ${_round.object.plural}',
        child: _CountingScene(
          key: ValueKey(_index),
          groups: [CountingGroup(_round.object, count)],
          spriteAssets: _themeAssets,
          paused: _paused,
          joinGroups: true,
          maxObjectSize: 103,
        ),
      );
    }
    return Semantics(
      label: '$count ${_round.object.plural}',
      child: LayoutBuilder(
        builder: (context, bounds) {
          final columns =
              min(count, max(1, min(8, (bounds.maxWidth / 68).floor())));
          final rows = (count + columns - 1) ~/ columns;
          final size = min(103.0,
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
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: TweenAnimationBuilder<double>(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 240),
                          tween: Tween(begin: .65, end: 1),
                          curve: Curves.easeOutBack,
                          builder: (_, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: _objectImage(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

TextStyle _boardText(double size) => TextStyle(
      color: _navy,
      fontSize: size,
      fontWeight: FontWeight.w800,
    );

Widget _additionSign(String sign) => sign == '+'
    ? _image('$_additionAssets/plus.png', shadow: false)
    : Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: _image('$_additionAssets/equals_bar.png', shadow: false),
            ),
        ],
      );

class _AdditionNumberPad extends StatefulWidget {
  const _AdditionNumberPad({this.initial});

  final int? initial;

  @override
  State<_AdditionNumberPad> createState() => _AdditionNumberPadState();
}

class _AdditionNumberPadState extends State<_AdditionNumberPad> {
  late final _entry =
      TextEditingController(text: widget.initial?.toString() ?? '');
  late bool _replace = widget.initial != null;

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  void _digit(int digit) {
    if (_replace) _entry.clear();
    _replace = false;
    if (_entry.text.length < 2) _entry.text += '$digit';
  }

  void _submit() {
    final answer = int.tryParse(_entry.text);
    if (answer != null) Navigator.of(context).pop(answer);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Enter the total'),
        scrollable: true,
        content: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _entry,
                keyboardType: TextInputType.none,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                textAlign: TextAlign.center,
                onChanged: (_) => _replace = false,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(labelText: 'Total'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                runSpacing: 4,
                children: [
                  for (var digit = 0; digit <= 9; digit++)
                    SizedBox(
                        width: 47,
                        height: 40,
                        child: _button('$digit', () => _digit(digit),
                            fontSize: 23, depth: 4)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          _dialogButton('CLEAR', () => _entry.clear()),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _entry,
            builder: (_, value, __) => SizedBox(
              width: 134,
              height: 47,
              child: _button('USE TOTAL', value.text.isEmpty ? null : _submit,
                  fontSize: 18, depth: 5),
            ),
          ),
        ],
      );
}
