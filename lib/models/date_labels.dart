/// Pure, presentation-independent date labels in pt-BR.
///
/// Shared by History, Progress and the home summaries so the weekday name
/// and the meaning of "today" stay the same everywhere.
const List<String> _weekdays = <String>[
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

String weekdayLabel(DateTime date) => _weekdays[date.weekday - 1];

bool isSameLocalDay(DateTime a, DateTime b) {
  final localA = a.toLocal();
  final localB = b.toLocal();
  return localA.year == localB.year &&
      localA.month == localB.month &&
      localA.day == localB.day;
}
