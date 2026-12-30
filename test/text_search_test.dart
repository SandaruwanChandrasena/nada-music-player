import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/core/search/text_search.dart';

void main() {
  test('ignores upper and lower case', () {
    expect(textMatchesQuery('Master Sir', 'mAsTeR'), isTrue);
  });

  test('ignores extra spaces', () {
    expect(textMatchesQuery('Master Sir', '  master    sir  '), isTrue);
  });

  test('an empty search matches everything', () {
    expect(textMatchesQuery('Master Sir', '   '), isTrue);
  });

  test('finds words in any order', () {
    expect(textMatchesQuery('Song of Love', 'love song'), isTrue);
  });

  test('every word must be there', () {
    expect(textMatchesQuery('Song of Love', 'love rain'), isFalse);
  });

  test('finds words typed without a space', () {
    expect(textMatchesQuery('Dampata Handawe', 'dampatahandawe'), isTrue);
  });

  test('symbols count as spaces', () {
    expect(textMatchesQuery('my_new-song.final', 'new song final'), isTrue);
  });

  test('finds Sinhala words', () {
    expect(textMatchesQuery('නාද ගීතය', 'ගීත'), isTrue);
  });

  test('ignores invisible joiners in Sinhala letters', () {
    // \u200D is an invisible join mark.
    expect(textMatchesQuery('ශ්\u200Dරී ලංකා', 'ශ්රී'), isTrue);
  });
}