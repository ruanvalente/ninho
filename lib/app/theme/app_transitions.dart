import 'package:material_ui/material_ui.dart';

import '../../models/entities/sensory_preferences.dart';

/// Page transitions that follow the chosen motion level (issue #9).
abstract final class AppTransitions {
  static PageTransitionsTheme forAnimationMode(AnimationMode mode) {
    return switch (mode) {
      AnimationMode.normal => const PageTransitionsTheme(),
      AnimationMode.reduced => _MappedPageTransitionsTheme(
          const <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
          },
        ),
      AnimationMode.disabled => _MappedPageTransitionsTheme(
          const <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: _InstantPageTransition(),
            TargetPlatform.iOS: _InstantPageTransition(),
            TargetPlatform.macOS: _InstantPageTransition(),
            TargetPlatform.windows: _InstantPageTransition(),
            TargetPlatform.linux: _InstantPageTransition(),
            TargetPlatform.fuchsia: _InstantPageTransition(),
          },
        ),
    };
  }
}

class _MappedPageTransitionsTheme extends PageTransitionsTheme {
  const _MappedPageTransitionsTheme(this._builders);

  final Map<TargetPlatform, PageTransitionsBuilder> _builders;

  @override
  Map<TargetPlatform, PageTransitionsBuilder> get builders => _builders;
}

class _InstantPageTransition extends PageTransitionsBuilder {
  const _InstantPageTransition();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
