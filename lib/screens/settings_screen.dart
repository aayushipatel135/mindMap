import 'package:flutter/material.dart';
import 'package:mindmap/models/user_preferences.dart';
import 'package:mindmap/providers/mood_provider.dart';
import 'package:mindmap/providers/preferences_provider.dart';
import 'package:mindmap/services/notification_service.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<PreferencesProvider>();
    final prefs = prefsProvider.preferences;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Personalization',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _exerciseOptions
                  .map(
                    (option) => FilterChip(
                      label: Text(option),
                      selected: prefs.preferredExercises.contains(option),
                      onSelected: (selected) {
                        final updated = List<String>.from(
                          prefs.preferredExercises,
                        );
                        if (selected) {
                          updated.add(option);
                        } else {
                          updated.remove(option);
                        }
                        _savePrefs(
                          context,
                          prefs.copyWith(preferredExercises: updated),
                        );
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              value: prefs.notificationsEnabled,
              title: const Text('Daily reminder'),
              subtitle: Text('Every day at ${prefs.dailyReminderTime}'),
              onChanged: (enabled) async {
                final updated = prefs.copyWith(notificationsEnabled: enabled);
                await _savePrefs(context, updated);
                final notificationService =
                    context.read<NotificationService>();
                await notificationService.initialize();
                if (enabled) {
                  await notificationService.scheduleDailyReminder(
                    updated.dailyReminderTime,
                  );
                } else {
                  await notificationService.cancelReminders();
                }
              },
            ),
            ListTile(
              title: const Text('Reminder time'),
              subtitle: Text(prefs.dailyReminderTime),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final chosen = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.parse(prefs.dailyReminderTime.split(':')[0]),
                    minute: int.parse(prefs.dailyReminderTime.split(':')[1]),
                  ),
                );
                if (chosen != null) {
                  final formatted =
                      '${chosen.hour.toString().padLeft(2, '0')}:${chosen.minute.toString().padLeft(2, '0')}';
                  final updated =
                      prefs.copyWith(dailyReminderTime: formatted);
                  await _savePrefs(context, updated);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _savePrefs(
    BuildContext context,
    UserPreferences prefs,
  ) async {
    await context.read<PreferencesProvider>().updatePreferences(prefs);
    context.read<MoodProvider>().updatePreferences(prefs);
  }
}

const _exerciseOptions = [
  'Breathing',
  'Yoga',
  'Workout',
  'Mindfulness',
  'Journaling',
];
