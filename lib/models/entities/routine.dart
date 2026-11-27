/// Non-clinical visual routine. No health data is stored here (PRODUCT.md §45).
///
/// Icons are stable ids resolved only in the View, following the same rule as
/// `ChildAvatar` in `child_profile.dart`.
enum RoutineStepIcon {
  sunrise('sunrise', 'Sol'),
  toothbrush('toothbrush', 'Escova de dentes'),
  breakfast('breakfast', 'Café'),
  backpack('backpack', 'Mochila'),
  school('school', 'Escola'),
  activity('activity', 'Atividade'),
  check('check', 'Check');

  const RoutineStepIcon(this.id, this.label);

  final String id;
  final String label;

  static RoutineStepIcon? fromId(String? id) {
    for (final value in RoutineStepIcon.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// One line of the routine. [activityId] links steps created from the catalog.
class RoutineStep {
  const RoutineStep({
    required this.id,
    required this.title,
    this.icon = RoutineStepIcon.check,
    this.activityId,
  });

  final String id;
  final String title;
  final RoutineStepIcon icon;
  final String? activityId;

  RoutineStep copyWith({
    String? id,
    String? title,
    RoutineStepIcon? icon,
    String? activityId,
    bool clearActivityId = false,
  }) {
    return RoutineStep(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      activityId: clearActivityId ? null : activityId ?? this.activityId,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'icon': icon.id,
        'activityId': activityId,
      };

  factory RoutineStep.fromJson(Map<String, dynamic> json) {
    return RoutineStep(
      id: _readString(json['id']),
      title: _readString(json['title']),
      icon: RoutineStepIcon.fromId(_readString(json['icon'])) ??
          RoutineStepIcon.check,
      activityId: json['activityId'] is String ? json['activityId'] : null,
    );
  }

  static String _readString(Object? value) => value is String ? value : '';
}

/// A single, locally saved routine. Progress is never stored on the steps:
/// completion belongs to a day, so the routine can be reused tomorrow.
class Routine {
  Routine({
    required this.name,
    required this.description,
    List<RoutineStep> steps = const <RoutineStep>[],
  }) : steps = List<RoutineStep>.unmodifiable(steps);

  final String name;
  final String description;
  final List<RoutineStep> steps;

  bool get isValid =>
      name.trim().isNotEmpty &&
      steps.isNotEmpty &&
      steps.every((step) => step.title.trim().isNotEmpty);

  /// Ignores ids from steps that no longer exist, so editing never inflates
  /// the progress of the current day.
  RoutineProgress progressFor(Set<String> completedIds) {
    final existingIds = steps.map((step) => step.id).toSet();
    final validIds = completedIds.intersection(existingIds);
    final nextStep = steps
        .where((step) => !validIds.contains(step.id))
        .map((step) => step.title)
        .firstOrNull;

    return RoutineProgress(
      completed: validIds.length,
      total: steps.length,
      nextStep: nextStep,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'description': description,
        'steps': steps.map((step) => step.toJson()).toList(),
      };

  factory Routine.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'];
    return Routine(
      name: _readString(json['name']),
      description: _readString(json['description']),
      steps: rawSteps is List
          ? rawSteps
              .whereType<Map<String, dynamic>>()
              .map(RoutineStep.fromJson)
              .toList()
          : const <RoutineStep>[],
    );
  }

  static String _readString(Object? value) => value is String ? value : '';
}

/// Presentation-independent progress for one routine on one day.
class RoutineProgress {
  const RoutineProgress({
    required this.completed,
    required this.total,
    this.nextStep,
  }) : assert(completed >= 0 && completed <= total);

  static const RoutineProgress empty = RoutineProgress(completed: 0, total: 0);

  final int completed;
  final int total;
  final String? nextStep;

  double get value => total == 0 ? 0 : completed / total;

  String get summaryLabel => '$completed de $total etapas concluídas';

  String get percentLabel => '${(value * 100).round()}%';
}

/// Completion for a single calendar day. A stored progress from another day is
/// replaced by an empty one instead of accumulating across days.
class RoutineDayProgress {
  RoutineDayProgress({
    required this.date,
    Iterable<String> completedIds = const <String>[],
  }) : completedIds = Set<String>.unmodifiable(completedIds);

  final DateTime date;
  final Set<String> completedIds;

  bool isForDate(DateTime value) =>
      date.year == value.year && date.month == value.month && date.day == value.day;

  RoutineDayProgress forDate(DateTime now) => isForDate(now)
      ? this
      : RoutineDayProgress(date: DateTime(now.year, now.month, now.day));

  RoutineDayProgress copyWith({Iterable<String>? completedIds}) {
    return RoutineDayProgress(
      date: date,
      completedIds: completedIds ?? this.completedIds,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'date': _formatDate(date),
        'completedIds': completedIds.toList()..sort(),
      };

  factory RoutineDayProgress.fromJson(Map<String, dynamic> json) {
    final parsed = json['date'] is String ? DateTime.tryParse(json['date']) : null;
    final rawIds = json['completedIds'];
    return RoutineDayProgress(
      date: parsed ?? DateTime.fromMillisecondsSinceEpoch(0),
      completedIds: rawIds is List
          ? rawIds.whereType<String>().toSet()
          : const <String>{},
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// Routines and today's completion read together by the ViewModels.
class RoutineSnapshot {
  const RoutineSnapshot({
    required this.routine,
    required this.dayProgress,
  });

  final Routine? routine;
  final RoutineDayProgress dayProgress;

  RoutineProgress get progress =>
      routine?.progressFor(dayProgress.completedIds) ?? RoutineProgress.empty;
}
