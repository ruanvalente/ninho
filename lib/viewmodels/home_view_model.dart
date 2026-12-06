import 'package:material_ui/material_ui.dart';

import '../models/entities/child_profile.dart';
import '../models/entities/home_summary.dart';
import '../models/repositories/child_profile_repository.dart';
import '../models/repositories/home_repository.dart';

enum HomeStatus { idle, loading, success, failure }

/// State for the child home: greeting from the local profile and calm cards
/// from a temporary read model. No clinical inference is made here.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this.homeRepository,
    required this.childProfileRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final HomeRepository homeRepository;
  final ChildProfileRepository childProfileRepository;
  final DateTime Function() _now;

  HomeStatus _status = HomeStatus.idle;
  HomeSummary? _summary;
  String? _childName;
  String? _errorMessage;
  int _loadGeneration = 0;
  bool _disposed = false;

  HomeStatus get status => _status;
  HomeSummary? get summary => _summary;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == HomeStatus.loading;

  String get headline {
    final name = _childName?.trim();
    final suffix = name == null || name.isEmpty ? '!' : ', $name 👋';
    return '$_greeting$suffix';
  }

  /// Personalizes the sample achievement without storing child data in the
  /// read model. The fallback keeps the message natural for an empty profile.
  String? get achievementMessage {
    final message = _summary?.achievement?.message;
    if (message == null) return null;
    final name = _childName?.trim();
    return message.replaceAll('{name}', name == null || name.isEmpty ? '' : ', $name');
  }

  String get _greeting {
    final hour = _now().hour;
    if (hour < 12) return 'Bom dia';
    if (hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    final hadContent = _summary != null;
    if (!hadContent) {
      _status = HomeStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait<Object?>(<Future<Object?>>[
        homeRepository.getSummary(),
        childProfileRepository.getProfile().catchError((Object _) => null),
      ]);
      if (!_isCurrent(generation)) return;
      _summary = results[0] as HomeSummary;
      _childName = (results[1] as ChildProfile?)?.name;
      _status = HomeStatus.success;
    } catch (_) {
      if (!_isCurrent(generation) || hadContent) return;
      _status = HomeStatus.failure;
      _errorMessage =
          'Não foi possível carregar sua página inicial. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  Future<void> retry() => load();

  bool _isCurrent(int generation) => !_disposed && generation == _loadGeneration;
}
