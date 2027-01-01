import 'dart:async';

import '../datasources/activity_session_local_data_source.dart';
import '../entities/activity_session.dart';

/// Source of truth for finished activity sessions, behind a contract so the
/// presentation never touches persistence (ADR-0002, ADR-0014).
///
/// Only finished sessions are stored, as a minimal non-clinical snapshot,
/// locally and never sent remotely. The list is capped so local storage
/// cannot grow without bound.
abstract class ActivitySessionRepository {
  /// Finished sessions, most recent first.
  Future<List<ActivitySession>> load();

  /// Adds a finished session, keeping at most [maxSessions] most recent.
  Future<void> save(ActivitySession session);

  /// Removes every stored session. Called by DataDeletionRepository on
  /// child-data and account deletion (ADR-0012, ADR-0014).
  Future<void> clear();
}

abstract interface class ObservableActivitySessionRepository
    implements ActivitySessionRepository {
  Stream<void> get changes;
}

class ActivitySessionUpdates {
  final _changes = StreamController<void>.broadcast();
  Future<void> _pending = Future<void>.value();

  Stream<void> get changes => _changes.stream;

  Future<void> _mutate(Future<void> Function() mutation) {
    final next = _pending.then((_) => mutation()).then((_) {
      _changes.add(null);
    });
    _pending = next.catchError((Object _) {});
    return next;
  }
}

/// Default repository backed by the local persistence of the MVP.
class DefaultActivitySessionRepository
    implements ObservableActivitySessionRepository {
  const DefaultActivitySessionRepository({this.dataSource, this.updates});

  /// Maximum number of sessions kept; the oldest are dropped first (FIFO).
  static const int maxSessions = 100;

  final ActivitySessionLocalDataSource? dataSource;
  final ActivitySessionUpdates? updates;

  @override
  Stream<void> get changes => updates?.changes ?? const Stream<void>.empty();

  ActivitySessionLocalDataSource get _source =>
      dataSource ?? const SharedPreferencesActivitySessionLocalDataSource();

  @override
  Future<List<ActivitySession>> load() async {
    final sessions = await _source.read();
    return _mostRecentFirst(sessions);
  }

  @override
  Future<void> save(ActivitySession session) => _mutate(() async {
    final sessions = await _source.read();
    sessions.add(session);
    final kept = _mostRecentFirst(sessions).take(maxSessions).toList();
    await _source.write(kept);
  });

  @override
  Future<void> clear() => _mutate(() => _source.write(<ActivitySession>[]));

  Future<void> _mutate(Future<void> Function() mutation) =>
      updates?._mutate(mutation) ?? mutation();

  static List<ActivitySession> _mostRecentFirst(
    List<ActivitySession> sessions,
  ) {
    final sorted = <ActivitySession>[...sessions];
    sorted.sort((a, b) {
      final aEnd = a.finishedAt ?? a.startedAt;
      final bEnd = b.finishedAt ?? b.startedAt;
      return bEnd.compareTo(aEnd);
    });
    return sorted;
  }
}

/// In-memory implementation used as a test double; it has no persistence.
class InMemoryActivitySessionRepository implements ActivitySessionRepository {
  final List<ActivitySession> _sessions = <ActivitySession>[];

  /// Sessions currently held, most recent first, for test assertions.
  List<ActivitySession> get sessions =>
      DefaultActivitySessionRepository._mostRecentFirst(_sessions);

  @override
  Future<List<ActivitySession>> load() async => sessions;

  @override
  Future<void> save(ActivitySession session) async {
    _sessions.add(session);
    final kept = sessions.take(DefaultActivitySessionRepository.maxSessions);
    _sessions
      ..clear()
      ..addAll(kept);
  }

  @override
  Future<void> clear() async => _sessions.clear();
}
