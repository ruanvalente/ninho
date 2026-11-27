import 'package:material_ui/material_ui.dart';

import '../models/entities/activity.dart';
import '../models/repositories/activity_repository.dart';
import '../models/repositories/routine_repository.dart';

enum ActivityDetailStatus { idle, loading, success, notFound, failure }

enum RoutineAdditionStatus { idle, saving, saved, failure }

/// State and actions for one activity detail. The id comes from the route;
/// repositories remain the only source of activities and routine drafts.
class ActivityDetailViewModel extends ChangeNotifier {
  ActivityDetailViewModel({
    required this.activityRepository,
    required this.routineRepository,
    required this.activityId,
  });

  final ActivityRepository activityRepository;
  final RoutineRepository routineRepository;
  final String activityId;

  ActivityDetailStatus _status = ActivityDetailStatus.idle;
  RoutineAdditionStatus _routineStatus = RoutineAdditionStatus.idle;
  Activity? _activity;
  String? _errorMessage;
  String? _routineErrorMessage;
  bool _isInRoutine = false;
  int _loadGeneration = 0;
  int _actionGeneration = 0;
  bool _disposed = false;

  ActivityDetailStatus get status => _status;
  RoutineAdditionStatus get routineStatus => _routineStatus;
  Activity? get activity => _activity;
  String? get errorMessage => _errorMessage;
  String? get routineErrorMessage => _routineErrorMessage;
  bool get isInRoutine => _isInRoutine;
  bool get isLoading => _status == ActivityDetailStatus.loading;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = ActivityDetailStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final activity = await activityRepository.getActivityById(activityId);
      if (!_isCurrentLoad(generation)) return;
      if (activity == null) {
        _activity = null;
        _status = ActivityDetailStatus.notFound;
        notifyListeners();
        return;
      }
      _activity = activity;
      _status = ActivityDetailStatus.success;
    } catch (_) {
      if (!_isCurrentLoad(generation)) return;
      _activity = null;
      _status = ActivityDetailStatus.failure;
      _errorMessage =
          'Ops, não conseguimos carregar os detalhes. Tente novamente em instantes.';
      notifyListeners();
      return;
    }

    try {
      final isInRoutine = await routineRepository.contains(activityId);
      if (!_isCurrentLoad(generation)) return;
      _isInRoutine = isInRoutine;
      _routineStatus = isInRoutine
          ? RoutineAdditionStatus.saved
          : RoutineAdditionStatus.idle;
    } catch (_) {
      if (!_isCurrentLoad(generation)) return;
      _isInRoutine = false;
      _routineStatus = RoutineAdditionStatus.idle;
    }
    notifyListeners();
  }

  Future<void> addToRoutine() async {
    if (_isInRoutine || _routineStatus == RoutineAdditionStatus.saving) return;

    final generation = ++_actionGeneration;
    _routineStatus = RoutineAdditionStatus.saving;
    _routineErrorMessage = null;
    notifyListeners();

    try {
      await routineRepository.addActivity(activityId, title: _activity?.title);
      if (!_isCurrentAction(generation)) return;
      _isInRoutine = true;
      _routineStatus = RoutineAdditionStatus.saved;
    } catch (_) {
      if (!_isCurrentAction(generation)) return;
      _routineStatus = RoutineAdditionStatus.failure;
      _routineErrorMessage =
          'Ops, não conseguimos adicionar à rotina. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  bool _isCurrentLoad(int generation) =>
      !_disposed && generation == _loadGeneration;

  bool _isCurrentAction(int generation) =>
      !_disposed && generation == _actionGeneration;
}
