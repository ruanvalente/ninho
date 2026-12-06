import '../date_labels.dart';
import '../duration_labels.dart';
import '../entities/guardian_home_summary.dart';
import '../entities/home_summary.dart';
import 'activity_session_repository.dart';
import 'child_profile_repository.dart';
import 'routine_repository.dart';

/// Read model for the guardian home. The View never sees this contract.
///
/// The summary is derived only from the configured child profile, the
/// saved routine and the finished sessions of today. A missing profile is
/// a valid absence; any source that throws propagates, so the screen shows
/// a failure with retry instead of a partially invented summary.
abstract interface class GuardianHomeRepository {
  Future<GuardianHomeSummary> getSummary();
}

class DefaultGuardianHomeRepository implements GuardianHomeRepository {
  DefaultGuardianHomeRepository({
    required this.childProfileRepository,
    required this.routineRepository,
    required this.sessionRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ChildProfileRepository childProfileRepository;
  final RoutineRepository routineRepository;
  final ActivitySessionRepository sessionRepository;
  final DateTime Function() _now;

  @override
  Future<GuardianHomeSummary> getSummary() async {
    final profile = await childProfileRepository.getProfile();
    final snapshot = await routineRepository.load();
    final sessions = await sessionRepository.load();

    final today = _now();
    final todaySessions = sessions.where((session) {
      final finishedAt = session.finishedAt ?? session.startedAt;
      return isSameLocalDay(finishedAt, today);
    }).toList();

    final routine = snapshot.routine;
    final progress = snapshot.progress;
    final name = profile?.name.trim();
    final childName = name == null || name.isEmpty ? null : name;
    final ageRange = profile?.ageRange;

    return GuardianHomeSummary(
      childName: childName,
      childAgeLabel: childName == null || ageRange == null
          ? null
          : '(${ageRange.label})',
      daySummary: todaySessions.isEmpty && routine == null
          ? null
          : GuardianDaySummary(
              weekdayLabel: weekdayLabel(today),
              activityCount: todaySessions.length,
              minutesLabel: elapsedLabel(
                todaySessions.fold(
                  Duration.zero,
                  (total, session) => total + session.elapsed,
                ),
              ),
              routine: routine == null
                  ? null
                  : HomeRoutineProgress(
                      completed: progress.completed,
                      total: progress.total,
                      nextStep: progress.nextStep,
                    ),
              routineLabel: _routineLabel(routine?.name),
            ),
      recentActivities: todaySessions.take(3).map((session) {
        return GuardianRecentActivity(
          category: session.activity.category,
          title: session.activity.title,
          description:
              '${session.completedSteps} de ${session.totalSteps} passos · '
              '${elapsedLabel(session.elapsed)}',
        );
      }).toList(),
      quickAccess: const <GuardianQuickAccess>[
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.history,
          label: 'Histórico',
        ),
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.routine,
          label: 'Rotina',
        ),
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.activities,
          label: 'Atividades',
        ),
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.preferences,
          label: 'Preferências',
        ),
      ],
    );
  }

  static String? _routineLabel(String? name) {
    final trimmed = name?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
