import 'package:collection/collection.dart';
import 'package:mindmap/models/exercise_recommendation.dart';
import 'package:mindmap/models/mood_category.dart';
import 'package:mindmap/models/mood_entry.dart';
import 'package:mindmap/models/user_preferences.dart';

class RecommendationEngine {
  List<ExerciseRecommendation> generate({
    required List<MoodEntry> history,
    required MoodEntry latest,
    required UserPreferences preferences,
  }) {
    final moodCategory = _categorizeMood(latest.moodType);

    switch (moodCategory) {
      case MoodCategory.stressedAnxious:
        return _generateStressedAnxiousRecommendations(latest, preferences);
      case MoodCategory.sadLow:
        return _generateSadLowRecommendations(latest, preferences);
      case MoodCategory.happyCalmGrateful:
        return _generateHappyCalmGratefulRecommendations(latest, preferences);
      default:
        return _generateDefaultRecommendations(latest, preferences);
    }
  }

  MoodCategory _categorizeMood(String moodType) {
    final stressedAnxiousMoods = ['Anxious', 'Stressed', 'Angry', 'Irritated', 'Frustrated', 'Overwhelmed'];
    final sadLowMoods = ['Sad', 'Low', 'Depressed', 'Hopeless', 'Lonely', 'Disappointed'];
    final happyCalmGratefulMoods = ['Happy', 'Calm', 'Grateful', 'Peaceful', 'Content', 'Relaxed', 'Excited'];

    if (stressedAnxiousMoods.contains(moodType)) {
      return MoodCategory.stressedAnxious;
    } else if (sadLowMoods.contains(moodType)) {
      return MoodCategory.sadLow;
    } else if (happyCalmGratefulMoods.contains(moodType)) {
      return MoodCategory.happyCalmGrateful;
    } else {
      return MoodCategory.neutral;
    }
  }

  List<ExerciseRecommendation> _generateStressedAnxiousRecommendations(
    MoodEntry latest,
    UserPreferences preferences,
  ) {
    final List<ExerciseRecommendation> recs = [];

    if (latest.intensity >= 1 && latest.intensity <= 4) {
      // Mild Stress/Anxiety - Quick Reset
      recs.addAll([
        ExerciseRecommendation(
          title: 'Quick Reset Breathing',
          description: 'Simple 3-minute deep breathing exercise focusing on slow inhales and exhales.',
          category: 'Breathing',
          durationMinutes: 3,
          resources: const ['Use the Relax tab breathing animation', 'Focus on belly breathing'],
        ),
        ExerciseRecommendation(
          title: 'Environment Change',
          description: 'Step outside for fresh air or move to a different room to create mental space.',
          category: 'Mindfulness',
          durationMinutes: 2,
          resources: const ['Fresh air', 'Change of scenery'],
        ),
        ExerciseRecommendation(
          title: 'Hydration Check',
          description: 'Pause to drink a full glass of water slowly and mindfully.',
          category: 'Self-Care',
          durationMinutes: 3,
          resources: const ['Glass of water', 'Mindful drinking'],
        ),
      ]);
    } else if (latest.intensity >= 5 && latest.intensity <= 7) {
      // Moderate Stress/Anxiety - Active Grounding
      recs.addAll([
        ExerciseRecommendation(
          title: '5-4-3-2-1 Grounding Technique',
          description: 'Name 5 things you can see, 4 you can touch, 3 you can hear, 2 you can smell, 1 you can taste.',
          category: 'Grounding',
          durationMinutes: 5,
          resources: const ['Interactive grounding prompts', 'Use all 5 senses'],
        ),
        ExerciseRecommendation(
          title: 'Identify Worry Focus',
          description: 'Write down the specific thing worrying you right now. Just identify it - no need to solve.',
          category: 'Journaling',
          durationMinutes: 3,
          resources: const ['Worry identification prompt', 'Simple note-taking'],
        ),
        ExerciseRecommendation(
          title: 'Calming Meditation',
          description: '10-minute guided meditation specifically designed for anxiety relief and nervous system calming.',
          category: 'Meditation',
          durationMinutes: 10,
          resources: const ['Anxiety relief audio', 'Guided meditation app'],
        ),
      ]);
    } else if (latest.intensity >= 8 && latest.intensity <= 10) {
      // Severe Stress/Anxiety - Immediate Stabilization
      recs.addAll([
        ExerciseRecommendation(
          title: 'Emergency Contact Check',
          description: 'Review your emergency contacts and helpline numbers. You are not alone.',
          category: 'Safety',
          durationMinutes: 2,
          resources: const ['Emergency contacts', 'Crisis helplines'],
        ),
        ExerciseRecommendation(
          title: 'Progressive Muscle Relaxation',
          description: '15-minute body scan and muscle relaxation to reduce physical tension and calm the nervous system.',
          category: 'Relaxation',
          durationMinutes: 15,
          resources: const ['PMR audio guide', 'Body scan meditation'],
        ),
        ExerciseRecommendation(
          title: 'Breath Focus Only',
          description: 'For the next 5 minutes, focus ONLY on your breath. Everything else can wait.',
          category: 'Breathing',
          durationMinutes: 5,
          resources: const ['Simple breath counting', 'No other tasks allowed'],
        ),
      ]);
    }

    return recs;
  }

