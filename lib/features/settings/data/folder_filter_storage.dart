import 'package:shared_preferences/shared_preferences.dart';

/// Saves which music folders the user has UNTICKED.
/// We save only the unticked ones, so new folders are ticked by default.
class FolderFilterStorage {
  static const String _key = 'unticked_folders';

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
}