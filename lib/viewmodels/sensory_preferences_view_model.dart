import 'package:material_ui/material_ui.dart';

import '../models/entities/sensory_preferences.dart';
import '../models/repositories/sensory_preferences_repository.dart';

enum SensoryPreferencesStatus { idle, saving, success, failure }

/// App-level state for sensory choices, applied before persistence settles.
class SensoryPreferencesViewModel extends ChangeNotifier {
  SensoryPreferencesViewModel({
    required this.repository,
    SensoryPreferences? initialPreferences,
  }) : _preferences = initialPreferences ?? SensoryPreferences.defaults;

  final SensoryPreferencesRepository repository;

  SensoryPreferences _preferences;
  SensoryPreferencesStatus _status = SensoryPreferencesStatus.idle;
  String? _errorMessage;
  int _revision = 0;
  Future<void> _pendingSave = Future<void>.value();

  SensoryPreferences get preferences => _preferences;
  SensoryPreferencesStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _status == SensoryPreferencesStatus.saving;

  /// Short text for screen readers while a choice is being saved.
  String? get statusMessage => isSaving ? 'Aplicando preferência...' : null;

  Future<void> load() async {
    try {
      _preferences = await repository.getPreferences() ??
          SensoryPreferences.defaults;
    } catch (_) {
      _preferences = SensoryPreferences.defaults;
    }
    _errorMessage = null;
    _status = SensoryPreferencesStatus.idle;
    notifyListeners();
  }

  Future<void> update({
    SoundMode? soundMode,
    AnimationMode? animationMode,
    FeedbackMode? feedbackMode,
    ContrastMode? contrastMode,
    TextSize? textSize,
  }) async {
    final updated = _preferences.copyWith(
      soundMode: soundMode,
      animationMode: animationMode,
      feedbackMode: feedbackMode,
      contrastMode: contrastMode,
      textSize: textSize,
    );
    // After a failure the same tap must be able to retry the failed write.
    if (updated == _preferences && _status != SensoryPreferencesStatus.failure) {
      return;
    }

    final revision = ++_revision;
    _preferences = updated;
    _errorMessage = null;
    _status = SensoryPreferencesStatus.saving;
    notifyListeners();

    // Serialize writes so an older save finishing later cannot overwrite the
    // newest choice. A failed write must not poison the rest of the queue.
    final save = _pendingSave.then<void>(
      (_) => repository.savePreferences(updated),
    );
    _pendingSave = save.catchError((Object _) {});

    try {
      await save;
      if (revision == _revision) {
        _status = SensoryPreferencesStatus.success;
      }
    } catch (_) {
      if (revision == _revision) {
        _status = SensoryPreferencesStatus.failure;
        _errorMessage =
            'A preferência foi aplicada, mas não pôde ser salva. Tente novamente em instantes.';
      }
    }
    if (revision == _revision) notifyListeners();
  }
}
