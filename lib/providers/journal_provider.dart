import 'package:flutter/foundation.dart';
import 'package:mindmap/models/journal_entry.dart';
import 'package:mindmap/services/local_storage_service.dart';

class JournalProvider extends ChangeNotifier {
  JournalProvider({
    required LocalStorageService localStorageService,
  }) : _localStorage = localStorageService;

  final LocalStorageService _localStorage;
  List<JournalEntry> _entries = [];
  bool _isLoading = true;

  List<JournalEntry> get entries => _entries;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _entries = _localStorage.readCachedJournalEntries();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addJournalEntry(JournalEntry entry) async {
    _entries = [entry, ..._entries];
    await _localStorage.cacheJournalEntries(_entries);
    notifyListeners();
  }

  Future<void> updateJournalEntry(JournalEntry updatedEntry) async {
    final index = _entries.indexWhere((entry) => entry.id == updatedEntry.id);
    if (index != -1) {
      _entries[index] = updatedEntry;
      await _localStorage.cacheJournalEntries(_entries);
      notifyListeners();
    }
  }

  Future<void> deleteJournalEntry(String entryId) async {
    _entries = _entries.where((entry) => entry.id != entryId).toList();
    await _localStorage.cacheJournalEntries(_entries);
    notifyListeners();
  }

  JournalEntry? getJournalEntry(String entryId) {
    return _entries.where((entry) => entry.id == entryId).firstOrNull;
  }

  List<JournalEntry> getEntriesForDate(DateTime date) {
    return _entries.where((entry) {
      final entryDate = DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );
      final targetDate = DateTime(date.year, date.month, date.day);
      return entryDate.isAtSameMomentAs(targetDate);
    }).toList();
  }

  List<JournalEntry> searchEntries(String query) {
    if (query.isEmpty) return _entries;

    final lowerQuery = query.toLowerCase();
    return _entries.where((entry) {
      return entry.title.toLowerCase().contains(lowerQuery) ||
          entry.content.toLowerCase().contains(lowerQuery) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }
}
