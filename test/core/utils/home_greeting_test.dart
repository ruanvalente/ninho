import 'package:flutter_test/flutter_test.dart';
import 'package:ninho/core/utils/home_greeting.dart';

void main() {
  test('Saudação respeita as fronteiras do horário local', () {
    final cases = <(int, int, String)>[
      (0, 0, 'Boa noite!'),
      (4, 59, 'Boa noite!'),
      (5, 0, 'Bom dia!'),
      (11, 59, 'Bom dia!'),
      (12, 0, 'Boa tarde!'),
      (17, 59, 'Boa tarde!'),
      (18, 0, 'Boa noite!'),
      (23, 59, 'Boa noite!'),
    ];
    for (final (hour, minute, expected) in cases) {
      expect(homeGreeting(DateTime(2026, 12, 7, hour, minute)), expected);
    }
  });

  test('Primeiro nome mantém acentos e ignora espaços extras', () {
    final time = DateTime(2026, 12, 7, 14);
    expect(homeGreeting(time, name: '  Íris   Maria  '), 'Boa tarde, Íris!');
    expect(homeGreeting(time, name: 'Ana-Luiza Silva'), 'Boa tarde, Ana-Luiza!');
    expect(homeGreeting(time, name: '  '), 'Boa tarde!');
  });
}
