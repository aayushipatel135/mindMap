class MoodEntry {
  MoodEntry({
    required this.id,
    required this.moodType,
    required this.intensity,
    required this.activities,
    required this.notes,
    required this.stressLevel,
    required this.createdAt,
    required this.tags,
  });

  final String id;
  final String moodType;
  final int intensity;
  final int stressLevel;
  final List<String> activities;
  final List<String> tags;
  final String notes;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'moodType': moodType,
        'intensity': intensity,
        'stressLevel': stressLevel,
        'activities': activities,
        'tags': tags,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        moodType: json['moodType'] as String? ?? 'Neutral',
        intensity: json['intensity'] as int? ?? 5,
        stressLevel: json['stressLevel'] as int? ?? 5,
        activities: List<String>.from(json['activities'] ?? const []),
        tags: List<String>.from(json['tags'] ?? const []),
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.parse(
          json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
        ),
      );
}
