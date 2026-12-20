import 'dart:math';

import 'listening_problem.dart';

class ListeningProblemGenerator {
  final Random random;

  ListeningProblemGenerator({Random? random}) : random = random ?? Random();

  ListeningProblem create({
    required int round,
    required String objectName,
    required String storyPlace,
    ListeningProblem? previous,
    String arrivalAction = 'arrive',
    int? answerChoiceCount,
  }) {
    final maxPart = round <= 2 ? 3 : (round <= 4 ? 4 : 5);
    var first = 1 + random.nextInt(maxPart);
    var added = 1 + random.nextInt(maxPart);
    while (first + added > 10 ||
        (previous != null &&
            first == previous.first &&
            added == previous.added)) {
      first = 1 + random.nextInt(maxPart);
      added = 1 + random.nextInt(maxPart);
    }
    final answer = first + added;
    final choiceCount = answerChoiceCount ?? (round <= 2 ? 3 : 4);
    assert(choiceCount >= 1 && choiceCount <= 10);
    final choices = <int>{answer};
    for (var distance = 1; choices.length < choiceCount; distance++) {
      if (answer - distance > 0) choices.add(answer - distance);
      if (choices.length < choiceCount && answer + distance <= 10) {
        choices.add(answer + distance);
      }
    }
    final shuffled = choices.toList()..shuffle(random);
    return ListeningProblem(
      first: first,
      added: added,
      choices: shuffled,
      narration: 'At $storyPlace, there are $first $objectName. '
          '$added more $arrivalAction. How many $objectName are there altogether?',
    );
  }
}
