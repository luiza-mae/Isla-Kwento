import 'package:flutter/material.dart' hide Badge;
import '../models/badge.dart';

class BadgeCard extends StatelessWidget {
  final Badge badge;
  final bool earned;

  const BadgeCard({
    super.key,
    required this.badge,
    required this.earned,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(badge.emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(badge.name,
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                  Text(badge.description),
                ],
              ),
            ),
            Text(earned ? '✓' : '🔒',
                style: TextStyle(
                  fontSize: 22,
                  color: earned ? Colors.green : Colors.grey,
                )),
          ],
        ),
      ),
    );
  }
}
