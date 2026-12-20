import 'dart:async';
import 'package:flutter/material.dart';

class HouseSolvePanel extends StatefulWidget {
  final int first, added;
  final bool toyRoom;
  final bool autoCount;
  final String? itemNoun;
  final List<String>? itemAssets;
  final ValueChanged<int> onAnswer;
  const HouseSolvePanel(
      {super.key,
      this.toyRoom = false,
      this.autoCount = false,
      this.itemAssets,
      this.itemNoun,
      required this.first,
      required this.added,
      required this.onAnswer});
  @override
  State<HouseSolvePanel> createState() => _HouseSolvePanelState();
}

class _HouseSolvePanelState extends State<HouseSolvePanel> {
  final List<int> _counted = [];
  Timer? _counter;
  int? _active, _selected;
  String get _noun =>
      widget.itemNoun ??
      (widget.toyRoom || widget.itemAssets != null ? 'toys' : 'blocks');
  int get _total => widget.first + widget.added;

  @override
  void initState() {
    super.initState();
    if (widget.autoCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _replay();
      });
    }
  }

  void _count(int index) {
    setState(() {
      _active = index;
      if (!_counted.contains(index)) _counted.add(index);
    });
  }

  void _replay() {
    _counter?.cancel();
    setState(() {
      _counted.clear();
      _active = null;
    });
    _count(0);
    var index = 1;
    _counter = Timer.periodic(const Duration(milliseconds: 650), (timer) {
      if (index >= _total) {
        timer.cancel();
        return;
      }
      _count(index++);
    });
  }

  @override
  void dispose() {
    _counter?.cancel();
    super.dispose();
  }

  Widget _block(int index, double size) {
    final ordinal = _counted.indexOf(index);
    final active = _active == index;
    return Semantics(
        button: true,
        label:
            'Count ${_noun == 'vegetables' ? 'vegetable' : _noun == 'blocks' ? 'block' : 'toy'} ${index + 1}${ordinal >= 0 ? ", counted as ${ordinal + 1}" : ""}',
        child: InkWell(
            onTap: () {
              _counter?.cancel();
              _count(index);
            },
            borderRadius: BorderRadius.circular(12),
            child: AnimatedScale(
              scale: active ? 1.1 : 1,
              duration: const Duration(milliseconds: 180),
              child: AnimatedContainer(
                  key: ValueKey('count_block_$index'),
                  duration: const Duration(milliseconds: 180),
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFFFFE083)
                          : ordinal >= 0
                              ? const Color(0xFFFFF0BB)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: ordinal >= 0
                              ? const Color(0xFFF2AD22)
                              : Colors.transparent,
                          width: 2),
                      boxShadow: active
                          ? [
                              const BoxShadow(
                                  color: Color(0x88FFD54F), blurRadius: 12)
                            ]
                          : []),
                  child: Stack(children: [
                    Positioned.fill(
                        child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(widget.itemAssets != null
                                ? widget.itemAssets![index]
                                : widget.toyRoom
                                    ? 'assets/image/build_image/toy room/toy_${index % 8 + 1}.png'
                                    : 'assets/image/build_image/block.png'))),
                    if (ordinal >= 0)
                      Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF4D4AD9),
                                  shape: BoxShape.circle),
                              child: Text('${ordinal + 1}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900)))),
                  ])),
            )));
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final h = bounds.maxHeight;
        final size = (bounds.maxWidth * .145).clamp(0.0, h * .085);
        Widget group(int start, int count) => SizedBox(
            width: bounds.maxWidth * .37,
            child: Center(
                child: SizedBox(
                    width: size * 2 + bounds.maxWidth * .025,
                    child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: bounds.maxWidth * .025,
                        runSpacing: 8,
                        children: List.generate(
                            count, (i) => _block(start + i, size))))));
        final answers = [_total, _total + 1, _total + 2, _total - 1];
        return Stack(alignment: Alignment.topCenter, children: [
          Positioned(
              top: h * .16,
              left: 0,
              right: 0,
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Expanded(child: group(0, widget.first)),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text('+',
                        style: TextStyle(
                            fontSize: 32, fontWeight: FontWeight.w900))),
                Expanded(child: group(widget.first, widget.added)),
              ])),
          Positioned(
              top: h * .36,
              left: 0,
              right: 0,
              child: Text('Let’s count the $_noun in total',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: bounds.maxWidth < 350 ? 18 : 22,
                      fontWeight: FontWeight.w700))),
          Positioned(
              top: h * .44,
              left: 0,
              right: 0,
              child: Text('${widget.first}  +  ${widget.added}  =  ?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 40, fontWeight: FontWeight.w900))),
          Positioned(
              top: h * .54,
              left: 0,
              right: 0,
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                            _counted.isEmpty
                                ? 'Tap each ${_noun == 'vegetables' ? 'vegetable' : _noun == 'blocks' ? 'block' : 'toy'}'
                                : '${_counted.length} $_noun counted',
                            key: const ValueKey('house_count_status'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        TextButton.icon(
                            onPressed: _replay,
                            icon: const Icon(Icons.replay, size: 18),
                            label: const Text('Count again')),
                      ]))),
          Positioned(
              top: h * .62,
              left: 0,
              right: 0,
              child: Text(
                  _selected != null && _selected != _total
                      ? 'Try again. Tap the $_noun to count.'
                      : '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFFAF3627), fontWeight: FontWeight.w700))),
          Positioned(
              top: h * .70,
              bottom: h * .06,
              left: 4,
              right: 4,
              child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: answers.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 10,
                      mainAxisExtent: (h * .24 - 10) / 2),
                  itemBuilder: (context, index) {
                    final answer = answers[index];
                    final wrong = _selected == answer && answer != _total;
                    return OutlinedButton(
                        key: ValueKey('house_answer_$answer'),
                        style: OutlinedButton.styleFrom(
                            backgroundColor:
                                wrong ? const Color(0xFFFFE3DC) : Colors.white,
                            foregroundColor: Colors.black,
                            side: BorderSide(
                                color: wrong ? Colors.red : Colors.black,
                                width: 2),
                            shape: const StadiumBorder()),
                        onPressed: () {
                          setState(() => _selected = answer);
                          widget.onAnswer(answer);
                        },
                        child: Text('$answer',
                            style: const TextStyle(fontSize: 30)));
                  })),
        ]);
      });
}
