// Helpers for search. Plain Dart.
// They work for English and Sinhala letters.

// Makes text ready to compare:
// - removes invisible join marks (Sinhala letters can have them)
// - lower case
// - symbols like - _ . become spaces (letters, numbers and Sinhala signs stay)
// - extra spaces are removed
String normalizeForSearch(String text) {
  return text
      .replaceAll(RegExp('[\u200B\u200C\u200D\uFEFF]'), '')
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true), ' ')
      .trim();
}

// true if [text] matches what the user typed in [query].
// Every word of the query must be inside the text.
// Also "dampatahandawe" finds "dampata handawe".
bool textMatchesQuery(String text, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return true;
  final t = normalizeForSearch(text);
  final words = q.split(' ');
  if (words.every((word) => t.contains(word))) return true;
  return t.replaceAll(' ', '').contains(q.replaceAll(' ', ''));
}