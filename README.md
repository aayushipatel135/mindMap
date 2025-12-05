# MindMap - Mental Health Companion

A comprehensive Flutter app for mental health tracking, mood journaling, and relaxation exercises.

## Features

### 🧠 **Mood Tracking & Care Plans**
- Log daily moods with intensity levels (1-10)
- AI-powered personalized care recommendations based on mood type and intensity
- Expandable care activities with detailed guidance
- Mood-specific interventions:
  - **Stressed/Anxious**: Grounding techniques, breathing exercises, safety resources
  - **Sad/Low**: Behavioral activation, self-care tasks, connection prompts
  - **Happy/Calm/Grateful**: Savoring exercises, success analysis, positive reinforcement

### 📔 **Journaling**
- Rich text journaling with mood tagging
- Search and filter entries
- Timestamped entries with mood tracking
- Expandable entry details

### 🧘 **Relaxation Studio**
- **Guided Breathing**: Interactive breathing animation with audio controls
- **Relaxing Sounds**: Optional ambient audio during breathing exercises
- **Bubble Pop Game**: Interactive floating bubble tapping for rhythmic relaxation
- Calming music suggestions
- Stress relief tips
- Meditation video links
- Mini grounding games

## Audio Setup

The app includes optional audio features for enhanced relaxation:

### Breathing Exercise Audio
- Add `assets/audio/relaxing_ambient.mp3` for background sounds during breathing
- Recommended: 2-3 minute loop of gentle nature sounds, ocean waves, or soft ambient music

### Bubble Pop Game Audio
- Add `assets/audio/bubble_pop.mp3` for satisfying pop sound effects
- Recommended: Soft, gentle bubble popping sound (0.5-1 second)

**Setup**: Ensure MP3 format, reasonable file size (< 5MB), and calming volume levels. See `assets/audio/README.md` for detailed instructions.

## Getting Started

1. **Install Flutter**: Follow the [official Flutter installation guide](https://docs.flutter.dev/get-started/install)

2. **Clone and setup**:
   ```bash
   flutter pub get
   flutter run
   ```

3. **Add audio assets** (optional but recommended):
   - Place your relaxing ambient MP3 in `assets/audio/relaxing_ambient.mp3`
   - Follow the guidelines in `assets/audio/README.md`

## Building APK

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APKs for different architectures
flutter build apk --split-per-abi --release
```

## Dependencies

- **audioplayers**: For breathing exercise audio
- **provider**: State management
- **shared_preferences**: Local data persistence
- **fl_chart**: Analytics visualizations
- **url_launcher**: External links
- **flutter_local_notifications**: Reminder notifications

## Architecture

- **MVVM Pattern** with Provider for state management
- **Modular Services** for data persistence, AI advice, and content
- **Custom Widgets** for reusable UI components
- **Mood-specific Logic** for personalized recommendations

For help getting started with Flutter development, view the [online documentation](https://docs.flutter.dev/).
