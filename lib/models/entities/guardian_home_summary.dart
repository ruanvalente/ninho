// Non-clinical read models for the guardian home screen.
//
// These summaries describe participation and routine only. They never compare
// children, assign scores or make clinical suggestions.
import 'home_summary.dart';

enum GuardianActivityKind { memory, emotions, focus }

enum GuardianQuickAccessKind { history, routine, activities, preferences }

class GuardianDaySummary {
  const GuardianDaySummary({
    required this.weekdayLabel,
    required this.activityCount,
    required this.minutesLabel,
    required this.routine,
    required this.routineLabel,
  }) : assert(activityCount >= 0);

  final String weekdayLabel;
  final int activityCount;
  final String minutesLabel;
  final HomeRoutineProgress routine;
  final String routineLabel;

  String get activityLabel => '$activityCount';

  String get activitiesCaption => 'atividades no ritmo da criança';

  String get routineCaption => 'rotina concluída';

  String get semanticLabel =>
      '$weekdayLabel. $activityCount $activitiesCaption. '
      '$minutesLabel de tempo leve e guiado. $routineLabel. '
      '${routine.summaryLabel}, $routineCaption';
}

class GuardianRecentActivity {
  const GuardianRecentActivity({
    required this.kind,
    required this.categoryLabel,
    required this.statusLabel,
    required this.title,
    required this.description,
  });

  final GuardianActivityKind kind;
  final String categoryLabel;
  final String statusLabel;
  final String title;
  final String description;

  String get semanticLabel =>
      '$categoryLabel. $statusLabel. $title. $description';
}

class GuardianSuggestion {
  const GuardianSuggestion({
    required this.title,
    required this.description,
    required this.actionLabel,
  });

  final String title;
  final String description;
  final String actionLabel;

  String get semanticLabel => '$title. $description';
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
    this.guardianName,
    this.childName,
    this.childAgeLabel,
    this.intro,
    this.daySummary,
    this.notes,
    this.recentActivities = const <GuardianRecentActivity>[],
    this.suggestion,
    this.quickAccess = const <GuardianQuickAccess>[],
  });

  final String? guardianName;
  final String? childName;
  final String? childAgeLabel;
  final String? intro;
  final GuardianDaySummary? daySummary;
  final String? notes;
  final List<GuardianRecentActivity> recentActivities;
  final GuardianSuggestion? suggestion;
  final List<GuardianQuickAccess> quickAccess;

  bool get isEmpty =>
      guardianName == null &&
      childName == null &&
      childAgeLabel == null &&
      intro == null &&
      daySummary == null &&
      notes == null &&
      recentActivities.isEmpty &&
      suggestion == null &&
      quickAccess.isEmpty;

  String get childLabel => <String?>[
        childName,
        childAgeLabel,
      ].whereType<String>().join(' ');

  String get greeting =>
      guardianName == null ? 'Olá!' : 'Olá, $guardianName 👋';
}
