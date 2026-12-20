import 'package:flutter/material.dart';
import '../models/mission.dart';

class MissionCard extends StatelessWidget {
  final Mission mission;
  final bool completed;
  final VoidCallback onTap;

  const MissionCard({
    super.key,
    required this.mission,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(mission.icon, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 6),
              Text(mission.title,
                  style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(mission.description,
                  style: TextStyle(color: Colors.grey.shade700)),
              const Spacer(),
              if (completed)
                const Text('✓ Completed',
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
