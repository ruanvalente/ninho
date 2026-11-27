/// Non-clinical summaries shown on the child home screen.
///
/// These are read models, not the source of truth for routines, activities or
/// achievements. Their real repositories will be introduced with those flows.
enum HomeCategory {
  attention,
  memory,
  emotions,
  communication;

  String get label => switch (this) {
        HomeCategory.attention => 'Atenção',
        HomeCategory.memory => 'Memória',
        HomeCategory.emotions => 'Emoções',
        HomeCategory.communication => 'Comunicação',
      };
}

class HomeRoutineProgress {
  const HomeRoutineProgress({
    required this.completed,
    required this.total,
    this.nextStep,
  }) : assert(completed >= 0),
        assert(total >= 0),
        assert(completed <= total);

  final int completed;
  final int total;
  final String? nextStep;

  double get value => total == 0 ? 0 : completed / total;

  String get summaryLabel => '$completed de $total etapas concluídas';

  String get percentLabel => '${(value * 100).round()}%';
}

class HomeContinueActivity {
  const HomeContinueActivity({
    required this.title,
    required this.subtitle,
    required this.progressLabel,
  });

  final String title;
  final String subtitle;
  final String progressLabel;
}

class HomeSuggestion {
  const HomeSuggestion({
    required this.category,
    required this.title,
    required this.subtitle,
  });

  final HomeCategory category;
  final String title;
  final String subtitle;

  String get semanticLabel => '$categoryLabel. $title. $subtitle';

  String get categoryLabel => category.label;
}

class HomeAchievement {
  const HomeAchievement({required this.title, required this.message});

  final String title;
  final String message;
}

class HomeSummary {
  const HomeSummary({
    this.routine,
    this.continueActivity,
    this.suggestions = const <HomeSuggestion>[],
    this.achievement,
  });

  factory HomeSummary.empty() => const HomeSummary();

  final HomeRoutineProgress? routine;
  final HomeContinueActivity? continueActivity;
  final List<HomeSuggestion> suggestions;
  final HomeAchievement? achievement;

  bool get isEmpty =>
      routine == null &&
      continueActivity == null &&
      suggestions.isEmpty &&
      achievement == null;

  /// Keeps the other calm cards while replacing only the routine read model.
  HomeSummary copyWithRoutine(HomeRoutineProgress? progress) => HomeSummary(
        routine: progress,
        continueActivity: continueActivity,
        suggestions: suggestions,
        achievement: achievement,
      );
}
