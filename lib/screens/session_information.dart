part of 'session_game.dart';

class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _navy.withValues(alpha: .76),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Center(
              child: Icon(Icons.lock_rounded, size: 72, color: Colors.white),
            ),
          ),
        ),
      );
}

Future<void> _showLockMessage(
        BuildContext context, String title, String message) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.lock_outline_rounded, color: _navy),
        title: Text(title),
        content: Text(message),
        scrollable: true,
        actions: [_dialogButton('OK', () => Navigator.of(context).pop())],
      ),
    );

Future<bool?> _confirmAssessment(BuildContext context, int session,
        CountingTheme theme, SessionDifficulty difficulty) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.assignment_outlined, color: _blue),
        title: Text('Session $session Assessment'),
        content: Text(
          '${difficulty.label} · ${theme.title} was picked at random.\n\n'
          'Your first answer to each question counts toward your score. '
          'Score 75% or higher to pass.',
        ),
        scrollable: true,
        actions: [
          _dialogButton('CANCEL', () => Navigator.of(context).pop(false)),
          SizedBox(
            width: 178,
            height: 47,
            child: _button(
                'START ASSESSMENT', () => Navigator.of(context).pop(true),
                fontSize: 17, depth: 5),
          ),
        ],
      ),
    );

Future<void> _showAssessmentResult(
        BuildContext context,
        int session,
        CountingTheme theme,
        SessionDifficulty difficulty,
        AssessmentAttempt attempt) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          attempt.passed ? Icons.emoji_events_rounded : Icons.replay_rounded,
          color: attempt.passed ? _AnswerFeedback.correct.color : _blue,
          size: 34,
        ),
        title: Text(
            attempt.passed ? 'Assessment passed!' : 'Try the assessment again'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Session $session · ${difficulty.label} · ${theme.title}'),
            const SizedBox(height: 8),
            _BeveledNumber('${attempt.score} / ${attempt.total}', size: 40),
            const SizedBox(height: 8),
            Text(
              attempt.passed
                  ? (session == sessionCount
                      ? 'You passed the final session!'
                      : 'Session ${session + 1} is unlocked.')
                  : 'Score 75% or higher to pass. You can practice or try again.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        scrollable: true,
        actions: [_dialogButton('DONE', () => Navigator.of(context).pop())],
      ),
    );

Future<void> _showGameSettings(
  BuildContext context, {
  required bool narration,
  required ValueChanged<bool> onChanged,
  String? learner,
  SessionDifficulty? defaultDifficulty,
  ValueChanged<SessionDifficulty>? onDifficultyChanged,
  VoidCallback? onChangeName,
}) {
  var enabled = narration;
  var selectedDifficulty = defaultDifficulty;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Settings'),
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (learner != null)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const Icon(Icons.person_outline_rounded, color: _blue),
                  title: Text(learner),
                  subtitle: const Text('Learner profile'),
                ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.volume_up_outlined, color: _blue),
                title: const Text('Voice narration'),
                subtitle: const Text('Read prompts and guides aloud'),
                value: enabled,
                onChanged: (value) {
                  setDialogState(() => enabled = value);
                  onChanged(value);
                },
              ),
              if (onDifficultyChanged != null)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.tune_rounded, color: _blue),
                  title: const Text('Starting difficulty'),
                  trailing: DropdownButton<SessionDifficulty>(
                    value: selectedDifficulty,
                    items: [
                      for (final level in SessionDifficulty.values)
                        DropdownMenuItem(
                            value: level, child: Text(level.label)),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => selectedDifficulty = value);
                      onDifficultyChanged(value);
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          _dialogButton('ABOUT', () => _showGameAbout(dialogContext)),
          if (onChangeName != null)
            _dialogButton('CHANGE NAME', () {
              Navigator.of(dialogContext).pop();
              onChangeName();
            }),
          _dialogButton('DONE', () => Navigator.of(dialogContext).pop()),
        ],
      ),
    ),
  );
}

Future<void> _showGameAbout(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About the Game'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        scrollable: true,
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: SizedBox(
                  width: 150,
                  height: 76,
                  child: _image('$_menuAssets/isla_kwento_logo.png',
                      shadow: false),
                ),
              ),
              const Text(
                'Isla Kwento is an offline Grade 1 math adventure. Practice '
                'counting, comparing and ordering numbers, and solving addition '
                'problems across eight sessions.',
              ),
              const SizedBox(height: 10),
              const Text(
                'Start with House Building. Finish each theme in order, then '
                'pass the assessment to open the next session. The blue book '
                'opens the practice guide whenever you need it.',
              ),
            ],
          ),
        ),
        actions: [_dialogButton('DONE', () => Navigator.of(context).pop())],
      ),
    );
