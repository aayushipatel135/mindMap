import 'package:flutter/foundation.dart';
import 'package:mindmap/models/exercise_recommendation.dart';
import 'package:mindmap/models/mood_entry.dart';
import 'package:mindmap/models/user_preferences.dart';
import 'package:mindmap/services/ai_advice_service.dart';
import 'package:mindmap/services/analytics_service.dart';
import 'package:mindmap/services/content_service.dart';
import 'package:mindmap/services/local_storage_service.dart';
import 'package:mindmap/services/recommendation_engine.dart';

class MoodProvider extends ChangeNotifier {
  MoodProvider({
    required LocalStorageService localStorageService,
    required RecommendationEngine recommendationEngine,
    required AnalyticsService analyticsService,
    required AiAdviceService aiAdviceService,
    required ContentService contentService,
  })  : _localStorage = localStorageService,
        _engine = recommendationEngine,
        _analytics = analyticsService,
        _aiAdvice = aiAdviceService,
        _content = contentService;

  final LocalStorageService _localStorage;
  final RecommendationEngine _engine;
  final AnalyticsService _analytics;
  final AiAdviceService _aiAdvice;
  final ContentService _content;

  List<MoodEntry> _entries = [];
  List<ExerciseRecommendation> _recommendations = [];
  AnalyticsSummary? _summary;
  String _aiMessage = '';
  String? _dailyQuote;
  bool _isLoading = true;
  UserPreferences _activePreferences = UserPreferences.defaults();

  List<MoodEntry> get entries => _entries;
  List<ExerciseRecommendation> get recommendations => _recommendations;
  AnalyticsSummary? get analyticsSummary => _summary;
  bool get isLoading => _isLoading;
  String get aiMessage => _aiMessage;
  String get dailyQuote =>
      _dailyQuote ?? 'Small steps add up—check in with yourself kindly.';

  Future<void> initialize(UserPreferences preferences) async {
    _activePreferences = preferences;
    _entries = _localStorage.readCachedMoods();
    _summary = _entries.isEmpty ? null : _analytics.summarize(_entries);
    _dailyQuote = await _content.fetchDailyQuote();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addMoodEntry(MoodEntry entry) async {
    _entries = [entry, ..._entries];
    await _localStorage.cacheMoodEntries(_entries);
    _buildInsights(_entries);
    notifyListeners();
  }

  void _buildInsights(List<MoodEntry> list) {
    _summary = _analytics.summarize(list);
    final latest = list.first;
    _recommendations = _engine.generate(
      history: list,
      latest: latest,
      preferences: _activePreferences,
    );
    _aiMessage = _aiAdvice.generateAdvice(latest);
  }

  void updatePreferences(UserPreferences preferences) {
    _activePreferences = preferences;
    if (_entries.isNotEmpty) {
      _buildInsights(_entries);
      notifyListeners();
    }
  }
}
