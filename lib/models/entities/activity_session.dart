import 'activity.dart';

/// Non-clinical record of one activity execution.
class ActivitySession {
  const ActivitySession({
    required this.activity,
    required this.startedAt,
    required this.totalSteps,
    required this.completedSteps,
    this.finishedAt,
  }) : assert(totalSteps > 0),
       assert(completedSteps >= 0 && completedSteps <= totalSteps);

  final Activity activity;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int totalSteps;
  final int completedSteps;

  bool get isFinished => finishedAt != null;

  Duration get elapsed => (finishedAt ?? startedAt).difference(startedAt);
}
