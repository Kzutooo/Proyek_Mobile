import 'package:flutter/foundation.dart';

import '../storage/preferences_storage.dart';

class PreferencesState extends ChangeNotifier {
  final PreferencesStorage _storage;

  bool _isDarkMode = false;
  bool _isGridView = false;
  List<String> _searchHistory = <String>[];
  String _lastQuery = 'software engineering';

  PreferencesState(this._storage);

  bool get isDarkMode => _isDarkMode;
  bool get isGridView => _isGridView;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  String get lastQuery => _lastQuery;

  Future<void> loadPreferences() async {
    _isDarkMode = await _storage.getDarkMode();
    _isGridView = await _storage.getGridView();
    _searchHistory = await _storage.getSearchHistory();
    _lastQuery = await _storage.getLastQuery();
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    await _storage.setDarkMode(value);
  }

  Future<void> toggleGridView(bool value) async {
    _isGridView = value;
    notifyListeners();
    await _storage.setGridView(value);
  }

  Future<void> recordSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _lastQuery = trimmed;
    final updated = List<String>.from(_searchHistory)
      ..removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase())
      ..insert(0, trimmed);
    if (updated.length > 8) {
      updated.removeRange(8, updated.length);
    }
    _searchHistory = updated;
    notifyListeners();

    await _storage.setLastQuery(trimmed);
    await _storage.saveSearchHistory(updated);
  }

  Future<void> clearSearchHistory() async {
    _searchHistory = <String>[];
    notifyListeners();
    await _storage.saveSearchHistory(_searchHistory);
  }
}
