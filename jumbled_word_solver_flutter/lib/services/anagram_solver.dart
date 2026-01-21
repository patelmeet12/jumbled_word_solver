class AnagramSolver {
  Future<List<String>> findMatches(
    String inputWord,
    List<String> dictionary,
  ) async {
    if (inputWord.isEmpty || dictionary.isEmpty) return [];

    final String cleanedInput = inputWord.toLowerCase().trim();
    if (cleanedInput.isEmpty) return [];
    final Map<String, int> inputFreq = _getCharFrequency(cleanedInput);
    final int inputLength = cleanedInput.length;

    final List<String> matches = [];
    for (final word in dictionary) {
      if (word.length != inputLength) continue;

      final String candidate = word.toLowerCase();

      final Map<String, int> candidateFreq = _getCharFrequency(candidate);

      if (_mapsEqual(inputFreq, candidateFreq)) {
        matches.add(word);
      }
    }

    matches.sort();
    return matches.toSet().toList()..sort();
  }

  Map<String, int> _getCharFrequency(String word) {
    final Map<String, int> map = {};
    for (int i = 0; i < word.length; i++) {
      final char = word[i];
      map[char] = (map[char] ?? 0) + 1;
    }
    return map;
  }

  bool _mapsEqual(Map<String, int> map1, Map<String, int> map2) {
    if (map1.length != map2.length) return false;
    for (final key in map1.keys) {
      if (map1[key] != map2[key]) return false;
    }
    return true;
  }
}
