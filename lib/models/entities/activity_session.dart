import 'activity.dart';

/// Non-clinical record of one activity execution.
class ActivitySession {
  const ActivitySession({
    required this.activity,
    required this.startedAt,
    required this.totalSteps,
    required this.completedSteps,
    this.finishedAt,
    this.attempts,
    this.correctAnswers,
    this.totalQuestions,
  }) : assert(totalSteps > 0),
       assert(completedSteps >= 0 && completedSteps <= totalSteps),
       assert(attempts == null || attempts >= 0),
       assert(
         correctAnswers == null ||
             totalQuestions == null ||
             correctAnswers <= totalQuestions,
       ),
       assert(totalQuestions == null || totalQuestions > 0);

  final Activity activity;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int totalSteps;
  final int completedSteps;

  /// Memory-game counts (variant B, PRODUCT.md §11.5). Null for every other
  /// activity, so nothing is invented where the game was not played.
  final int? attempts;
  final int? correctAnswers;
  final int? totalQuestions;

  bool get isFinished => finishedAt != null;

  Duration get elapsed => (finishedAt ?? startedAt).difference(startedAt);

  /// Minimal, non-clinical snapshot (ADR-0014): only the fields the History
  /// and Progress screens need. The full [Activity] is never serialized, and
  /// no child identifier is stored. The memory-game counts are included only
  /// when present, so older snapshots stay valid.
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'activityId': activity.id,
      'activityTitle': activity.title,
      'category': activity.category.label,
      'startedAt': startedAt.toIso8601String(),
      'finishedAt': finishedAt?.toIso8601String(),
      'totalSteps': totalSteps,
      'completedSteps': completedSteps,
    };
    final attempts = this.attempts;
    if (attempts != null) json['attempts'] = attempts;
    final correctAnswers = this.correctAnswers;
    if (correctAnswers != null) json['correctAnswers'] = correctAnswers;
    final totalQuestions = this.totalQuestions;
    if (totalQuestions != null) json['totalQuestions'] = totalQuestions;
    return json;
  }

  /// Builds a session from a stored snapshot. Throws [FormatException] when
  /// a required field is missing or invalid, so the reader can discard that
  /// record without breaking the others.
  ///
  /// The rehydrated [Activity] is PARTIAL: only id, title and category are
  /// real. description, difficulty, estimatedMinutes and instructions are
  /// fabricated neutral placeholders and must not be consumed — never
  /// display the description, and never use difficulty or estimatedMinutes
  /// for logic. The screens use only the activity title/category and the
  /// session's own steps and time.
  factory ActivitySession.fromJson(Map<String, dynamic> json) {
    final activityId = json['activityId'];
    final activityTitle = json['activityTitle'];
    final categoryLabel = json['category'];
    final startedAt = json['startedAt'];
    final finishedAt = json['finishedAt'];
    final totalSteps = json['totalSteps'];
    final completedSteps = json['completedSteps'];

    if (activityId is! String ||
        activityId.isEmpty ||
        activityTitle is! String ||
        activityTitle.isEmpty ||
        categoryLabel is! String ||
        startedAt is! String ||
        totalSteps is! int ||
        completedSteps is! int) {
      throw const FormatException('Invalid activity session snapshot');
    }

    final category = _categoryFromLabel(categoryLabel);
    final parsedStartedAt = DateTime.tryParse(startedAt);
    final parsedFinishedAt = finishedAt is String
        ? DateTime.tryParse(finishedAt)
        : null;
    if (category == null ||
        parsedStartedAt == null ||
        (finishedAt != null && parsedFinishedAt == null) ||
        totalSteps <= 0 ||
        completedSteps < 0 ||
        completedSteps > totalSteps) {
      throw const FormatException('Invalid activity session snapshot');
    }

    final attempts = _readCount(json['attempts']);
    final correctAnswers = _readCount(json['correctAnswers']);
    final totalQuestions = _readCount(json['totalQuestions']);
    final validTotalQuestions = totalQuestions == null || totalQuestions == 0
        ? null
        : totalQuestions;
    final validCorrectAnswers =
        correctAnswers != null &&
            validTotalQuestions != null &&
            correctAnswers > validTotalQuestions
        ? null
        : correctAnswers;

    return ActivitySession(
      // The snapshot keeps only the fields the screens need; the remaining
      // activity metadata is rebuilt as neutral placeholders.
      activity: Activity(
        id: activityId,
        title: activityTitle,
        description: '',
        category: category,
        difficulty: ActivityDifficulty.calm,
        estimatedMinutes: 1,
        objective: '',
        instructions: List<String>.filled(totalSteps, ''),
      ),
      startedAt: parsedStartedAt,
      finishedAt: parsedFinishedAt,
      totalSteps: totalSteps,
      completedSteps: completedSteps,
      attempts: attempts,
      correctAnswers: validCorrectAnswers,
      totalQuestions: validTotalQuestions,
    );
  }

  /// Memory-game counts are optional: an absent or mistyped value reads as
  /// null instead of discarding the whole snapshot.
  static int? _readCount(Object? value) {
    if (value is! int || value < 0) return null;
    return value;
  }

  static ActivityCategory? _categoryFromLabel(String label) {
    for (final category in ActivityCategory.values) {
      if (category.label == label) return category;
    }
    return null;
  }
}
