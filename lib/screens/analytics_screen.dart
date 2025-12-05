import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mindmap/providers/mood_provider.dart';
import 'package:provider/provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<MoodProvider>().analyticsSummary;
    if (summary == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Log a mood entry to unlock your insight dashboard.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Mood analytics',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Average stress: ${summary.avgStress.toStringAsFixed(1)}/10'),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Weekly trend',
              points: summary.weeklySeries,
            ),
            const SizedBox(height: 16),
            _ChartCard(
              title: 'Monthly trend',
              points: summary.monthlySeries,
            ),
            const SizedBox(height: 16),
            Text(
              'Activity correlations',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...summary.commonActivities.map(
              (activity) => ListTile(
                leading: const Icon(Icons.bubble_chart),
                title: Text(activity.activity),
                trailing: Text(activity.avgIntensity.toStringAsFixed(1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.points});

  final String title;
  final List points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('No data yet — log moods to unlock insights.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= points.length) {
                            return const SizedBox.shrink();
                          }
                          return Text(points[index].label, style: const TextStyle(fontSize: 10));
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), points[i].value),
                      ],
                      dotData: const FlDotData(show: false),
                      barWidth: 3,
                      color: Colors.indigo,
                    ),
                  ],
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
