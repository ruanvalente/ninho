import 'activity.dart';

/// Non-clinical summaries shown on the child home screen.
///
/// These are read models, not the source of truth for routines, activities or
/// achievements. Every value is derived from the saved routine, the finished
/// sessions of today and the activity catalog — nothing is invented.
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

class HomeAchievement {
  const HomeAchievement({required this.title, required this.message});

  final String title;
  final String message;
}

class HomeSummary {
  const HomeSummary({
    this.routine,
    this.categories = const <ActivityCategory>[],
    this.achievement,
    this.activities = const <Activity>[],
  });

  factory HomeSummary.empty() => const HomeSummary();

  final HomeRoutineProgress? routine;

  /// Distinct catalog categories, in order of first appearance.
  final List<ActivityCategory> categories;
  final HomeAchievement? achievement;
  final List<Activity> activities;

  bool get isEmpty =>
      routine == null &&
      categories.isEmpty &&
      achievement == null &&
      activities.isEmpty;
}
