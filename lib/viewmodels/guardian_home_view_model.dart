import 'package:material_ui/material_ui.dart';

import '../core/utils/home_greeting.dart';
import '../models/entities/guardian_home_summary.dart';
import '../models/repositories/guardian_home_repository.dart';

enum GuardianHomeStatus { idle, loading, success, failure }

/// State for the guardian home. No clinical inference or comparison is made.
class GuardianHomeViewModel extends ChangeNotifier {
  GuardianHomeViewModel({
    required this.repository,
    this.accountDisplayName,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final GuardianHomeRepository repository;
  final String? accountDisplayName;
  final DateTime Function() _now;

  GuardianHomeStatus _status = GuardianHomeStatus.idle;
  GuardianHomeSummary? _summary;
  String? _errorMessage;
  int _loadGeneration = 0;
  bool _disposed = false;

  GuardianHomeStatus get status => _status;
  GuardianHomeSummary? get summary => _summary;
  String? get errorMessage => _errorMessage;

  String get greeting => homeGreeting(_now().toLocal(), name: accountDisplayName);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    final hadContent = _summary != null;
    if (!hadContent) {
      _status = GuardianHomeStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final summary = await repository.getSummary();
      if (!_isCurrent(generation)) return;
      _summary = summary;
      _status = GuardianHomeStatus.success;
    } catch (_) {
      if (!_isCurrent(generation) || hadContent) return;
      _status = GuardianHomeStatus.failure;
      _errorMessage = 'Não foi possível carregar o resumo agora. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  Future<void> retry() => load();

  bool _isCurrent(int generation) =>
      !_disposed && generation == _loadGeneration;
}
