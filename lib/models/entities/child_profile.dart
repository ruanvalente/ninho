/// Faixa etária aproximada escolhida no setup; evita data de nascimento exata.
enum ChildAgeRange {
  fourToSix('fourToSix', '4 a 6 anos'),
  sevenToNine('sevenToNine', '7 a 9 anos'),
  tenToTwelve('tenToTwelve', '10 a 12 anos'),
  thirteenPlus('thirteenPlus', '13+ anos');

  const ChildAgeRange(this.id, this.label);

  final String id;
  final String label;

  static ChildAgeRange? fromId(String? id) {
    for (final value in ChildAgeRange.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Ilustração simples do perfil. Os ícones são resolvidos apenas na View.
enum ChildAvatar {
  lion('lion', 'Leãozinho Calmo'),
  child('child', 'Menino'),
  headphones('headphones', 'Fones'),
  bird('bird', 'Passarinho'),
  star('star', 'Estrela');

  const ChildAvatar(this.id, this.label);

  final String id;
  final String label;

  static ChildAvatar? fromId(String? id) {
    for (final value in ChildAvatar.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Atividades iniciais do MVP que podem ser marcadas como favoritas.
enum FavoriteActivity {
  matchingPairs('matchingPairs', 'Encontre os pares'),
  findObject('findObject', 'Encontre o objeto'),
  feelings('feelings', 'Como ele está se sentindo?'),
  sequence('sequence', 'O que vem depois?'),
  morningRoutine('morningRoutine', 'Minha rotina da manhã');

  const FavoriteActivity(this.id, this.label);

  final String id;
  final String label;

  static FavoriteActivity? fromId(String? id) {
    for (final value in FavoriteActivity.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Perfil mínimo e não clínico da criança, persistido localmente no MVP.
class ChildProfile {
  ChildProfile({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.ageRange,
    this.avatar,
    List<FavoriteActivity> favoriteActivities = const <FavoriteActivity>[],
  }) : favoriteActivities = List<FavoriteActivity>.unmodifiable(
          favoriteActivities,
        );

  final String id;
  final String name;
  final ChildAgeRange? ageRange;
  final ChildAvatar? avatar;
  final List<FavoriteActivity> favoriteActivities;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Um perfil adiado não expõe nome nem preferências até ser completado.
  bool get isConfigured => name.trim().isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'ageRange': ageRange?.id,
        'avatar': avatar?.id,
        'favoriteActivities':
            favoriteActivities.map((activity) => activity.id).toList(),
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    final rawFavorites = json['favoriteActivities'];

    return ChildProfile(
      id: _readString(json['id']),
      name: _readString(json['name']),
      ageRange: ChildAgeRange.fromId(_readString(json['ageRange'])),
      avatar: ChildAvatar.fromId(_readString(json['avatar'])),
      favoriteActivities: rawFavorites is List
          ? rawFavorites
              .whereType<String>()
              .map(FavoriteActivity.fromId)
              .whereType<FavoriteActivity>()
              .toList()
          : const <FavoriteActivity>[],
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  static String _readString(Object? value) => value is String ? value : '';

  static DateTime _readDate(Object? value) {
    final parsed = value is String ? DateTime.tryParse(value) : null;
    return (parsed ?? DateTime.fromMillisecondsSinceEpoch(0)).toUtc();
  }
}
