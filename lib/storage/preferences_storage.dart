import 'package:shared_preferences/shared_preferences.dart';

abstract class PreferencesStorage {
  Future<bool> getDarkMode();
  Future<void> setDarkMode(bool value);

  Future<bool> getGridView();
  Future<void> setGridView(bool value);

  Future<List<String>> getSearchHistory();
  Future<void> saveSearchHistory(List<String> history);

  Future<String> getLastQuery();
  Future<void> setLastQuery(String query);
}

class SharedPreferencesStorage implements PreferencesStorage {
  static const _keyDarkMode = 'buku_kampus_dark_mode';
  static const _keyGridView = 'buku_kampus_grid_view';
  static const _keySearchHistory = 'buku_kampus_search_history';
  static const _keyLastQuery = 'buku_kampus_last_query';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  Future<bool> getDarkMode() async {
    final prefs = await _instance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  @override
  Future<void> setDarkMode(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(_keyDarkMode, value);
  }

  @override
  Future<bool> getGridView() async {
    final prefs = await _instance();
    return prefs.getBool(_keyGridView) ?? false;
  }

  @override
  Future<void> setGridView(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(_keyGridView, value);
  }

  @override
  Future<List<String>> getSearchHistory() async {
    final prefs = await _instance();
    return prefs.getStringList(_keySearchHistory) ?? <String>[];
  }

  @override
  Future<void> saveSearchHistory(List<String> history) async {
    final prefs = await _instance();
    await prefs.setStringList(_keySearchHistory, history);
  }

  @override
  Future<String> getLastQuery() async {
    final prefs = await _instance();
    return prefs.getString(_keyLastQuery) ?? 'software engineering';
  }

  @override
  Future<void> setLastQuery(String query) async {
    final prefs = await _instance();
    await prefs.setString(_keyLastQuery, query);
  }
}
