import 'package:flutter/foundation.dart';
import 'package:mindmap/models/user_preferences.dart';
import 'package:mindmap/services/local_storage_service.dart';

class PreferencesProvider extends ChangeNotifier {
  PreferencesProvider({required LocalStorageService localStorageService})
      : _localStorage = localStorageService;

  final LocalStorageService _localStorage;

  UserPreferences _preferences = UserPreferences.defaults();
  UserPreferences get preferences => _preferences;

  bool _loading = true;
  bool get isLoading => _loading;

  Future<void> initialize() async {
    _preferences = _localStorage.loadPreferences();
    _loading = false;
    notifyListeners();
  }

  Future<void> updatePreferences(UserPreferences updated) async {
    _preferences = updated;
    notifyListeners();
    await _localStorage.savePreferences(updated);
  }
}
