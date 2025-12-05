import 'dart:convert';

import 'package:mindmap/models/journal_entry.dart';
import 'package:mindmap/models/mood_entry.dart';
import 'package:mindmap/models/user_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;
  static const _moodKey = 'mindmap_cached_moods';
  static const _journalKey = 'mindmap_cached_journal';
  static const _prefsKey = 'mindmap_preferences';

  Future<void> cacheMoodEntries(List<MoodEntry> entries) async {
    final encoded = entries.map((entry) => entry.toJson()).toList();
    await _prefs.setString(_moodKey, jsonEncode(encoded));
  }

  List<MoodEntry> readCachedMoods() {
    final raw = _prefs.getString(_moodKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((map) => MoodEntry.fromJson(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    await _prefs.setString(_prefsKey, jsonEncode(preferences.toMap()));
  }

  UserPreferences loadPreferences() {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null) return UserPreferences.defaults();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return UserPreferences.fromMap(map);
  }

  Future<void> cacheJournalEntries(List<JournalEntry> entries) async {
    final encoded = entries.map((entry) => entry.toJson()).toList();
    await _prefs.setString(_journalKey, jsonEncode(encoded));
  }

  List<JournalEntry> readCachedJournalEntries() {
    final raw = _prefs.getString(_journalKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((map) => JournalEntry.fromJson(Map<String, dynamic>.from(map)))
        .toList();
  }
}
