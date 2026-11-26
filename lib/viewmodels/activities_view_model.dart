import 'package:material_ui/material_ui.dart';

import '../models/entities/activity.dart';
import '../models/repositories/activity_repository.dart';

enum ActivitiesStatus { idle, loading, success, failure }

/// State and actions for the activity catalog. Filtering is presentation
/// state; the repository remains the only source of activities.
class ActivitiesViewModel extends ChangeNotifier {
  ActivitiesViewModel({required this.repository});

  final ActivityRepository repository;

  ActivitiesStatus _status = ActivitiesStatus.idle;
  List<Activity> _activities = const <Activity>[];
  String _query = '';
  ActivityCategory? _category;
  String? _errorMessage;
  int _loadGeneration = 0;
  bool _disposed = false;

  ActivitiesStatus get status => _status;
  List<Activity> get activities => _activities;
  String get query => _query;
  ActivityCategory? get selectedCategory => _category;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ActivitiesStatus.loading;
  bool get hasFilters => _query.trim().isNotEmpty || _category != null;

  List<Activity> get visibleActivities {
    final term = _query.trim().toLowerCase();
    return _activities.where((activity) {
      if (_category != null && activity.category != _category) return false;
      if (term.isEmpty) return true;
      return activity.title.toLowerCase().contains(term) ||
          activity.description.toLowerCase().contains(term) ||
          activity.categoryLabel.toLowerCase().contains(term);
    }).toList(growable: false);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(ActivityCategory? category) {
    if (_category == category) return;
    _category = category;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasFilters) return;
    _query = '';
    _category = null;
    notifyListeners();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = ActivitiesStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final activities = await repository.getActivities();
      if (!_isCurrent(generation)) return;
      _activities = activities;
      _status = ActivitiesStatus.success;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _activities = const <Activity>[];
      _status = ActivitiesStatus.failure;
      _errorMessage =
          'Ops, não conseguimos carregar as atividades. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  Future<void> retry() => load();

  bool _isCurrent(int generation) => !_disposed && generation == _loadGeneration;
}
