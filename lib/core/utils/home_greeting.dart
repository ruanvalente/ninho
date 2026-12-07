String homeGreeting(DateTime localTime, {String? name}) {
  final greeting = switch (localTime.hour) {
    >= 5 && < 12 => 'Bom dia',
    >= 12 && < 18 => 'Boa tarde',
    _ => 'Boa noite',
  };
  final firstName = firstGreetingName(name);
  return firstName == null ? '$greeting!' : '$greeting, $firstName!';
}

String? firstGreetingName(String? name) {
  final trimmed = name?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed.split(RegExp(r'\s+')).first;
}
