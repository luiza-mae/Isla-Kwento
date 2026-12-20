import 'dart:math';

import 'package:flutter/material.dart';

import '../models/learner_progress.dart';
import '../services/storage_service.dart';
import '../widgets/object_group.dart';
import '../widgets/illustrated_background.dart';

class MathCastleScreen extends StatefulWidget {
  final LearnerProgress progress;
  final StorageService storage;

  const MathCastleScreen({
    super.key,
    required this.progress,
    required this.storage,
  });

  @override
  State<MathCastleScreen> createState() => _MathCastleScreenState();
}

class _MathCastleScreenState extends State<MathCastleScreen> {
  static const challenges = [
    ('🚗', 'cars in the parking area', 9, 8),
    ('⭐', 'stars in the sky', 8, 7),
    ('🪙', 'coins in the game', 9, 6),
    ('🍎', 'apples in the market', 7, 8),
  ];

  late final (String, String, int, int) challenge;
  int step = 0;
  bool complete = false;

  String get emoji => challenge.$1;
  String get objectName => challenge.$2;
  int get first => challenge.$3;
  int get second => challenge.$4;
  int get answer => first + second;

  @override
  void initState() {
    super.initState();
    challenge = challenges[Random().nextInt(challenges.length)];
  }

  Future<void> _finish() async {
    if (!widget.progress.earnedBadges.contains('math_mission_master')) {
      widget.progress.stars += 5;
    }
    widget.progress.earnedBadges.add('math_mission_master');
    await widget.storage.saveProgress(widget.progress);
    if (mounted) setState(() => complete = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏰 Math Castle')),
      body: IllustratedBackground(
        asset: 'assets/image/math_castle_bg.png',
        veilOpacity: 0.28,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text('🏰',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 80)),
            Text(
              complete ? 'YOU DID IT, MATH HERO!' : 'Final Challenge',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 18),
            if (!complete) _challengeStep() else _reward(),
          ],
        ),
      ),
    );
  }

  Widget _challengeStep() {
    switch (step) {
      case 0:
        return _stage(
          '🎧 Listen & Understand',
          'There are $first $objectName. $second more arrive. '
              'How many are there altogether?',
          'I understand the story',
        );
      case 1:
        return Column(children: [
          const Text('👀 Represent', style: _heading),
          const SizedBox(height: 12),
          ObjectGroup(count: first, emoji: emoji),
          const Text('+',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
          ObjectGroup(count: second, emoji: emoji),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => step++),
            child: const Text('I combined both groups'),
          ),
        ]);
      case 2:
        final options = {answer, answer - 1, answer + 2, answer + 3}.toList()
          ..sort();
        return Column(children: [
          const Text('🔢 Solve', style: _heading),
          Text('$first + $second = ?',
              style:
                  const TextStyle(fontSize: 38, fontWeight: FontWeight.w900)),
          Wrap(
            spacing: 10,
            children: options
                .map((value) => FilledButton.tonal(
                      onPressed: () {
                        if (value == answer) {
                          setState(() => step++);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Try combining both groups again.')),
                          );
                        }
                      },
                      child: Text('$value'),
                    ))
                .toList(),
          ),
        ]);
      default:
        return Column(children: [
          const Text('🎤 Explain', style: _heading),
          const SizedBox(height: 10),
          Text('I had $first and added $second more, so I have $answer.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _finish,
            icon: const Icon(Icons.record_voice_over),
            label: const Text('That is how I know'),
          ),
        ]);
    }
  }

  Widget _stage(String title, String body, String action) => Column(children: [
        Text(title, style: _heading),
        const SizedBox(height: 10),
        Text(body,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: () => setState(() => step++), child: Text(action)),
      ]);

  Widget _reward() => Card(
        color: const Color(0xFFFFF2B8),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            Image.asset('assets/image/reward_badges.png', height: 170),
            const Text('🎉🏆✨', style: TextStyle(fontSize: 42)),
            const Text('Math Mission Master Badge', style: _heading),
            const SizedBox(height: 8),
            const Text('The castle opens!'),
          ]),
        ),
      );

  static const _heading = TextStyle(fontWeight: FontWeight.w900, fontSize: 20);
}
