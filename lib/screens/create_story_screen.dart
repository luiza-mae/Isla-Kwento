import 'package:flutter/material.dart';

import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import '../widgets/illustrated_background.dart';

class CreateStoryScreen extends StatefulWidget {
  final LearnerProgress progress;
  final StorageService storage;

  const CreateStoryScreen({
    super.key,
    required this.progress,
    required this.storage,
  });

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  static const worlds = [
    '🍳 Cooking',
    '🚗 Cars',
    '🏠 Home',
    '🐶 Pets',
    '🧱 Building',
    '🛍️ Market',
    '🎮 Gaming',
    '🚀 Space',
    '🏫 School',
  ];
  static const objects = [
    '🍎 apples',
    '🍕 pizzas',
    '🧸 toys',
    '🚗 cars',
    '🪙 coins',
    '⭐ stars',
    '🧱 blocks',
    '🐶 treats',
  ];

  String world = worlds[6];
  String object = objects[4];
  int first = 8;
  int second = 7;
  int? selectedAnswer;
  bool explained = false;
  bool saved = false;

  int get sum => first + second;

  Future<void> _complete() async {
    if (selectedAnswer != sum || !explained || saved) return;
    final firstCompletion =
        widget.progress.completedMissions.add('l8_created_story');
    widget.progress.earnedBadges.add('story_creator');
    widget.progress.castleUnlocked = true;
    if (firstCompletion) widget.progress.stars += 3;
    await widget.storage.saveProgress(widget.progress);
    if (!mounted) return;
    setState(() => saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Story complete! Math Castle unlocked.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final validNumbers = sum <= 20;
    final answers =
        {sum, (sum - 1).clamp(0, 20), (sum + 2).clamp(0, 20)}.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('✨ Build Your Own World')),
      body: IllustratedBackground(
        asset: 'assets/image/story_workshop_bg.png',
        veilOpacity: 0.34,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('1. Choose your world', style: _heading),
            DropdownButtonFormField<String>(
              initialValue: world,
              items: worlds
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (value) => setState(() => world = value!),
            ),
            const SizedBox(height: 18),
            const Text('2. Choose your objects', style: _heading),
            DropdownButtonFormField<String>(
              initialValue: object,
              items: objects
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (value) => setState(() => object = value!),
            ),
            const SizedBox(height: 18),
            const Text('3. Choose two numbers', style: _heading),
            _numberSlider(first, (value) => first = value),
            _numberSlider(second, (value) => second = value),
            if (!validNumbers)
              const Text(
                'Choose another number. The total must be 20 or less.',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            if (validNumbers) ...[
              const SizedBox(height: 18),
              const Text('4. Create the story', style: _heading),
              Card(
                color: const Color(0xFFF5EFFF),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'In $world, I have $first $object. I get $second more. '
                    'How many do I have altogether?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('5. Solve', style: _heading),
              Text('$first + $second = ?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w900)),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                children: answers.map((answer) {
                  return ChoiceChip(
                    label: Text('$answer'),
                    selected: selectedAnswer == answer,
                    onSelected: (_) => setState(() => selectedAnswer = answer),
                  );
                }).toList(),
              ),
              if (selectedAnswer != null && selectedAnswer != sum)
                const Text('Try again. Combine both groups.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red)),
              if (selectedAnswer == sum) ...[
                const SizedBox(height: 18),
                const Text('6. Explain', style: _heading),
                CheckboxListTile(
                  value: explained,
                  onChanged: (value) =>
                      setState(() => explained = value ?? false),
                  title: Text(
                    'I had $first and added $second more, so I have $sum.',
                  ),
                  subtitle: const Text('This shows how I found my answer.'),
                ),
                FilledButton.icon(
                  onPressed: explained && !saved ? _complete : null,
                  icon: Icon(saved ? Icons.check : Icons.castle),
                  label:
                      Text(saved ? 'Math Castle Unlocked!' : 'Finish My Story'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _numberSlider(int value, ValueSetter<int> update) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            min: 1,
            max: 20,
            divisions: 19,
            value: value.toDouble(),
            label: '$value',
            onChanged: (next) => setState(() {
              update(next.round());
              selectedAnswer = null;
              explained = false;
            }),
          ),
        ),
        SizedBox(width: 30, child: Text('$value', style: _heading)),
      ],
    );
  }

  static const _heading = TextStyle(fontWeight: FontWeight.w900, fontSize: 19);
}
