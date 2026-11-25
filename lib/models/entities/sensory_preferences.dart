/// Sound behavior for app feedback. No audio asset is required in the MVP.
enum SoundMode {
  enabled('enabled', 'Ativados'),
  silent('silent', 'Desativados (Silencioso)');

  const SoundMode(this.id, this.label);

  final String id;
  final String label;

  static SoundMode? fromId(String? id) {
    for (final value in SoundMode.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Motion level applied to page transitions and implicit animation durations.
enum AnimationMode {
  normal('normal', 'Normais'),
  reduced('reduced', 'Reduzidas'),
  disabled('disabled', 'Desativadas (Estático)');

  const AnimationMode(this.id, this.label);

  final String id;
  final String label;

  static AnimationMode? fromId(String? id) {
    for (final value in AnimationMode.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Channel used when an action completes. Sound is gated by [SoundMode].
enum FeedbackMode {
  visualOnly('visualOnly', 'Apenas Visual'),
  visualAndSound('visualAndSound', 'Visual + Som delicado');

  const FeedbackMode(this.id, this.label);

  final String id;
  final String label;

  static FeedbackMode? fromId(String? id) {
    for (final value in FeedbackMode.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Visual contrast level. High contrast keeps Serene Nest shapes and type.
enum ContrastMode {
  soft('soft', 'Tons Suaves (Padrão Calmo)'),
  high('high', 'Alto Contraste');

  const ContrastMode(this.id, this.label);

  final String id;
  final String label;

  static ContrastMode? fromId(String? id) {
    for (final value in ContrastMode.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Text size multiplier applied at the app root, independent of OS settings.
enum TextSize {
  normal('normal', 'Normal', 1.0),
  large('large', 'Grande', 1.2),
  veryLarge('veryLarge', 'Muito grande', 1.4);

  const TextSize(this.id, this.label, this.scale);

  final String id;
  final String label;
  final double scale;

  static TextSize? fromId(String? id) {
    for (final value in TextSize.values) {
      if (value.id == id) return value;
    }
    return null;
  }
}

/// Non-clinical accessibility choices persisted locally in the MVP.
class SensoryPreferences {
  const SensoryPreferences({
    this.soundMode = SoundMode.enabled,
    this.animationMode = AnimationMode.reduced,
    this.feedbackMode = FeedbackMode.visualOnly,
    this.contrastMode = ContrastMode.soft,
    this.textSize = TextSize.normal,
  });

  static const SensoryPreferences defaults = SensoryPreferences();

  final SoundMode soundMode;
  final AnimationMode animationMode;
  final FeedbackMode feedbackMode;
  final ContrastMode contrastMode;
  final TextSize textSize;

  SensoryPreferences copyWith({
    SoundMode? soundMode,
    AnimationMode? animationMode,
    FeedbackMode? feedbackMode,
    ContrastMode? contrastMode,
    TextSize? textSize,
  }) {
    return SensoryPreferences(
      soundMode: soundMode ?? this.soundMode,
      animationMode: animationMode ?? this.animationMode,
      feedbackMode: feedbackMode ?? this.feedbackMode,
      contrastMode: contrastMode ?? this.contrastMode,
      textSize: textSize ?? this.textSize,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'soundMode': soundMode.id,
        'animationMode': animationMode.id,
        'feedbackMode': feedbackMode.id,
        'contrastMode': contrastMode.id,
        'textSize': textSize.id,
      };

  factory SensoryPreferences.fromJson(Map<String, dynamic> json) {
    return SensoryPreferences(
      soundMode: SoundMode.fromId(_readId(json['soundMode'])) ??
          SensoryPreferences.defaults.soundMode,
      animationMode: AnimationMode.fromId(_readId(json['animationMode'])) ??
          SensoryPreferences.defaults.animationMode,
      feedbackMode: FeedbackMode.fromId(_readId(json['feedbackMode'])) ??
          SensoryPreferences.defaults.feedbackMode,
      contrastMode: ContrastMode.fromId(_readId(json['contrastMode'])) ??
          SensoryPreferences.defaults.contrastMode,
      textSize: TextSize.fromId(_readId(json['textSize'])) ??
          SensoryPreferences.defaults.textSize,
    );
  }

  static String? _readId(Object? value) => value is String ? value : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensoryPreferences &&
          soundMode == other.soundMode &&
          animationMode == other.animationMode &&
          feedbackMode == other.feedbackMode &&
          contrastMode == other.contrastMode &&
          textSize == other.textSize;

  @override
  int get hashCode => Object.hash(
        soundMode,
        animationMode,
        feedbackMode,
        contrastMode,
        textSize,
      );
}
