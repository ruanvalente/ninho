import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/duration_labels.dart';
import '../models/entities/activity.dart';
import '../models/entities/activity_session.dart';
import '../models/repositories/activity_session_repository.dart';

enum ProgressStatus { idle, loading, ready, empty, failure }

/// Period shown on the Progress screen. "Esta semana" is the current civil
/// week (Monday to Sunday, local date); "Tudo" is everything stored.
enum ProgressPeriod { thisWeek, all }

/// State and actions for the Progress screen: participation metrics computed
/// only from persisted finished sessions — counts and time in the child's
/// own rhythm, never a score, a streak or a clinical result.
class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel({
    required this.repository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    final source = repository;
    if (source is ObservableActivitySessionRepository) {
      _changes = source.changes.listen((_) => unawaited(load()));
    }
  }

  final ActivitySessionRepository repository;
  StreamSubscription<void>? _changes;
  final DateTime Function() _now;

  ProgressStatus _status = ProgressStatus.idle;
  ProgressPeriod _period = ProgressPeriod.thisWeek;

  /// The last period requested. It may run ahead of [_period] while its
  /// load is in flight, so [_period] only ever names the period of the
  /// sessions currently shown.
  ProgressPeriod _requestedPeriod = ProgressPeriod.thisWeek;
  List<ActivitySession> _sessions = <ActivitySession>[];
  String? _errorMessage;
  int _loadGeneration = 0;
  bool _disposed = false;

  ProgressStatus get status => _status;
  ProgressPeriod get period => _period;

  /// Sessions in the selected period, most recent first.
  List<ActivitySession> get sessions => _sessions;

  /// Number of finished activities in the period.
  int get completedCount => _sessions.length;

  /// Total time spent in the period.
  Duration get totalTime => _sessions.fold(
    Duration.zero,
    (total, session) => total + session.elapsed,
  );

  String get totalTimeLabel => elapsedLabel(totalTime);

  /// Number of distinct local days with at least one finished session.
  /// A count, never a streak.
  int get activeDays => _activeDays(_sessions).length;

  /// Sessions per category in the period, most practiced first.
  List<MapEntry<ActivityCategory, int>> get sessionsByCategory {
    final counts = <ActivityCategory, int>{};
    for (final session in _sessions) {
      final category = session.activity.category;
      counts[category] = (counts[category] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  /// Most recent finished sessions, for the guardian's preview.
  List<ActivitySession> get recentSessions => _sessions.take(3).toList();

  /// The category practiced most in the period, if any.
  ActivityCategory? get mostPracticedCategory =>
      sessionsByCategory.isEmpty ? null : sessionsByCategory.first.key;

  /// Days with activity in the period, as a share of the days the period
  /// covers — used only for the calm progress bar, in count language.
  double get activeDaysShare {
    if (_sessions.isEmpty) return 0;
    final days = switch (_period) {
      ProgressPeriod.thisWeek => 7,
      ProgressPeriod.all => _daysCovered(_sessions),
    };
    return (activeDays / days).clamp(0, 1).toDouble();
  }

  String get activeDaysSummaryLabel => switch (_period) {
    ProgressPeriod.thisWeek =>
      '$activeDays de 7 dias com atividades esta semana',
    ProgressPeriod.all => '$activeDays dias com atividades no total',
  };

  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _disposed = true;
    unawaited(_changes?.cancel());
    super.dispose();
  }

  Future<void> load() => _loadFor(_requestedPeriod);

  /// Loads sessions for [period] and commits it together with its sessions,
  /// so the label and the data can never disagree.
  Future<void> _loadFor(ProgressPeriod period) async {
    if (_disposed) return;
    final generation = ++_loadGeneration;
    final hadContent = _sessions.isNotEmpty;
    if (!hadContent) {
      _status = ProgressStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final all = await repository.load();
      if (!_isCurrent(generation)) return;
      _sessions = _inPeriod(all, period);
      _period = period;
      _status = _sessions.isEmpty ? ProgressStatus.empty : ProgressStatus.ready;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      if (hadContent) {
        _requestedPeriod = _period;
        return;
      }
      _status = ProgressStatus.failure;
      _errorMessage =
          'Ops, não conseguimos carregar seu progresso. Tente novamente em instantes.';
    }
    if (_isCurrent(generation)) notifyListeners();
  }

  Future<void> retry() => load();

  Future<void> setPeriod(ProgressPeriod period) async {
    if (period == _requestedPeriod) return;
    _requestedPeriod = period;
    await _loadFor(period);
  }

  List<ActivitySession> _inPeriod(
    List<ActivitySession> sessions,
    ProgressPeriod period,
  ) {
    if (period == ProgressPeriod.all) return sessions;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    return sessions.where((session) {
      final finishedAt = (session.finishedAt ?? session.startedAt).toLocal();
      final day = DateTime(finishedAt.year, finishedAt.month, finishedAt.day);
      return !day.isBefore(weekStart) && !day.isAfter(today);
    }).toList();
  }

  static Set<DateTime> _activeDays(List<ActivitySession> sessions) {
    final days = <DateTime>{};
    for (final session in sessions) {
      final finishedAt = (session.finishedAt ?? session.startedAt).toLocal();
      days.add(DateTime(finishedAt.year, finishedAt.month, finishedAt.day));
    }
    return days;
  }

  static int _daysCovered(List<ActivitySession> sessions) {
    final days = _activeDays(sessions);
    if (days.isEmpty) return 1;
    final first = days.reduce((a, b) => a.isBefore(b) ? a : b);
    final last = days.reduce((a, b) => a.isAfter(b) ? a : b);
    return last.difference(first).inDays + 1;
  }

  bool _isCurrent(int generation) => !_disposed && generation == _loadGeneration;
}
