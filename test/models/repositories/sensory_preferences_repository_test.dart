import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';

void main() {
  test('DefaultSensoryPreferencesRepository persiste e lê as escolhas', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultSensoryPreferencesRepository();
    const preferences = SensoryPreferences(
      soundMode: SoundMode.silent,
      animationMode: AnimationMode.disabled,
      feedbackMode: FeedbackMode.visualAndSound,
      contrastMode: ContrastMode.high,
      textSize: TextSize.veryLarge,
    );

    expect(await repository.getPreferences(), isNull);

    await repository.savePreferences(preferences);

    expect(await repository.getPreferences(), preferences);
  });

  test('Leitura usa padrões para JSON inválido ou não-map', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sensory_preferences': 'json-invalido',
    });
    const repository = DefaultSensoryPreferencesRepository();

    expect(await repository.getPreferences(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'sensory_preferences': '["nao", "e", "mapa"]',
    });

    expect(await repository.getPreferences(), isNull);
  });

  test('Leitura ignora ids desconhecidos e tipos inesperados', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sensory_preferences': jsonEncode(<String, Object>{
        'soundMode': 'desconhecido',
        'animationMode': 42,
        'feedbackMode': <String>['visualOnly'],
        'contrastMode': 'high',
        'textSize': 'grande',
      }),
    });
    const repository = DefaultSensoryPreferencesRepository();

    final restored = await repository.getPreferences();

    expect(restored, SensoryPreferences.defaults.copyWith(
      contrastMode: ContrastMode.high,
    ));
  });
}
