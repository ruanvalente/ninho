/// Pure duration label shared by History, Progress and the home summaries.
///
/// Hours and minutes when there is at least one hour, minutes above zero,
/// otherwise seconds.
String elapsedLabel(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  if (hours > 0) return '$hours h $minutes min';
  if (minutes > 0) return '$minutes min';
  return '${duration.inSeconds} s';
}
