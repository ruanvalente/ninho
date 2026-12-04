import 'package:material_ui/material_ui.dart';

import '../models/entities/activity_session.dart';
import '../models/repositories/activity_session_repository.dart';

enum HistoryStatus { idle, loading, ready, empty, failure }

/// One day of finished sessions, most recent day first.
class HistoryDayGroup {
  const HistoryDayGroup({required this.date, required this.sessions});

  /// Local calendar day of the sessions' [ActivitySession.finishedAt].
  final DateTime date;
  final List<ActivitySession> sessions;

  static const List<String> _weekdays = <String>[
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];

  static const List<String> _months = <String>[
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  String get label =>
      '${_weekdays[date.weekday - 1]}, ${date.day} de ${_months[date.month - 1]}';
}

/// State and actions for the History screen: finished sessions grouped by
/// local date, most recent first. Shows participation only — no clinical
/// meaning is attached to a finished session.
class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({required this.repository});

  final ActivitySessionRepository repository;

  HistoryStatus _status = HistoryStatus.idle;
  List<HistoryDayGroup> _groups = <HistoryDayGroup>[];
  String? _errorMessage;
  int _loadGeneration = 0;
  bool _disposed = false;

  HistoryStatus get status => _status;
  List<HistoryDayGroup> get groups => _groups;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = HistoryStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final sessions = await repository.load();
      if (!_isCurrent(generation)) return;
      _groups = _groupByDate(sessions);
      _status = _groups.isEmpty ? HistoryStatus.empty : HistoryStatus.ready;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _status = HistoryStatus.failure;
      _errorMessage =
          'Ops, não conseguimos carregar seu histórico. Tente novamente em instantes.';
    }
    if (_isCurrent(generation)) notifyListeners();
  }

  Future<void> retry() => load();

  static List<HistoryDayGroup> _groupByDate(List<ActivitySession> sessions) {
    final byDay = <DateTime, List<ActivitySession>>{};
    for (final session in sessions) {
      final finishedAt = (session.finishedAt ?? session.startedAt).toLocal();
      final day = DateTime(finishedAt.year, finishedAt.month, finishedAt.day);
      (byDay[day] ??= <ActivitySession>[]).add(session);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    return days
        .map((day) => HistoryDayGroup(date: day, sessions: byDay[day]!))
        .toList();
  }

  bool _isCurrent(int generation) => !_disposed && generation == _loadGeneration;
}
