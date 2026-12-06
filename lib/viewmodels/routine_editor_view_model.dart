import 'package:material_ui/material_ui.dart';

import '../models/entities/routine.dart';
import '../models/repositories/routine_repository.dart';

enum RoutineEditorStatus { idle, loading, saving, success, saveFailure, failure }

/// Draft state and actions for creating or editing the single routine.
///
/// Validation lives here, never in the widgets. The ViewModel knows no routes
/// and no `BuildContext`, so it can return whether a save succeeded.
class RoutineEditorViewModel extends ChangeNotifier {
  RoutineEditorViewModel({required this.repository});

  final RoutineRepository repository;

  RoutineEditorStatus _status = RoutineEditorStatus.idle;
  String _name = '';
  String _description = '';
  List<RoutineStep> _steps = <RoutineStep>[];
  String? _nameError;
  String? _stepsError;
  String? _errorMessage;
  bool _isNew = true;
  int _loadGeneration = 0;
  int _saveGeneration = 0;
  bool _disposed = false;

  RoutineEditorStatus get status => _status;
  String get name => _name;
  String get description => _description;
  List<RoutineStep> get steps => List<RoutineStep>.unmodifiable(_steps);
  String? get nameError => _nameError;
  String? get stepsError => _stepsError;
  String? get errorMessage => _errorMessage;
  bool get isNew => _isNew;
  bool get isSaving => _status == RoutineEditorStatus.saving;
  bool get isLoading => _status == RoutineEditorStatus.loading;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = RoutineEditorStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await repository.load();
      if (!_isCurrentLoad(generation)) return;
      final routine = snapshot.routine;
      _isNew = routine == null;
      _name = routine?.name ?? '';
      _description = routine?.description ?? '';
      _steps = routine?.steps ?? <RoutineStep>[];
      _nameError = null;
      _stepsError = null;
      _status = RoutineEditorStatus.idle;
    } catch (_) {
      if (!_isCurrentLoad(generation)) return;
      _status = RoutineEditorStatus.failure;
      _errorMessage =
          'Ops, não conseguimos carregar a rotina. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  void updateName(String value) {
    _name = value;
    if (_name.trim().isNotEmpty) _nameError = null;
    _errorMessage = null;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void addStep() {
    _steps = <RoutineStep>[
      ..._steps,
      RoutineStep(
        id: 'step-${DateTime.now().microsecondsSinceEpoch}',
        title: '',
      ),
    ];
    _stepsError = null;
    _errorMessage = null;
    notifyListeners();
  }

  void updateStepTitle(String id, String title) {
    _steps = _steps
        .map((step) => step.id == id ? step.copyWith(title: title) : step)
        .toList();
    if (_steps.every((step) => step.title.trim().isNotEmpty)) _stepsError = null;
    _errorMessage = null;
    notifyListeners();
  }

  void removeStep(String id) {
    _steps = _steps.where((step) => step.id != id).toList();
    _errorMessage = null;
    notifyListeners();
  }

  /// Swaps with the visible neighbour. Explicit arrows avoid ambiguous drag
  /// gestures for children and screen-reader users.
  void moveStep(String id, {required bool up}) {
    final index = _steps.indexWhere((step) => step.id == id);
    final neighbour = up ? index - 1 : index + 1;
    if (index < 0 || neighbour < 0 || neighbour >= _steps.length) return;

    final reordered = List<RoutineStep>.from(_steps);
    final moved = reordered.removeAt(index);
    reordered.insert(neighbour, moved);
    _steps = reordered;
    notifyListeners();
  }

  Future<bool> save() async {
    final hasName = _name.trim().isNotEmpty;
    final hasSteps = _steps.isNotEmpty;
    final everyStepNamed = _steps.every((step) => step.title.trim().isNotEmpty);

    _nameError = hasName ? null : 'Dê um nome para a rotina.';
    _stepsError = !hasSteps
        ? 'Adicione pelo menos uma etapa.'
        : (!everyStepNamed ? 'Dê um nome para cada etapa.' : null);
    if (!hasName || !hasSteps || !everyStepNamed) {
      notifyListeners();
      return false;
    }

    final generation = ++_saveGeneration;
    _status = RoutineEditorStatus.saving;
    _errorMessage = null;
    notifyListeners();

    final routine = Routine(
      name: _name.trim(),
      description: _description.trim(),
      steps: _steps
          .map((step) => step.copyWith(title: step.title.trim()))
          .toList(),
    );

    try {
      if (!_isNew) {
        // The draft may outlive the routine it edits: re-read the store
        // right before writing, so a routine deleted after the editor
        // opened is never brought back by this save.
        final stored = await repository.load();
        if (!_isCurrentSave(generation)) return false;
        if (stored.routine == null) {
          _status = RoutineEditorStatus.saveFailure;
          _errorMessage =
              'Ops, essa rotina não existe mais. Você pode criar uma nova quando quiser.';
          notifyListeners();
          return false;
        }
      }
      await repository.save(routine);
      if (!_isCurrentSave(generation)) return false;
      _status = RoutineEditorStatus.success;
      notifyListeners();
      return true;
    } catch (_) {
      if (!_isCurrentSave(generation)) return false;
      _status = RoutineEditorStatus.saveFailure;
      _errorMessage =
          'Ops, não conseguimos salvar a rotina. Tente novamente em instantes.';
      notifyListeners();
      return false;
    }
  }

  bool _isCurrentLoad(int generation) =>
      !_disposed && generation == _loadGeneration;

  bool _isCurrentSave(int generation) =>
      !_disposed && generation == _saveGeneration;
}
