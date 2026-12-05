// Non-clinical read models for the guardian home screen.
//
// These summaries describe participation and routine only. They never compare
// children, assign scores or make clinical suggestions.
import 'activity.dart';
import 'home_summary.dart';

enum GuardianQuickAccessKind { history, routine, activities, preferences }

class GuardianDaySummary {
  const GuardianDaySummary({
    required this.weekdayLabel,
    required this.activityCount,
    required this.minutesLabel,
    this.routine,
    this.routineLabel,
  }) : assert(activityCount >= 0);

  final String weekdayLabel;
  final int activityCount;
  final String minutesLabel;

  /// Null when there is no saved routine; the card hides the bar then.
  final HomeRoutineProgress? routine;

  /// The saved routine name; null when there is no routine or no name.
  final String? routineLabel;

  String get activityLabel => '$activityCount';

  String get activitiesCaption => 'atividades no ritmo da criança';

  String get routineCaption => 'rotina concluída';

  String get semanticLabel {
    final base =
        '$weekdayLabel. $activityCount $activitiesCaption. '
        '$minutesLabel de tempo leve e guiado.';
    final progress = routine;
    if (progress == null) return base;
    final label = routineLabel;
    final routinePart = label == null
        ? '${progress.summaryLabel}, $routineCaption'
        : '$label. ${progress.summaryLabel}, $routineCaption';
    return '$base $routinePart';
  }
}

class GuardianRecentActivity {
  const GuardianRecentActivity({
    required this.category,
    required this.title,
    required this.description,
  });

  final ActivityCategory category;
  final String title;

  /// Derived from the session itself: steps and elapsed time, never an
  /// invented narrative.
  final String description;

  String get categoryLabel => category.label;

  String get semanticLabel => '$categoryLabel. $title. $description';
}

class GuardianQuickAccess {
  const GuardianQuickAccess({
    required this.kind,
    required this.label,
  });

  final GuardianQuickAccessKind kind;
  final String label;

  String get semanticLabel => label;
}

class GuardianHomeSummary {
  const GuardianHomeSummary({
    this.childName,
    this.childAgeLabel,
    this.daySummary,
    this.recentActivities = const <GuardianRecentActivity>[],
    this.quickAccess = const <GuardianQuickAccess>[],
  });

  final String? childName;
  final String? childAgeLabel;
  final GuardianDaySummary? daySummary;
  final List<GuardianRecentActivity> recentActivities;
  final List<GuardianQuickAccess> quickAccess;

  bool get isEmpty =>
      childName == null &&
      childAgeLabel == null &&
      daySummary == null &&
      recentActivities.isEmpty &&
      quickAccess.isEmpty;

  String get childLabel => <String?>[
        childName,
        childAgeLabel,
      ].whereType<String>().join(' ');
}
