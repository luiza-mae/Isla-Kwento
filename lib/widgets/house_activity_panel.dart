import 'package:flutter/material.dart';

/// The illustrated Listen, Build and See activity for the house mission.
class HouseActivityPanel extends StatelessWidget {
  final String view;
  final bool toyRoom, petCare, cookingTime;
  final List<int> petUsed;
  final ValueChanged<int>? onPetAdd;
  final int first, added, built;
  final VoidCallback onAdd, onBuild, onSolve;
  const HouseActivityPanel(
      {super.key,
      required this.view,
      this.toyRoom = false,
      this.petCare = false,
      this.cookingTime = false,
      this.petUsed = const [],
      this.onPetAdd,
      required this.first,
      required this.added,
      required this.built,
      required this.onAdd,
      required this.onBuild,
      required this.onSolve});

  static const root = 'assets/image/build_image';
  static const cookingTypes = [
    'carrot',
    'cabbage',
    'potato',
    'tomato',
    'union'
  ];
  static const cookingPotFrames = [5, 2, 3, 4, 1];
  String get _potAsset => view == 'listen' || petUsed.isEmpty
      ? '$root/cooking time/empty.png'
      : built == added
          ? '$root/cooking time/6.png'
          : '$root/cooking time/${cookingPotFrames[petUsed.last]}.png';
  List<String> get _itemTypes => cookingTime ? cookingTypes : petTypes;
  String get _noun => cookingTime
      ? 'vegetables'
      : petCare || toyRoom
          ? 'toys'
          : 'blocks';
  static const petTypes = ['bone', 'ball', 'rope', 'plate'];
  int _petType(int index) => index >= first && index - first < petUsed.length
      ? petUsed[index - first]
      : index % _itemTypes.length;
  String get _dogAsset => view == 'listen' || petUsed.isEmpty
      ? '$root/pet care/dog.png'
      : '$root/pet care/dog_${petTypes[petUsed.last]}.png';
  String _petAsset(int type) => cookingTime
      ? '$root/cooking time/${cookingTypes[type]}.png'
      : '$root/pet care/${petTypes[type]}.png';
  String _toyAsset(int index) => '$root/toy room/toy_${index % 8 + 1}.png';
  Widget _blocks(double size, [int index = 0]) => Image.asset(
      petCare || cookingTime
          ? _petAsset(_petType(index))
          : toyRoom
              ? _toyAsset(index)
              : '$root/block.png',
      width: size,
      height: size,
      fit: BoxFit.contain);

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final h = bounds.maxHeight;
        if (view == 'see') return _seePanel(bounds);
        final building = view == 'build';
        final seeing = view == 'see';
        final finished = built == added;
        final size = bounds.maxWidth * .27;
        final stage = toyRoom
            ? view == 'listen'
                ? 1
                : 1 + (2 * built / (added > 0 ? added : 1)).round().clamp(0, 2)
            : view == 'listen'
                ? first.clamp(1, 7)
                : 1 + (7 * built / (added > 0 ? added : 1)).round().clamp(0, 7);
        final scene = SizedBox(
          key: const ValueKey('house_foundation'),
          width: bounds.maxWidth * .72,
          height: h * .30,
          child: petCare || cookingTime
              ? TweenAnimationBuilder<double>(
                  key: ValueKey(cookingTime ? _potAsset : _dogAsset),
                  tween: Tween(begin: .88, end: 1),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Image.asset(cookingTime ? _potAsset : _dogAsset,
                      semanticLabel: cookingTime
                          ? 'Cooking pot with your vegetables'
                          : 'Puppy playing with your chosen toy',
                      fit: BoxFit.contain),
                )
              : TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 1, end: stage),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.linear,
                  builder: (context, frame, child) => SizedBox(
                    key: const ValueKey('house_mascot'),
                    child: Image.asset(
                        toyRoom
                            ? '$root/toy room/$frame.png'
                            : '$root/build a house/$frame.png',
                        key: frame == (toyRoom ? 3 : 8)
                            ? const ValueKey('finished_house')
                            : ValueKey('house_stage_$frame'),
                        semanticLabel: toyRoom
                            ? 'Toy box filling stage $frame of 3'
                            : 'House construction stage $frame of 8',
                        fit: BoxFit.contain,
                        gaplessPlayback: true),
                  ),
                ),
        );
        Widget button(String label, VoidCallback action) => Semantics(
            button: true,
            label: label,
            child: InkWell(
                onTap: action,
                borderRadius: BorderRadius.circular(60),
                child: label == 'Build It'
                    ? Image.asset(
                        'assets/image/ingame_buttons/build_button.png',
                        width: bounds.maxWidth * .86,
                        height: h * .15,
                        fit: BoxFit.contain)
                    : FilledButton(onPressed: action, child: Text(label))));
        return Stack(alignment: Alignment.topCenter, children: [
          if (building || seeing)
            Positioned(
                top: h * .07,
                child: Text(
                    building
                        ? cookingTime
                            ? 'Vegetables Used'
                            : petCare || toyRoom
                                ? 'Toys Used'
                                : 'Block Use'
                        : 'See the blocks together',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800))),
          if (building)
            Positioned(
                top: h * .14,
                left: 12,
                right: 12,
                child: Semantics(
                    label: '$built of $added $_noun used',
                    child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: List.generate(
                            built,
                            (index) => TweenAnimationBuilder<double>(
                                key: ValueKey('used_house_block_$index'),
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutBack,
                                builder: (context, scale, child) =>
                                    Transform.scale(scale: scale, child: child),
                                child: _blocks(
                                    bounds.maxWidth * .14, first + index)))))),
          Positioned(
              top: h * (building ? .31 : .12),
              child: building
                  ? DragTarget<int>(
                      onWillAcceptWithDetails: (details) =>
                          !finished &&
                          (petCare || cookingTime
                              ? details.data >= 0 &&
                                  details.data < _itemTypes.length
                              : details.data == 1),
                      onAcceptWithDetails: (details) {
                        if (petCare || cookingTime) {
                          onPetAdd?.call(details.data);
                        } else {
                          onAdd();
                        }
                      },
                      builder: (context, candidates, rejected) => AnimatedScale(
                          scale: candidates.isEmpty ? 1 : 1.08,
                          duration: const Duration(milliseconds: 180),
                          child: scene))
                  : scene),
          Positioned(
              top: h * (building ? .64 : .44),
              left: 8,
              right: 8,
              child: Text(
                  building
                      ? finished
                          ? cookingTime
                              ? 'Great cooking! Your soup is ready.'
                              : petCare
                                  ? 'Great job! The puppy loves its toys.'
                                  : toyRoom
                                      ? 'Great job! Your toy box is ready.'
                                      : 'Great building! Your house is ready.'
                          : cookingTime
                              ? 'Drag a vegetable into the pot'
                              : petCare
                                  ? 'Drag a toy to the puppy'
                                  : toyRoom
                                      ? 'Drag the toy into the box'
                                      : 'Drag the block'
                      : seeing
                          ? '$first + $added = ${first + added} blocks'
                          : cookingTime
                              ? 'Start with $first vegetables. Add $added\nmore vegetables to make soup.'
                              : petCare
                                  ? 'The puppy has $first toys. Give it $added\nmore toys to play with.'
                                  : toyRoom
                                      ? 'The box has $first toys. Add $added\nmore toys to fill the box.'
                                      : 'The house has $first blocks. Add $added\nmore blocks to finish the house.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: bounds.maxWidth < 350 ? 18 : 22,
                      height: 1.35,
                      fontWeight:
                          building ? FontWeight.w500 : FontWeight.w700))),
          if (!building)
            Positioned(
                top: h * .56,
                child: button(
                    seeing && finished ? 'Ready to Solve' : 'Build It',
                    seeing && finished ? onSolve : onBuild)),
          if (building || !finished)
            Positioned(
                top: building ? null : h * .79,
                bottom: building ? h * .035 + 48 : null,
                child: building && !finished && (petCare || cookingTime)
                    ? _petTray(bounds.maxWidth)
                    : building && !finished
                        ? Semantics(
                            button: true,
                            label: toyRoom
                                ? 'Add one toy. Drag to the box or tap.'
                                : 'Add one block. Drag to the foundation or tap.',
                            child: Draggable<int>(
                                data: 1,
                                maxSimultaneousDrags: 1,
                                feedback: Material(
                                    color: Colors.transparent,
                                    child: _blocks(size, first + built)),
                                childWhenDragging:
                                    SizedBox(width: size, height: size),
                                child: GestureDetector(
                                    onTap: onAdd,
                                    child: _blocks(size, first + built))))
                        : building
                            ? button(
                                cookingTime
                                    ? 'See My Soup'
                                    : petCare || toyRoom
                                        ? 'See My Toys'
                                        : 'See My House',
                                onBuild)
                            : _blocks(size)),
          if (building)
            Positioned(
                bottom: h * .035,
                child: Text('${added - built}',
                    key: const ValueKey('remaining_house_blocks'),
                    style: const TextStyle(
                        fontSize: 32,
                        height: 1.25,
                        fontWeight: FontWeight.w900))),
        ]);
      });

  Widget _petTray(double width) {
    final size = width * (cookingTime ? .15 : .18);
    return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_itemTypes.length, (type) {
          Widget toy() => Image.asset(_petAsset(type),
              width: size, height: size, fit: BoxFit.contain);
          return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                  button: true,
                  label: cookingTime
                      ? 'Add ${cookingTypes[type] == 'union' ? 'onion' : cookingTypes[type]} to the pot'
                      : 'Give the puppy a ${petTypes[type]}',
                  child: Draggable<int>(
                      key: ValueKey(cookingTime
                          ? 'cooking_${cookingTypes[type]}'
                          : 'pet_toy_${petTypes[type]}'),
                      data: type,
                      maxSimultaneousDrags: 1,
                      feedback:
                          Material(color: Colors.transparent, child: toy()),
                      childWhenDragging: SizedBox(width: size, height: size),
                      child: InkWell(
                          onTap: () => onPetAdd?.call(type), child: toy()))));
        }));
  }

  Widget _seePanel(BoxConstraints bounds) {
    final h = bounds.maxHeight;
    final blockSize = (bounds.maxWidth * .14).clamp(0.0, h * .08);
    Widget group(int count, String name, int start) => Semantics(
        label: '$count $_noun',
        child: SizedBox(
            key: ValueKey(name),
            width: bounds.maxWidth * .36,
            child: Wrap(
                alignment: WrapAlignment.center,
                spacing: bounds.maxWidth * .035,
                runSpacing: 8,
                children: List.generate(
                    count, (i) => _blocks(blockSize, start + i)))));
    return Stack(alignment: Alignment.topCenter, children: [
      Positioned(
          top: h * .16,
          left: 0,
          right: 0,
          child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              builder: (context, value, child) =>
                  Opacity(opacity: value, child: child),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                group(first, 'see_first_blocks', 0),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('+',
                        style: TextStyle(
                            fontSize: 32, fontWeight: FontWeight.w900))),
                group(added, 'see_added_blocks', first),
              ]))),
      Positioned(
          top: h * .35,
          left: 4,
          right: 4,
          child: Text(
              cookingTime
                  ? 'How many vegetables did you\nuse to make this soup?'
                  : petCare
                      ? 'How many toys does\nthe puppy have now?'
                      : toyRoom
                          ? 'How many toys did you put\nin the box?'
                          : 'How many blocks did you use to\nbuild this house',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: bounds.maxWidth < 350 ? 18 : 22,
                  height: 1.35,
                  fontWeight: FontWeight.w700))),
      Positioned(
          top: h * .49,
          bottom: h * .16,
          left: bounds.maxWidth * .07,
          right: bounds.maxWidth * .07,
          child: TweenAnimationBuilder<double>(
              tween: Tween(begin: .9, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Image.asset(
                  cookingTime
                      ? _potAsset
                      : petCare
                          ? _dogAsset
                          : toyRoom
                              ? '$root/toy room/3.png'
                              : '$root/build a house/8.png',
                  key: const ValueKey('finished_house'),
                  semanticLabel: cookingTime
                      ? 'Your cooked soup'
                      : petCare
                          ? 'Puppy with its toy'
                          : toyRoom
                              ? 'Filled toy box'
                              : 'Finished brick house',
                  fit: BoxFit.contain))),
      Positioned(
          bottom: 0,
          left: bounds.maxWidth * .17,
          right: bounds.maxWidth * .17,
          height: h * .105,
          child: Semantics(
              button: true,
              label: "Let's Count",
              child: InkWell(
                  onTap: onSolve,
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset('$root/lets count.png',
                      fit: BoxFit.contain, excludeFromSemantics: true)))),
    ]);
  }
}
