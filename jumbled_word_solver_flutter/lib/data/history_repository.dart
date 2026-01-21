import 'package:shared_preferences/shared_preferences.dart';

class HistoryRepository {
  static const String _keyHistory = 'search_history';

  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyHistory) ?? [];
  }

  Future<void> addToHistory(String word) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_keyHistory) ?? [];

    history.remove(word);
    history.insert(0, word);
    if (history.length > 50) {
      history.removeLast();
    }
    await prefs.setStringList(_keyHistory, history);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHistory);
  }
}
