import 'package:material_ui/material_ui.dart';

import '../../models/entities/sensory_preferences.dart';

class AppAccessibility {
  AppAccessibility(MediaQueryData system, SensoryPreferences preferences)
    : highContrast =
          system.highContrast || preferences.contrastMode == ContrastMode.high,
      animationMode = _resolveMotion(system, preferences.animationMode),
      _textMultiplier = preferences.textSize.scale;

  final bool highContrast;
  final AnimationMode animationMode;
  final double _textMultiplier;

  MediaQueryData applyTo(MediaQueryData data) => data.copyWith(
    highContrast: highContrast,
    reduceMotion: animationMode != AnimationMode.normal,
    disableAnimations: animationMode == AnimationMode.disabled,
    textScaler: _textMultiplier == 1
        ? data.textScaler
        : _AppTextScaler(data.textScaler, _textMultiplier),
  );

  static AnimationMode _resolveMotion(
    MediaQueryData system,
    AnimationMode app,
  ) {
    if (system.disableAnimations) return AnimationMode.disabled;
    return system.reduceMotion && app == AnimationMode.normal
        ? AnimationMode.reduced
        : app;
  }
}

class _AppTextScaler extends TextScaler {
  const _AppTextScaler(this.system, this.multiplier);

  final TextScaler system;
  final double multiplier;

  @override
  double scale(double fontSize) => system.scale(fontSize) * multiplier;

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is _AppTextScaler &&
      other.system == system &&
      other.multiplier == multiplier;

  @override
  int get hashCode => Object.hash(system, multiplier);
}
