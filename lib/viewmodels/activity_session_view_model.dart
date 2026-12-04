import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/entities/activity.dart';
import '../models/entities/activity_session.dart';
import '../models/repositories/activity_repository.dart';
import '../models/repositories/activity_session_repository.dart';

enum ActivitySessionStatus {
  idle,
  loading,
  ready,
  completed,
  notFound,
  failure,
}

/// Loads the route's activity through `ActivityRepository` and owns one session's steps.
class ActivitySessionViewModel extends ChangeNotifier {
  ActivitySessionViewModel({
    required this.activityRepository,
    required this.activityId,
    this.activitySessionRepository,
    DateTime Function()? now,
  }) : _now = now ?? (() => DateTime.now().toUtc());

  final ActivityRepository activityRepository;
  final String activityId;

  /// Optional persistence for finished sessions (ADR-0012). The contract,
  /// never the implementation, is injected so tests can use a fake.
  final ActivitySessionRepository? activitySessionRepository;
  final DateTime Function() _now;

  ActivitySessionStatus _status = ActivitySessionStatus.idle;
  Activity? _activity;
  ActivitySession? _session;
  String? _errorMessage;
  int _completedSteps = 0;
  DateTime? _startedAt;
  bool _disposed = false;
  int _loadGeneration = 0;

  ActivitySessionStatus get status => _status;
  Activity? get activity => _activity;
  ActivitySession? get session => _session;
  String? get errorMessage => _errorMessage;
  int get completedSteps => _completedSteps;
  int get totalSteps => _activity?.instructions.length ?? 0;
  bool get isLastStep => totalSteps > 0 && _completedSteps == totalSteps - 1;
  double get progress => totalSteps == 0 ? 0 : _completedSteps / totalSteps;

  Duration get elapsed {
    final startedAt = _startedAt;
    if (startedAt == null) return Duration.zero;
    return (_session?.finishedAt ?? _now()).difference(startedAt);
  }

  String? get currentInstruction {
    final instructions = _activity?.instructions;
    if (instructions == null || _completedSteps >= instructions.length) {
      return null;
    }
    return instructions[_completedSteps];
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = ActivitySessionStatus.loading;
    _errorMessage = null;
    _session = null;
    _completedSteps = 0;
    _startedAt = null;
    notifyListeners();

    try {
      final activity = await activityRepository.getActivityById(activityId);
      if (!_isCurrent(generation)) return;
      if (activity == null || activity.instructions.isEmpty) {
        _activity = null;
        _status = ActivitySessionStatus.notFound;
        notifyListeners();
        return;
      }
      _activity = activity;
      _startedAt = _now();
      _status = ActivitySessionStatus.ready;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _activity = null;
      _status = ActivitySessionStatus.failure;
      _errorMessage = 'Ops, não conseguimos preparar a atividade. Tente novamente em instantes.';
      notifyListeners();
      return;
    }
    notifyListeners();
  }

  void advanceStep() {
    if (_status != ActivitySessionStatus.ready || _session != null) return;
    final instructions = _activity?.instructions;
    if (instructions == null || _completedSteps >= instructions.length) return;

    _completedSteps += 1;
    if (_completedSteps >= instructions.length) {
      final startedAt = _startedAt ?? _now();
      _session = ActivitySession(
        activity: _activity!,
        startedAt: startedAt,
        finishedAt: _now(),
        totalSteps: instructions.length,
        completedSteps: _completedSteps,
      );
      _status = ActivitySessionStatus.completed;
      // Fire-and-forget: persisting never changes the status and never
      // shows an error; a failed save must not regress the flow.
      final repository = activitySessionRepository;
      if (repository != null) {
        unawaited(
          repository.save(_session!).catchError((Object _) {}),
        );
      }
    }
    notifyListeners();
  }

  bool _isCurrent(int generation) =>
      !_disposed && generation == _loadGeneration;
}
