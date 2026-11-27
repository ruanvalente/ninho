/// Non-clinical catalog metadata for an activity.
///
/// Labels are presentation-independent so `models/` never imports Flutter.
enum ActivityCategory {
  attention,
  memory,
  emotions,
  communication,
  social,
  autonomy;

  String get label => switch (this) {
        ActivityCategory.attention => 'Atenção',
        ActivityCategory.memory => 'Memória',
        ActivityCategory.emotions => 'Emoções',
        ActivityCategory.communication => 'Comunicação',
        ActivityCategory.social => 'Social',
        ActivityCategory.autonomy => 'Autonomia',
      };
}

/// Difficulty labels describe the activity, never the child.
enum ActivityDifficulty {
  easy,
  comfortable,
  calm,
  practical;

  String get label => switch (this) {
        ActivityDifficulty.easy => 'Fácil',
        ActivityDifficulty.comfortable => 'Confortável',
        ActivityDifficulty.calm => 'Tranquilo',
        ActivityDifficulty.practical => 'Prático',
      };
}

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.objective,
    required this.instructions,
    this.isFavorite = false,
  }) : assert(estimatedMinutes > 0);

  final String id;
  final String title;
  final String description;
  final ActivityCategory category;
  final ActivityDifficulty difficulty;
  final int estimatedMinutes;
  final String objective;
  final List<String> instructions;
  final bool isFavorite;

  String get categoryLabel => category.label;

  String get durationLabel => '$estimatedMinutes min';

  String get metadataLabel =>
      '$categoryLabel · $durationLabel · ${difficulty.label}';

  String get semanticsLabel =>
      '$categoryLabel. $title. $durationLabel. ${difficulty.label}. Abrir atividade';
}
