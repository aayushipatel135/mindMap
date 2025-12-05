import 'package:flutter/material.dart';
import 'package:mindmap/models/exercise_recommendation.dart';
import 'package:mindmap/providers/mood_provider.dart';
import 'package:provider/provider.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moodProvider = context.watch<MoodProvider>();
    final recs = moodProvider.recommendations;
    final aiMessage = moodProvider.aiMessage;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Personalized care plan',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(aiMessage, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (recs.isEmpty)
              const _EmptyRecommendations()
            else
              ...recs.map(
                (rec) => _ExpandableRecommendationTile(
                  recommendation: rec,
                  icon: _iconForCategory(rec.category),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Journaling prompts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ..._prompts.map(
              (prompt) => ListTile(
                leading: const Icon(Icons.edit_note),
                title: Text(prompt),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'Breathing':
        return Icons.air;
      case 'Grounding':
        return Icons.anchor;
      case 'Meditation':
        return Icons.spa;
      case 'Mindfulness':
        return Icons.psychology;
      case 'Journaling':
        return Icons.edit;
      case 'Self-Care':
        return Icons.favorite;
      case 'Movement':
        return Icons.directions_walk;
      case 'Relaxation':
        return Icons.bedtime;
      case 'Safety':
        return Icons.security;
      case 'Connection':
        return Icons.people;
      case 'Reflection':
        return Icons.lightbulb;
      case 'Yoga':
        return Icons.self_improvement;
      case 'Workout':
        return Icons.fitness_center;
      default:
        return Icons.spa;
    }
  }
}

class _ExpandableRecommendationTile extends StatefulWidget {
  const _ExpandableRecommendationTile({
    required this.recommendation,
    required this.icon,
  });

  final ExerciseRecommendation recommendation;
  final IconData icon;

  @override
  State<_ExpandableRecommendationTile> createState() => _ExpandableRecommendationTileState();
}

class _ExpandableRecommendationTileState extends State<_ExpandableRecommendationTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.icon,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.recommendation.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text('${widget.recommendation.durationMinutes} min'),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (_isExpanded) ...[
                const SizedBox(height: 12),
                Text(
                  widget.recommendation.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: widget.recommendation.resources
                      .map((resource) => Chip(
                            label: Text(
                              resource,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                            ),
                            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const _prompts = [
  'What specific situation or thought triggered this feeling?',
  'What is one small, realistic action you can take right now?',
  'How does this feeling show up in your body?',
  'What would you tell a friend experiencing this same feeling?',
  'What is one thing you can be grateful for, no matter how small?',
];

class _EmptyRecommendations extends StatelessWidget {
  const _EmptyRecommendations();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.anchor, size: 64),
        const SizedBox(height: 12),
        Text(
          'Log a mood entry to unlock tailored practices.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
