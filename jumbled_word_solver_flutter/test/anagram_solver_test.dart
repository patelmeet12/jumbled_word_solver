import 'package:flutter_test/flutter_test.dart';
import 'package:jumbled_word_solver/services/anagram_solver.dart';

void main() {
  late AnagramSolver solver;
  final dictionary = [
    'apple',
    'pale',
    'leap',
    'plea',
    'peal',
    'silent',
    'listen',
    'god',
    'dog',
    'cat',
  ];

  setUp(() {
    solver = AnagramSolver();
  });

  test('findMatches returns correct anagrams', () async {
    final matches = await solver.findMatches('leap', dictionary);
    expect(matches, containsAll(['leap', 'pale', 'peal', 'plea']));
    expect(matches.length, 4);
  });

  test('findMatches is case insensitive', () async {
    final matches = await solver.findMatches('LEAP', dictionary);
    expect(matches, containsAll(['leap', 'pale', 'peal', 'plea']));
  });

  test('findMatches returns empty for no match', () async {
    final matches = await solver.findMatches('xyz', dictionary);
    expect(matches, isEmpty);
  });

  test('findMatches respects length', () async {
    // "god" has same letters as "dog" but "good" doesn't match length (if it were in dict)
    final matches = await solver.findMatches('god', dictionary);
    expect(matches, containsAll(['god', 'dog']));
    expect(matches, isNot(contains('good')));
  });
}
