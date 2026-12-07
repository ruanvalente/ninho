String homeGreeting(DateTime localTime, {String? name}) {
  final greeting = switch (localTime.hour) {
    >= 5 && < 12 => 'Bom dia',
    >= 12 && < 18 => 'Boa tarde',
    _ => 'Boa noite',
  };
  final trimmed = name?.trim();
  if (trimmed == null || trimmed.isEmpty) return '$greeting!';
  final firstName = trimmed.split(RegExp(r'\s+')).first;
  return '$greeting, $firstName!';
}
