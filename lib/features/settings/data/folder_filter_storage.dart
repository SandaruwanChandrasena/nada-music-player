import 'package:shared_preferences/shared_preferences.dart';

/// Saves which music folders the user has UNTICKED.
/// We save only the unticked ones, so new folders are ticked by default.
class FolderFilterStorage {
  static const String _key = 'unticked_folders';
  static const String _sortKey = 'folder_sort';

  /// Returns the folders the user unticked. Empty set = all folders ticked.
  Future<Set<String>> loadUntickedFolders() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? <String>[]).toSet();
  }

  /// Saves the folders the user unticked.
  Future<void> saveUntickedFolders(Set<String> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, folders.toList());
  }

  /// Returns the saved sort name. null = never picked.
  Future<String?> loadSort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sortKey);
  }

  /// Saves how the folder list is sorted.
  Future<void> saveSort(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sortKey, name);
  }
}