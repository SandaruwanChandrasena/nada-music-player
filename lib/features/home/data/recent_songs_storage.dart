import 'package:shared_preferences/shared_preferences.dart';

/// Saves the ids of the songs you played last. Newest first.
class RecentSongsStorage {
  static const String _key = 'recent_song_ids';

  /// Returns the saved ids. Empty list = nothing played yet.
  Future<List<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? <String>[];
    return saved.map(int.tryParse).whereType<int>().toList();
  }

  /// Saves the ids.
  Future<void> save(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((id) => '$id').toList());
  }
}