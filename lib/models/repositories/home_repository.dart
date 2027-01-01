import '../date_labels.dart';
import '../entities/activity.dart';
import '../entities/home_summary.dart';
import 'activity_repository.dart';
import 'activity_session_repository.dart';
import 'routine_repository.dart';

/// Read model for the child home. The View never sees this contract.
///
/// The summary is derived only from the saved routine, the finished
/// sessions of today and the activity catalog. Any mandatory source that
/// throws propagates, so the screen shows a failure with retry instead of
/// a partially invented home.
abstract class HomeRepository {
  Future<HomeSummary> getSummary();
}

class DefaultHomeRepository implements HomeRepository {
  DefaultHomeRepository({
    required this.routineRepository,
    required this.sessionRepository,
    required this.activityRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final RoutineRepository routineRepository;
  final ActivitySessionRepository sessionRepository;
  final ActivityRepository activityRepository;
  final DateTime Function() _now;

  @override
  Future<HomeSummary> getSummary() async {
    final snapshot = await routineRepository.load();
    final sessions = await sessionRepository.load();
    final activities = await activityRepository.getActivities();

    final today = _now();
    final todayCount = sessions.where((session) {
      final finishedAt = session.finishedAt ?? session.startedAt;
      return isSameLocalDay(finishedAt, today);
    }).length;

    final routine = snapshot.routine;
    final progress = snapshot.progress;

    return HomeSummary(
      routine: routine == null
          ? null
          : HomeRoutineProgress(
              completed: progress.completed,
              total: progress.total,
              nextStep: progress.nextStep,
            ),
      categories: _distinctCategories(activities),
      achievement: _achievement(todayCount),
      activities: List<Activity>.unmodifiable(activities.take(2)),
    );
  }

  static List<ActivityCategory> _distinctCategories(
    List<Activity> activities,
  ) {
    final categories = <ActivityCategory>[];
    for (final activity in activities) {
      if (!categories.contains(activity.category)) {
        categories.add(activity.category);
      }
    }
    return categories;
  }

  static HomeAchievement? _achievement(int count) {
    if (count <= 0) return null;
    return HomeAchievement(
      title: count == 1
          ? 'Você completou 1 atividade hoje!'
          : 'Você completou $count atividades hoje!',
      message:
          'Parabéns pelo seu tempo e dedicação{name}! Cada passo conta muito no seu próprio ritmo.',
    );
  }
}
