import 'package:material_ui/material_ui.dart';

import '../models/entities/sensory_preferences.dart';
import '../viewmodels/sensory_preferences_view_model.dart';

/// Exposes app-level sensory choices to descendants without a new dependency.
class SensoryPreferencesScope extends InheritedNotifier<SensoryPreferencesViewModel> {
  const SensoryPreferencesScope({
    super.key,
    required SensoryPreferencesViewModel viewModel,
    required super.child,
  }) : super(notifier: viewModel);

  static SensoryPreferencesViewModel of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<SensoryPreferencesScope>();
    assert(scope?.notifier != null, 'SensoryPreferencesScope is missing');
    return scope!.notifier!;
  }

  /// Whether a future feedback event may emit a sound.
  static bool soundEnabled(BuildContext context) =>
      of(context).preferences.soundMode == SoundMode.enabled;

  /// Sound is only used when the user chose visual plus sound feedback.
  static bool soundFeedbackEnabled(BuildContext context) {
    final preferences = of(context).preferences;
    return preferences.soundMode == SoundMode.enabled &&
        preferences.feedbackMode == FeedbackMode.visualAndSound;
  }
}
