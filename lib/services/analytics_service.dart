import 'package:intl/intl.dart';
import 'package:mindmap/models/mood_entry.dart';

class AnalyticsSummary {
  AnalyticsSummary({
    required this.weeklySeries,
    required this.monthlySeries,
    required this.avgStress,
    required this.commonActivities,
  });

  final List<ChartPoint> weeklySeries;
  final List<ChartPoint> monthlySeries;
  final double avgStress;
  final List<ActivityCorrelation> commonActivities;
}

class ChartPoint {
  ChartPoint(this.label, this.value);

  final String label;
  final double value;
}

class ActivityCorrelation {
  ActivityCorrelation(this.activity, this.avgIntensity);

  final String activity;
  final double avgIntensity;
}

class AnalyticsService {
  AnalyticsSummary summarize(List<MoodEntry> entries) {
    final weekly = _groupBy(
      entries.where(
        (e) => e.createdAt
            .isAfter(DateTime.now().subtract(const Duration(days: 7))),
      ),
      'EEE',
    );
    final monthly = _groupBy(
      entries.where(
        (e) => e.createdAt
            .isAfter(DateTime.now().subtract(const Duration(days: 30))),
      ),
      'MMMd',
    );

    final avgStress = entries.isEmpty
        ? 0.0
        : entries.map((e) => e.stressLevel).reduce((a, b) => a + b) /
            entries.length;

    final activityScores = <String, List<int>>{};
    for (final entry in entries) {
      for (final activity in entry.activities) {
        activityScores.putIfAbsent(activity, () => []).add(entry.intensity);
      }
    }

    final correlations = activityScores.entries
        .map(
          (e) => ActivityCorrelation(
            e.key,
            e.value.reduce((a, b) => a + b) / e.value.length,
          ),
        )
        .toList()
      ..sort((a, b) => b.avgIntensity.compareTo(a.avgIntensity));

    return AnalyticsSummary(
      weeklySeries: weekly,
      monthlySeries: monthly,
      avgStress: avgStress,
      commonActivities: correlations.take(5).toList(),
    );
  }

  List<ChartPoint> _groupBy(Iterable<MoodEntry> entries, String pattern) {
    final formatter = DateFormat(pattern);
    final Map<String, List<int>> grouped = {};
    for (final entry in entries) {
      final key = formatter.format(entry.createdAt);
      grouped.putIfAbsent(key, () => []).add(entry.intensity);
    }
    final labels = grouped.keys.toList();
    return labels
        .map(
          (label) => ChartPoint(
            label,
            grouped[label]!.reduce((a, b) => a + b) / grouped[label]!.length,
          ),
        )
        .toList();
  }
}
