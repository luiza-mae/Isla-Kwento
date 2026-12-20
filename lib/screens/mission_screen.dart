import 'package:flutter/material.dart';
import '../game/learning_tracker.dart';
import '../game/unlock_manager.dart';
import '../models/learner_progress.dart';
import '../models/learning_evidence.dart';
import '../models/mission.dart';
import '../level2/addition_game_screen.dart';
import '../level2/picture_game_configs.dart';
import '../services/storage_service.dart';
import '../widgets/object_group.dart';
import '../widgets/house_activity_panel.dart';
import '../widgets/house_solve_panel.dart';
import '../widgets/addition_explanation_panel.dart';
import '../widgets/answer_button.dart';
import '../widgets/illustrated_background.dart';

enum MissionStep { listen, see, build, solve, explain }

class MissionScreen extends StatefulWidget {
  final Mission mission;
  final LearnerProgress progress;
  final StorageService storage;

  const MissionScreen({
    super.key,
    required this.mission,
    required this.progress,
    required this.storage,
  });

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  MissionStep step = MissionStep.listen;
  int built = 0;
  final List<int> _petUsed = [];
  bool solved = false;
  int? selectedAnswer;
  String feedback = '';

  int get levelNumber => int.parse(widget.mission.id.substring(1, 2));

  @override
  Widget build(BuildContext context) {
    final evidence =
        LearningTracker.evidenceFor(widget.progress, widget.mission.id);

    if (levelNumber == 1) return _buildLevelOneMission(evidence);
    if (levelNumber == 2) {
      return AdditionGameScreen(
        config: pictureGameConfigs[widget.mission.id]!,
        progress: widget.progress,
        storage: widget.storage,
      );
    }

    return Scaffold(
      appBar:
          AppBar(title: Text('${widget.mission.icon} ${widget.mission.title}')),
      body: IllustratedBackground(
        asset: 'assets/image/mission_world_bg.png',
        veilOpacity: 0.32,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _steps(),
            const SizedBox(height: 14),
            Card(
              color: const Color(0xFFFFFBEE),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _content(evidence),
              ),
            ),
            const SizedBox(height: 10),
            Text(feedback,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelOneMission(LearningEvidence evidence) {
    if (widget.mission.id == 'l1_build' ||
        widget.mission.id == 'l1_toy' ||
        widget.mission.id == 'l1_pet' ||
        widget.mission.id == 'l1_cooking') {
      return _houseMission(evidence);
    }
    const buttonAssets = 'assets/image/ingame_buttons';
    const buildAssets = 'assets/image/build_image';
    final header = switch (widget.mission.id) {
      'l1_build' => 'build_my_house_header.png',
      'l1_toy' => 'toy_room_header.png',
      'l1_pet' => 'pet_care_header.png',
      _ => 'cooking_time_header.png',
    };

    return Scaffold(
      body: IllustratedBackground(
        asset: 'assets/image/mission_world_bg.png',
        veilOpacity: 0.12,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(58, 8, 24, 4),
                child: Image.asset(
                  '$buildAssets/$header',
                  height: 86,
                  fit: BoxFit.contain,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          '$buttonAssets/board.png',
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Semantics(
                          button: true,
                          label: 'Back to missions',
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(40),
                            child: Image.asset(
                              '$buttonAssets/back_button.png',
                              width: 62,
                              height: 62,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 78, 28, 30),
                          child: SingleChildScrollView(
                            child: _levelOneContent(evidence),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (step == MissionStep.see)
                Semantics(
                  button: true,
                  label: 'Build It',
                  child: InkWell(
                    onTap: () => setState(() => step = MissionStep.build),
                    child: Image.asset(
                      '$buttonAssets/build_button.png',
                      height: 64,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
              else
                const SizedBox(height: 10),
              _levelOneStepBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _houseMission(LearningEvidence evidence) {
    final p = widget.mission.problem;
    final toyRoom = widget.mission.id == 'l1_toy';
    final petCare = widget.mission.id == 'l1_pet';
    final cookingTime = widget.mission.id == 'l1_cooking';
    final noun = cookingTime
        ? 'vegetables'
        : petCare || toyRoom
            ? 'toys'
            : 'blocks';
    final itemAssets = List.generate(p.answer, (i) {
      if (petCare || cookingTime) {
        final types = cookingTime
            ? HouseActivityPanel.cookingTypes
            : HouseActivityPanel.petTypes;
        final type = i >= p.firstNumber && i - p.firstNumber < _petUsed.length
            ? _petUsed[i - p.firstNumber]
            : i % types.length;
        return 'assets/image/build_image/${cookingTime ? 'cooking time' : 'pet care'}/${types[type]}.png';
      }
      return toyRoom
          ? 'assets/image/build_image/toy room/toy_${i % 8 + 1}.png'
          : 'assets/image/build_image/block.png';
    });
    final resultAsset = cookingTime
        ? 'assets/image/build_image/cooking time/6.png'
        : petCare
            ? 'assets/image/build_image/pet care/${_petUsed.isEmpty ? 'dog' : 'dog_${HouseActivityPanel.petTypes[_petUsed.last]}'}.png'
            : toyRoom
                ? 'assets/image/build_image/toy room/3.png'
                : 'assets/image/build_image/build a house/8.png';
    final illustrated = step == MissionStep.listen ||
        step == MissionStep.build ||
        step == MissionStep.see;
    return Scaffold(
        body: IllustratedBackground(
      asset: 'assets/image/mission_world_bg.png',
      veilOpacity: 0,
      child: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: LayoutBuilder(builder: (context, bounds) {
          final height = bounds.maxHeight < 580 ? 580.0 : bounds.maxHeight;
          final content = SizedBox(
              height: height,
              child: Column(children: [
                SizedBox(
                    height: height * .15,
                    child: Stack(children: [
                      Positioned.fill(
                          child: Padding(
                              padding: const EdgeInsets.fromLTRB(28, 12, 20, 0),
                              child: Image.asset(
                                  cookingTime
                                      ? 'assets/image/build_image/cooking_time_header.png'
                                      : petCare
                                          ? 'assets/image/build_image/pet_care_header.png'
                                          : toyRoom
                                              ? 'assets/image/build_image/toy_room_header.png'
                                              : 'assets/image/build_image/build_my_house_header.png',
                                  fit: BoxFit.contain))),
                      Positioned(
                          left: 12,
                          top: 8,
                          child: Semantics(
                              button: true,
                              label: 'Back to missions',
                              child: InkWell(
                                  onTap: () => Navigator.pop(context),
                                  child: Image.asset(
                                      'assets/image/ingame_buttons/back_button.png',
                                      width: 66,
                                      height: 66)))),
                    ])),
                Expanded(
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
                        child: Stack(children: [
                          Positioned.fill(
                              child: Image.asset(
                                  'assets/image/ingame_buttons/board.png',
                                  fit: BoxFit.fill)),
                          Positioned.fill(
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(22, 18, 22, 18),
                                  child: step == MissionStep.explain
                                      ? AdditionExplanationPanel(
                                          first: p.firstNumber,
                                          added: p.secondNumber,
                                          noun: noun,
                                          itemAssets: itemAssets,
                                          resultAsset: resultAsset,
                                          contextPhrase: cookingTime
                                              ? 'in the soup'
                                              : petCare
                                                  ? 'for the puppy'
                                                  : toyRoom
                                                      ? 'in the box'
                                                      : 'in the house',
                                          ready: evidence.representedAddition &&
                                              evidence.solvedCorrectly,
                                          onBuild: () => setState(
                                              () => step = MissionStep.build),
                                          onSolve: () => setState(
                                              () => step = MissionStep.solve),
                                          onFinish: () =>
                                              _finishExplanation(evidence),
                                        )
                                      : step == MissionStep.solve
                                          ? HouseSolvePanel(
                                              toyRoom: toyRoom,
                                              itemNoun: noun,
                                              autoCount: true,
                                              itemAssets: itemAssets,
                                              first: p.firstNumber,
                                              added: p.secondNumber,
                                              onAnswer: (answer) {
                                                setState(() {
                                                  selectedAnswer = answer;
                                                  if (answer == p.answer) {
                                                    solved = true;
                                                    evidence.solvedCorrectly =
                                                        true;
                                                    feedback =
                                                        'Correct! Now show how you know.';
                                                    step = MissionStep.explain;
                                                  }
                                                });
                                              })
                                          : illustrated
                                              ? HouseActivityPanel(
                                                  toyRoom: toyRoom,
                                                  petCare: petCare,
                                                  cookingTime: cookingTime,
                                                  petUsed: _petUsed,
                                                  onPetAdd: (type) {
                                                    if (built >=
                                                        p.secondNumber) {
                                                      return;
                                                    }
                                                    setState(() {
                                                      _petUsed.add(type);
                                                      built++;
                                                    });
                                                    if (built ==
                                                        p.secondNumber) {
                                                      evidence.representedAddition =
                                                          true;
                                                    }
                                                  },
                                                  view: step.name,
                                                  first: p.firstNumber,
                                                  added: p.secondNumber,
                                                  built: built,
                                                  onAdd: () {
                                                    if (built >=
                                                        p.secondNumber) {
                                                      return;
                                                    }
                                                    setState(() => built++);
                                                    if (built ==
                                                        p.secondNumber) {
                                                      evidence.representedAddition =
                                                          true;
                                                    }
                                                  },
                                                  onBuild: () {
                                                    if (step ==
                                                        MissionStep.listen) {
                                                      evidence.understoodOralProblem =
                                                          true;
                                                    }
                                                    setState(() => step =
                                                        step ==
                                                                MissionStep
                                                                    .build
                                                            ? MissionStep.see
                                                            : MissionStep
                                                                .build);
                                                    if (step ==
                                                        MissionStep.see) {
                                                      evidence.understoodPicture =
                                                          true;
                                                      evidence.identifiedQuantities =
                                                          true;
                                                    }
                                                  },
                                                  onSolve: () => setState(() =>
                                                      step = MissionStep.solve),
                                                )
                                              : SingleChildScrollView(
                                                  child: _levelOneContent(
                                                      evidence)))),
                        ]))),
                SizedBox(
                    height: height * .09,
                    child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                            width: bounds.maxWidth,
                            child: _levelOneStepBar()))),
              ]));
          return bounds.maxHeight < 580
              ? SingleChildScrollView(child: content)
              : content;
        }),
      ))),
    ));
  }

  Widget _levelOneStepBar() {
    const root = 'assets/image/ingame_buttons';
    const displayed = [
      MissionStep.listen,
      MissionStep.build,
      MissionStep.see,
      MissionStep.solve,
      MissionStep.explain,
    ];

    return SizedBox(
      height: 104,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: displayed.map((item) {
          final selected = item == step;
          final name = item.name;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              label: name,
              child: InkWell(
                onTap: () {
                  if ((widget.mission.id == 'l1_build' ||
                          widget.mission.id == 'l1_toy' ||
                          widget.mission.id == 'l1_pet' ||
                          widget.mission.id == 'l1_cooking') &&
                      item == MissionStep.see) {
                    final evidence = LearningTracker.evidenceFor(
                        widget.progress, widget.mission.id);
                    evidence.understoodPicture = true;
                    evidence.identifiedQuantities = true;
                  }
                  setState(() => step = item);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Image.asset(
                    '$root/${name}_${selected ? 'selected' : 'unselect'}.png',
                    height: selected ? 88 : 72,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _levelOneContent(LearningEvidence evidence) {
    final problem = widget.mission.problem;
    final objectAsset = switch (widget.mission.id) {
      'l1_build' => 'block.png',
      'l1_toy' => 'toy.png',
      'l1_pet' => 'bone.png',
      _ => 'apple.png',
    };
    const root = 'assets/image/build_image';

    switch (step) {
      case MissionStep.listen:
        return _levelOnePanel(
          title: 'Listen to the problem',
          child: Column(
            children: [
              const Icon(Icons.volume_up_rounded,
                  size: 62, color: Color(0xFF4E5CE7)),
              const SizedBox(height: 12),
              Text(
                'There are ${problem.firstNumber} ${problem.objectName}. '
                'Then ${problem.secondNumber} more are added. '
                'How many are there altogether?',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.35),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  evidence.understoodOralProblem = true;
                  setState(() => step = MissionStep.see);
                },
                child: const Text('I UNDERSTAND'),
              ),
            ],
          ),
        );
      case MissionStep.see:
        evidence.understoodPicture = true;
        evidence.identifiedQuantities = true;
        return _levelOnePanel(
          title: 'Look at the two groups',
          child: _assetEquation(
            objectAsset,
            problem.firstNumber,
            problem.secondNumber,
          ),
        );
      case MissionStep.build:
        return _levelOnePanel(
          title: 'Tap to combine the groups',
          child: Column(
            children: [
              _assetObjects(objectAsset, problem.firstNumber + built),
              const SizedBox(height: 10),
              Text('$built of ${problem.secondNumber} added',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              InkWell(
                onTap: built < problem.secondNumber
                    ? () {
                        setState(() => built++);
                        if (built == problem.secondNumber) {
                          evidence.representedAddition = true;
                        }
                      }
                    : null,
                child: Image.asset('$root/$objectAsset', height: 82),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: built == problem.secondNumber
                    ? () => setState(() => step = MissionStep.solve)
                    : null,
                child: Text(built == problem.secondNumber
                    ? 'READY TO SOLVE'
                    : 'ADD ${problem.secondNumber - built} MORE'),
              ),
            ],
          ),
        );
      case MissionStep.solve:
        final answers = <int>{
          problem.answer,
          (problem.answer - 1).clamp(0, 20),
          (problem.answer + 2).clamp(0, 20),
          (problem.answer + 4).clamp(0, 20),
        }.toList()
          ..sort();
        return _levelOnePanel(
          title: 'What is the answer?',
          child: Column(
            children: [
              Text('${problem.firstNumber} + ${problem.secondNumber} = ?',
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.2,
                children: answers.map((answer) {
                  return AnswerButton(
                    answer: answer,
                    correct:
                        selectedAnswer == answer && answer == problem.answer,
                    wrong: selectedAnswer == answer && answer != problem.answer,
                    onTap: () => setState(() {
                      selectedAnswer = answer;
                      if (answer == problem.answer) {
                        solved = true;
                        evidence.solvedCorrectly = true;
                        feedback = 'Correct! Now show how you know.';
                        step = MissionStep.explain;
                      } else {
                        feedback = 'Try again. Combine both groups.';
                      }
                    }),
                  );
                }).toList(),
              ),
              if (feedback.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(feedback,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ],
          ),
        );
      case MissionStep.explain:
        return _levelOnePanel(
          title: 'Show me how you know',
          child: Column(
            children: [
              Text(
                '${problem.firstNumber} + ${problem.secondNumber} = ${problem.answer}',
                style:
                    const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              const Text('Choose how you want to explain your answer.'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _explainButton('Build it', evidence),
                  _explainButton('Show pictures', evidence),
                  _explainButton('Show equation', evidence),
                  _explainButton('Explain it', evidence),
                ],
              ),
            ],
          ),
        );
    }
  }

  Widget _levelOnePanel({required String title, required Widget child}) {
    return Column(
      children: [
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        child,
      ],
    );
  }

  Widget _assetEquation(String asset, int first, int second) {
    return Column(
      children: [
        _assetObjects(asset, first),
        const Padding(
          padding: EdgeInsets.all(6),
          child: Text('+',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        ),
        _assetObjects(asset, second),
      ],
    );
  }

  Widget _assetObjects(String asset, int count) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 5,
      runSpacing: 5,
      children: List.generate(
        count,
        (_) => Image.asset('assets/image/build_image/$asset',
            width: 54, height: 54, fit: BoxFit.contain),
      ),
    );
  }

  Widget _steps() {
    final items = [
      (MissionStep.listen, '🎧 Listen'),
      (MissionStep.see, '👀 See'),
      (MissionStep.build, '🧩 Build'),
      (MissionStep.solve, '🔢 Solve'),
      (MissionStep.explain, '🎤 Explain'),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items.map((item) {
        final active = item.$1 == step;
        return ChoiceChip(
          selected: active,
          label: Text(item.$2),
          onSelected: (_) => setState(() => step = item.$1),
        );
      }).toList(),
    );
  }

  Widget _content(dynamic evidence) {
    final p = widget.mission.problem;
    switch (step) {
      case MissionStep.listen:
        return Column(
          children: [
            const Text('🎧', style: TextStyle(fontSize: 52)),
            const Text('Listen to the problem',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 10),
            Text(
              'There are ${p.firstNumber} ${p.objectName}. '
              'Then ${p.secondNumber} more are added. '
              'How many are there altogether?',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                evidence.understoodOralProblem = true;
                setState(() => step = MissionStep.see);
              },
              child: const Text('I Understand →'),
            ),
          ],
        );
      case MissionStep.see:
        evidence.understoodPicture = true;
        evidence.identifiedQuantities = true;
        return Column(
          children: [
            const Text('👀', style: TextStyle(fontSize: 52)),
            const Text('Look at the picture',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 14),
            ObjectGroup(count: p.firstNumber, emoji: p.objectEmoji),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('+',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            ),
            ObjectGroup(count: p.secondNumber, emoji: p.objectEmoji),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => setState(() => step = MissionStep.build),
              child: const Text('Build It →'),
            ),
          ],
        );
      case MissionStep.build:
        return Column(
          children: [
            const Text('🧩', style: TextStyle(fontSize: 52)),
            const Text('Combine the groups',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 14),
            ObjectGroup(count: p.firstNumber + built, emoji: p.objectEmoji),
            const SizedBox(height: 10),
            Text('$built of ${p.secondNumber} added'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: built < p.secondNumber
                      ? () => setState(() => built++)
                      : null,
                  child: const Text('🧩 Build One'),
                ),
                OutlinedButton(
                  onPressed: built == p.secondNumber
                      ? () {
                          evidence.representedAddition = true;
                          setState(() => step = MissionStep.solve);
                        }
                      : null,
                  child: const Text('Ready to Solve →'),
                ),
              ],
            ),
          ],
        );
      case MissionStep.solve:
        final answers = <int>{
          p.answer,
          (p.answer + 2).clamp(0, 20),
          (p.answer - 1).clamp(0, 20),
          (p.answer + 4).clamp(0, 20),
        }.toList();
        answers.sort();
        return Column(
          children: [
            const Text('🔢', style: TextStyle(fontSize: 52)),
            const Text('What is the answer?',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 10),
            Text('${p.firstNumber} + ${p.secondNumber} = ?',
                style:
                    const TextStyle(fontSize: 38, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2,
              children: answers.map((a) {
                return AnswerButton(
                  answer: a,
                  correct: selectedAnswer == a && a == p.answer,
                  wrong: selectedAnswer == a && a != p.answer,
                  onTap: () {
                    setState(() {
                      selectedAnswer = a;
                      if (a == p.answer) {
                        solved = true;
                        evidence.solvedCorrectly = true;
                        feedback = '🎉 Correct! Now show how you know.';
                        step = MissionStep.explain;
                      } else {
                        feedback = '💡 Try again. Put both groups together.';
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );
      case MissionStep.explain:
        return Column(
          children: [
            const Text('🎤', style: TextStyle(fontSize: 52)),
            const Text('Show me how you know',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 8),
            Text('${p.firstNumber} + ${p.secondNumber} = ${p.answer}',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            const Text('Choose an explanation method:'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _explainButton('🧩 Build it', evidence),
                _explainButton('👀 Show pictures', evidence),
                _explainButton('🔢 Show equation', evidence),
                _explainButton('🎤 Explain it', evidence),
              ],
            ),
          ],
        );
    }
  }

  Widget _explainButton(String label, dynamic evidence) {
    return OutlinedButton(
      onPressed: () => _finishExplanation(evidence),
      child: Text(label),
    );
  }

  Future<void> _finishExplanation(dynamic evidence) async {
    evidence.explainedAnswer = true;
    if (!LearningTracker.meetsLevelGoal(levelNumber, evidence)) {
      setState(() {
        feedback = 'Complete the learning steps before finishing.';
      });
      return;
    }
    final firstCompletion =
        widget.progress.completedMissions.add(widget.mission.id);
    widget.progress.earnedBadges.add(widget.mission.badgeId);
    if (levelNumber == 7) {
      widget.progress.earnedBadges.add('math_castle_key');
    }
    if (firstCompletion) widget.progress.stars += 3;
    UnlockManager.update(widget.progress);
    await widget.storage.saveProgress(widget.progress);
    if (mounted) {
      setState(() => feedback = '🏅 Mission complete! Great explanation!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission completed!')),
      );
      Navigator.pop(context, true);
    }
  }
}
