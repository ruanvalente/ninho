import 'package:material_ui/material_ui.dart';

import '../models/entities/routine.dart';
import '../models/repositories/routine_repository.dart';

enum RoutineStatus { idle, loading, success, failure }

/// State and actions for the visual routine of the current day.
///
/// The date comes from an injected clock so the daily reset is testable, and
/// no clinical meaning is attached to a completed step.
class RoutineViewModel extends ChangeNotifier {
  RoutineViewModel({
    required this.repository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final RoutineRepository repository;
  final DateTime Function() _now;

  static const List<String> _weekdays = <String>[
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];

  RoutineStatus _status = RoutineStatus.idle;
  RoutineSnapshot? _snapshot;
  String? _errorMessage;
  String? _actionErrorMessage;
  int _loadGeneration = 0;
  int _actionGeneration = 0;
  bool _disposed = false;

  RoutineStatus get status => _status;
  RoutineSnapshot? get snapshot => _snapshot;
  RoutineProgress get progress => _snapshot?.progress ?? RoutineProgress.empty;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  bool get isLoading => _status == RoutineStatus.loading;

  String get todayLabel {
    final today = _now();
    return 'Hoje · ${_weekdays[today.weekday - 1]}';
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    final hadContent = _snapshot?.routine != null;
    if (!hadContent) {
      _status = RoutineStatus.loading;
      _errorMessage = null;
      _actionErrorMessage = null;
      notifyListeners();
    }

    try {
      final snapshot = await repository.load();
      if (_isCurrentLoad(generation)) {
        _snapshot = snapshot;
        _status = RoutineStatus.success;
      }
    } catch (_) {
      if (_isCurrentLoad(generation) && !hadContent) {
        _status = RoutineStatus.failure;
        _errorMessage =
            'Ops, não conseguimos carregar sua rotina. Tente novamente em instantes.';
      }
    }
    if (_isCurrentLoad(generation)) notifyListeners();
  }

  /// Marks one step for today. A failure keeps the list visible and explains
  /// what happened without exposing technical details.
  Future<void> toggleStep(String stepId) async {
    final current = _snapshot;
    if (current == null || current.routine == null) return;

    final generation = ++_actionGeneration;
    final wasCompleted = current.dayProgress.completedIds.contains(stepId);
    _actionErrorMessage = null;
    notifyListeners();

    try {
      await repository.setStepCompleted(stepId, completed: !wasCompleted);
      if (!_isCurrentAction(generation)) return;
      final updated = await repository.load();
      if (!_isCurrentAction(generation)) return;
      _snapshot = updated;
    } catch (_) {
      if (!_isCurrentAction(generation)) return;
      _actionErrorMessage =
          'Ops, não conseguimos atualizar esta etapa. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  bool _isCurrentLoad(int generation) =>
      !_disposed && generation == _loadGeneration;

  bool _isCurrentAction(int generation) =>
      !_disposed && generation == _actionGeneration;
}
