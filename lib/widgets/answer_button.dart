import 'package:flutter/material.dart';

class AnswerButton extends StatelessWidget {
  final int answer;
  final VoidCallback onTap;
  final bool correct;
  final bool wrong;

  const AnswerButton({
    super.key,
    required this.answer,
    required this.onTap,
    this.correct = false,
    this.wrong = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: correct
            ? Colors.green.shade50
            : wrong
                ? Colors.red.shade50
                : Colors.white,
        side: BorderSide(
          color: correct
              ? Colors.green
              : wrong
                  ? Colors.red
                  : Colors.grey.shade300,
          width: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: Text('$answer',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
    );
  }
}
