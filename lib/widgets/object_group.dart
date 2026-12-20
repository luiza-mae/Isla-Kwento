import 'package:flutter/material.dart';

class ObjectGroup extends StatelessWidget {
  final int count;
  final String emoji;

  const ObjectGroup({
    super.key,
    required this.count,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: List.generate(
        count,
        (index) => Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
  }
}
