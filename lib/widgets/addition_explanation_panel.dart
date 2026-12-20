import 'package:flutter/material.dart';

class AdditionExplanationPanel extends StatefulWidget {
  final int first, added;
  final String noun, contextPhrase, resultAsset;
  final List<String> itemAssets;
  final bool ready;
  final VoidCallback onFinish, onBuild, onSolve;
  const AdditionExplanationPanel(
      {super.key,
      required this.first,
      required this.added,
      required this.noun,
      required this.contextPhrase,
      required this.resultAsset,
      required this.itemAssets,
      required this.ready,
      required this.onFinish,
      required this.onBuild,
      required this.onSolve});
  @override
  State<AdditionExplanationPanel> createState() =>
      _AdditionExplanationPanelState();
}

class _AdditionExplanationPanelState extends State<AdditionExplanationPanel> {
  bool? _combined;
  bool _finishing = false;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final p = widget;
        final total = p.first + p.added;
        return SingleChildScrollView(
            child: Column(children: [
          const SizedBox(height: 14),
          const Text('Show how you know',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF423098))),
          SizedBox(
              height: bounds.maxHeight * .23,
              child: Image.asset(p.resultAsset, fit: BoxFit.contain)),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFEDB0),
                  borderRadius: BorderRadius.circular(22)),
              child: Text('${p.first} + ${p.added} = $total',
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          Text(
              'I started with ${p.first} ${p.noun} and added ${p.added} more.\n'
              'Now there are $total ${p.noun} ${p.contextPhrase}.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 17, height: 1.4, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: List.generate(
                  p.itemAssets.length,
                  (i) => Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: i < p.first
                              ? const Color(0xFFDCEAFF)
                              : const Color(0xFFFFEBC3),
                          borderRadius: BorderRadius.circular(10)),
                      child: Image.asset(p.itemAssets[i],
                          width: (bounds.maxWidth * .09).clamp(24.0, 45.0),
                          height: 40,
                          fit: BoxFit.contain)))),
          const SizedBox(height: 16),
          if (!p.ready) ...[
            const Text('Build both groups and solve the problem first.',
                textAlign: TextAlign.center),
            Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
              OutlinedButton(
                  onPressed: p.onBuild, child: const Text('Go to Build')),
              OutlinedButton(
                  onPressed: p.onSolve, child: const Text('Go to Solve')),
            ]),
          ] else ...[
            const Text('What did you do to find the total?',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final correct in [true, false])
              Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                          key: ValueKey(correct
                              ? 'explain_combine'
                              : 'explain_take_away'),
                          style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.all(12),
                              backgroundColor: _combined == correct
                                  ? correct
                                      ? const Color(0xFFDBF3CE)
                                      : const Color(0xFFFFE3DC)
                                  : Colors.white,
                              side: BorderSide(
                                  color: _combined == correct
                                      ? correct
                                          ? Colors.green
                                          : Colors.red
                                      : const Color(0xFF7165D4)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18))),
                          onPressed: _finishing
                              ? null
                              : () => setState(() => _combined = correct),
                          child: Text(
                              correct
                                  ? 'I put both groups together.'
                                  : 'I took some away.',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700))))),
            if (_combined != null)
              Text(
                  _combined!
                      ? 'Yes! Putting groups together means addition.'
                      : 'Try again. We added more to the first group.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: _combined!
                          ? Colors.green.shade800
                          : Colors.red.shade800)),
            const SizedBox(height: 10),
            FilledButton.icon(
                key: const ValueKey('finish_explanation'),
                onPressed: _combined == true && !_finishing
                    ? () {
                        setState(() => _finishing = true);
                        p.onFinish();
                      }
                    : null,
                icon: const Icon(Icons.star_rounded),
                label: const Text('Finish Mission')),
          ],
          const SizedBox(height: 16),
        ]));
      });
}
