import 'dart:convert';

import 'package:http/http.dart' as http;

class ContentService {
  Future<String> fetchDailyQuote() async {
    try {
      final response =
          await http.get(Uri.parse('https://type.fit/api/quotes')).timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode == 200) {
        final quotes = jsonDecode(response.body) as List<dynamic>;
        if (quotes.isEmpty) {
          return _fallbackQuote;
        }
        final quote = quotes[DateTime.now().day % quotes.length]
            as Map<String, dynamic>;
        return '${quote['text']} — ${quote['author'] ?? 'Unknown'}';
      }
      return _fallbackQuote;
    } catch (_) {
      return _fallbackQuote;
    }
  }

  static const _fallbackQuote =
      'Even the smallest steps count toward your healing.';

  List<String> calmingMusicSuggestions() => const [
        'Lo-fi beats for focus',
        'Ocean waves (30 min)',
        'Instrumental piano calm',
        'Nature forest ambience',
      ];

  List<Map<String, String>> meditationVideos() => const [
        {
          'title': '5-min Guided Breathing',
          'url': 'https://www.youtube.com/watch?v=seyse7JQJqc',
        },
        {
          'title': '10-min Body Scan',
          'url': 'https://www.youtube.com/watch?v=QS2yDmWk0vs',
        },
        {
          'title': 'Gentle Yoga Flow',
          'url': 'https://www.youtube.com/watch?v=v7AYKMP6rOE',
        },
      ];

  List<String> stressReliefTips() => const [
        'Try box breathing: inhale 4s, hold 4s, exhale 4s, hold 4s.',
        'Take a short mindful walk and observe your surroundings.',
        'Hydrate and stretch your shoulders and neck.',
        'Write down three emotions you feel and one supportive thought.',
      ];
}
