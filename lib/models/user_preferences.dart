class UserPreferences {
  const UserPreferences({
    required this.preferredExercises,
    required this.notificationsEnabled,
    required this.dailyReminderTime,
  });

  final List<String> preferredExercises;
  final bool notificationsEnabled;
  final String dailyReminderTime;

  UserPreferences copyWith({
    List<String>? preferredExercises,
    bool? notificationsEnabled,
    String? dailyReminderTime,
  }) {
    return UserPreferences(
      preferredExercises: preferredExercises ?? this.preferredExercises,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
    );
  }

  Map<String, dynamic> toMap() => {
        'preferredExercises': preferredExercises,
        'notificationsEnabled': notificationsEnabled,
        'dailyReminderTime': dailyReminderTime,
      };

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      preferredExercises: List<String>.from(
        map['preferredExercises'] ?? <String>[],
      ),
      notificationsEnabled: map['notificationsEnabled'] ?? false,
      dailyReminderTime: map['dailyReminderTime'] ?? '20:00',
    );
  }

  static UserPreferences defaults() => const UserPreferences(
        preferredExercises: ['Breathing', 'Yoga', 'Journaling'],
        notificationsEnabled: false,
        dailyReminderTime: '20:00',
      );
}
