class ListeningProblem {
  final int first;
  final int added;
  final List<int> choices;
  final String narration;

  const ListeningProblem({
    required this.first,
    required this.added,
    required this.choices,
    required this.narration,
  });

  int get answer => first + added;
}
