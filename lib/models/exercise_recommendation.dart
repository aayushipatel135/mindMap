class ExerciseRecommendation {
  ExerciseRecommendation({
    required this.title,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.resources,
  });

  final String title;
  final String description;
  final String category;
  final int durationMinutes;
  final List<String> resources;
}
