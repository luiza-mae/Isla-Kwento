import 'package:flutter/material.dart';

class LevelHeader extends StatelessWidget {
  final int level;
  final int stars;
  final String goal;

  const LevelHeader({
    super.key,
    required this.level,
    required this.stars,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              child: Text('👧', style: TextStyle(fontSize: 30)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, Learner!',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          )),
                  Text('Level $level • $goal',
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Text('$stars ⭐',
                style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