  List<ExerciseRecommendation> _generateSadLowRecommendations(
    MoodEntry latest,
    UserPreferences preferences,
  ) {
    final List<ExerciseRecommendation> recs = [];

    if (latest.intensity >= 1 && latest.intensity <= 4) {
      // Mild Sadness - Gentle Boost
      recs.addAll([
        ExerciseRecommendation(
          title: 'Pleasant Activity',
          description: 'Choose one low-effort, high-value activity: listen to a favorite playlist, read 5 pages of a book, or watch a funny video.',
          category: 'Self-Care',
          durationMinutes: 15,
          resources: const ['Favorite playlist', 'Comfort reading', 'Light entertainment'],
        ),
        ExerciseRecommendation(
          title: 'Mini Gratitude Note',
          description: 'Write down one neutral thing that gave you some satisfaction today, no matter how small.',
          category: 'Journaling',
          durationMinutes: 2,
          resources: const ['Simple gratitude prompt', 'Focus on small wins'],
        ),
      ]);
    } else if (latest.intensity >= 5 && latest.intensity <= 7) {
      // Moderate Sadness - Structured Activation
      recs.addAll([
        ExerciseRecommendation(
          title: 'Self-Care Checklist',
          description: 'Complete 2-3 basic self-care tasks: change clothes, step outside, text a loved one, or prepare a simple meal.',
          category: 'Self-Care',
          durationMinutes: 10,
          resources: const ['Self-care checklist', 'Basic hygiene tasks'],
        ),
        ExerciseRecommendation(
          title: 'Gentle Movement',
          description: 'Take a short 10-minute walk or do 5 minutes of gentle stretching to get your body moving.',
          category: 'Movement',
          durationMinutes: 10,
          resources: const ['Walking outdoors', 'Simple stretching routine'],
        ),
        ExerciseRecommendation(
          title: 'Remember What Helped',
          description: 'Recall: Last time you felt low, this activity helped you feel better. Try it again.',
          category: 'Reflection',
          durationMinutes: 3,
          resources: const ['Personal history review', 'Past coping strategies'],
        ),
      ]);
    } else if (latest.intensity >= 8 && latest.intensity <= 10) {
      // Severe Sadness - Basic Care & Connection
      recs.addAll([
        ExerciseRecommendation(
          title: 'Safety Check',
          description: 'Confirm you are physically safe right now. Remember that feelings are temporary and can change.',
          category: 'Safety',
          durationMinutes: 2,
          resources: const ['Safety assessment', 'Crisis resources if needed'],
        ),
        ExerciseRecommendation(
          title: 'Simple Nourishment',
          description: 'Choose from these easy options: fruit, yogurt, toast, or a pre-made snack. No decisions needed.',
          category: 'Self-Care',
          durationMinutes: 5,
          resources: const ['Easy food choices', 'Simple preparation'],
        ),
        ExerciseRecommendation(
          title: 'Reach Out',
          description: 'Contact your pre-defined support person or "care buddy" for connection and support.',
          category: 'Connection',
          durationMinutes: 5,
          resources: const ['Support contact list', 'Text or call someone you trust'],
        ),
      ]);
    }

    return recs;
  }

  List<ExerciseRecommendation> _generateHappyCalmGratefulRecommendations(
    MoodEntry latest,
    UserPreferences preferences,
  ) {
    final List<ExerciseRecommendation> recs = [];

    // All intensities get similar positive reinforcement activities
    recs.addAll([
      ExerciseRecommendation(
        title: 'Savor the Moment',
        description: 'Pause and notice how this positive feeling sits in your body. Where do you feel it?',
        category: 'Mindfulness',
        durationMinutes: 3,
        resources: const ['Body awareness', 'Present moment focus'],
      ),
      ExerciseRecommendation(
        title: 'Analyze What Worked',
        description: 'Log what specific activity, person, or circumstance led to this positive mood. This helps you repeat it.',
        category: 'Journaling',
        durationMinutes: 5,
        resources: const ['Success analysis prompt', 'Positive mood tracking'],
      ),
      ExerciseRecommendation(
        title: 'Reinforce the Good',
        description: 'Do a small act of kindness or plan one positive activity for tomorrow to build on this good feeling.',
        category: 'Self-Care',
        durationMinutes: 5,
        resources: const ['Kindness ideas', 'Future planning'],
      ),
    ]);

    return recs;
  }

  List<ExerciseRecommendation> _generateDefaultRecommendations(
    MoodEntry latest,
    UserPreferences preferences,
  ) {
    // Fallback for neutral or unrecognized moods
    return [
      ExerciseRecommendation(
        title: 'Gentle Check-In',
        description: 'Pause, sip water, and do a quick body scan to tune into how you\'re feeling.',
        category: 'Mindfulness',
        durationMinutes: 3,
        resources: const ['Body scan audio', 'Mindful pause'],
      ),
      ExerciseRecommendation(
        title: 'Breath Awareness',
        description: 'Spend 2 minutes simply noticing your breath without trying to change it.',
        category: 'Breathing',
        durationMinutes: 2,
        resources: const ['Natural breathing', 'Present moment awareness'],
      ),
    ];
  }

  int _avg(List<MoodEntry> entries, int Function(MoodEntry) selector) {
    final total = entries.map(selector).sum;
    return (total / entries.length).round();
  }
}
