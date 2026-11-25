import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';

void main() {
  test('DefaultChildProfileRepository persiste e lê o perfil mínimo', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultChildProfileRepository();
    final createdAt = DateTime.utc(2026, 11, 25, 10);
    final profile = ChildProfile(
      id: 'perfil-1',
      name: 'Luna',
      ageRange: ChildAgeRange.fourToSix,
      avatar: ChildAvatar.star,
      favoriteActivities: const <FavoriteActivity>[
        FavoriteActivity.matchingPairs,
        FavoriteActivity.morningRoutine,
      ],
      createdAt: createdAt,
      updatedAt: createdAt,
    );

    expect(await repository.getProfile(), isNull);

    await repository.saveProfile(profile);
    final restored = await repository.getProfile();

    expect(restored, isNotNull);
    expect(restored!.id, 'perfil-1');
    expect(restored.name, 'Luna');
    expect(restored.ageRange, ChildAgeRange.fourToSix);
    expect(restored.avatar, ChildAvatar.star);
    expect(
      restored.favoriteActivities,
      <FavoriteActivity>[
        FavoriteActivity.matchingPairs,
        FavoriteActivity.morningRoutine,
      ],
    );
    expect(restored.createdAt, createdAt);
    expect(restored.isConfigured, isTrue);
  });

  test('Leitura ignora JSON inválido e valores desconhecidos', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': 'json-invalido',
    });
    const repository = DefaultChildProfileRepository();

    expect(await repository.getProfile(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': jsonEncode(<String, dynamic>{
        'id': 'perfil-2',
        'name': 'Bento',
        'ageRange': 'faixa-desconhecida',
        'avatar': 'avatar-desconhecido',
        'favoriteActivities': <Object?>['feelings', 'inexistente', 42],
        'createdAt': '2026-11-25T00:00:00.000Z',
        'updatedAt': '2026-11-25T00:00:00.000Z',
      }),
    });
    final restored = await repository.getProfile();

    expect(restored?.name, 'Bento');
    expect(restored?.ageRange, isNull);
    expect(restored?.avatar, isNull);
    expect(restored?.favoriteActivities, <FavoriteActivity>[
      FavoriteActivity.feelings,
    ]);
  });

  test('Leitura ignora JSON não-map e tipos escalares inesperados', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': '["nao", "e", "mapa"]',
    });
    const repository = DefaultChildProfileRepository();

    expect(await repository.getProfile(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': jsonEncode(<String, dynamic>{
        'id': 42,
        'name': <String>['Luna'],
        'ageRange': <String>['fourToSix'],
        'avatar': 7,
        'favoriteActivities': <Object?>['matchingPairs', 1, <String>['feelings']],
        'createdAt': 123,
        'updatedAt': <String>[],
      }),
    });
    final restored = await repository.getProfile();

    expect(restored, isNotNull);
    expect(restored!.id, isEmpty);
    expect(restored.name, isEmpty);
    expect(restored.ageRange, isNull);
    expect(restored.avatar, isNull);
    expect(restored.favoriteActivities, <FavoriteActivity>[
      FavoriteActivity.matchingPairs,
    ]);
  });

  test('clearProfile remove o perfil salvo', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultChildProfileRepository();
    await repository.saveProfile(
      ChildProfile(
        id: 'perfil-3',
        name: '',
        createdAt: DateTime.utc(2026, 11, 25),
        updatedAt: DateTime.utc(2026, 11, 25),
      ),
    );

    await repository.clearProfile();

    expect(await repository.getProfile(), isNull);
  });
}
