import 'package:mindmap/models/mood_category.dart';
import 'package:mindmap/models/mood_entry.dart';

class AiAdviceService {
  String generateAdvice(MoodEntry entry) {
    final moodCategory = _categorizeMood(entry.moodType);

    switch (moodCategory) {
      case MoodCategory.stressedAnxious:
        return _generateStressedAnxiousAdvice(entry);
      case MoodCategory.sadLow:
        return _generateSadLowAdvice(entry);
      case MoodCategory.happyCalmGrateful:
        return _generateHappyCalmGratefulAdvice(entry);
      default:
        return _generateNeutralAdvice(entry);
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

  String _generateStressedAnxiousAdvice(MoodEntry entry) {
    if (entry.intensity >= 1 && entry.intensity <= 4) {
      return 'Your nervous system needs a gentle reset. Start with three slow breaths - inhale for 4 counts, exhale for 6. This creates safety in your body.';
    } else if (entry.intensity >= 5 && entry.intensity <= 7) {
      return 'Anxiety often comes from future-focused worry. Ground yourself by naming 5 things you can see right now. The present moment is safe.';
    } else if (entry.intensity >= 8 && entry.intensity <= 10) {
      return 'When anxiety feels overwhelming, focus only on this moment. Your breath is your anchor. If you need help, reach out - you don\'t have to do this alone.';
    } else {
      return 'Your body is signaling stress. Try the 5-4-3-2-1 grounding technique: 5 things you see, 4 you can touch, 3 you hear, 2 you smell, 1 you taste.';
    }
  }

  String _generateSadLowAdvice(MoodEntry entry) {
    if (entry.intensity >= 1 && entry.intensity <= 4) {
      return 'Low moods respond well to small, kind actions. Try one gentle activity you usually enjoy - even 10 minutes can start shifting the pattern.';
    } else if (entry.intensity >= 5 && entry.intensity <= 7) {
      return 'Sadness often responds to small movements. A short walk or changing your physical position can create space for different feelings to emerge.';
    } else if (entry.intensity >= 8 && entry.intensity <= 10) {
      return 'Deep sadness is exhausting. Focus on basic care: nourishment, rest, and connection. You are worthy of gentle support during hard times.';
    } else {
      return 'Low feelings are temporary weather patterns. Start with one small self-care action - perhaps a warm drink or comfortable clothing.';
    }
  }

  String _generateHappyCalmGratefulAdvice(MoodEntry entry) {
    return 'This positive feeling is worth savoring! Notice where you feel it in your body, and make a mental note of what led here. These insights help you create more of this in your life.';
  }

  String _generateNeutralAdvice(MoodEntry entry) {
    if (entry.stressLevel >= 7) {
      return 'High stress levels need attention. Try progressive muscle relaxation - tense and release muscle groups to calm your nervous system.';
    }
    return 'Stay curious about your internal weather. Small rituals like deep breathing, movement, or hydration are often enough to support emotional balance.';
  }
}

