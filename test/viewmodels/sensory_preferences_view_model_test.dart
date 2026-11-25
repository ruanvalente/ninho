import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  test('Estado inicial usa padrões não clínicos', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.preferences, SensoryPreferences.defaults);
    expect(viewModel.status, SensoryPreferencesStatus.idle);
    expect(viewModel.isSaving, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test('load recupera preferências salvas', () async {
    final saved = SensoryPreferences(
      soundMode: SoundMode.silent,
      animationMode: AnimationMode.reduced,
      feedbackMode: FeedbackMode.visualOnly,
      contrastMode: ContrastMode.high,
      textSize: TextSize.large,
    );
    final repository = _FakeSensoryPreferencesRepository(saved);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.preferences, saved);
    expect(viewModel.status, SensoryPreferencesStatus.idle);
  });

  test('load falha silenciosamente com padrões', () async {
    final repository = _FakeSensoryPreferencesRepository(
      null,
      shouldFail: true,
    );
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.preferences, SensoryPreferences.defaults);
    expect(viewModel.errorMessage, isNull);
  });

  test('Atualização é aplicada antes da persistência terminar', () async {
    final completer = Completer<void>();
    final repository = _FakeSensoryPreferencesRepository(
      null,
      completer: completer,
    );
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    final pending = viewModel.update(textSize: TextSize.veryLarge);

    expect(viewModel.preferences.textSize, TextSize.veryLarge);
    expect(viewModel.isSaving, isTrue);
    expect(viewModel.statusMessage, 'Aplicando preferência...');

    completer.complete();
    await pending;

    expect(repository.preferences?.textSize, TextSize.veryLarge);
    expect(viewModel.status, SensoryPreferencesStatus.success);
    expect(viewModel.isSaving, isFalse);
  });

  test('Escolha repetida não grava novamente', () async {
    final repository = _FakeSensoryPreferencesRepository(null);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.update(
      soundMode: SensoryPreferences.defaults.soundMode,
    );

    expect(repository.calls, 0);
    expect(viewModel.status, SensoryPreferencesStatus.idle);
  });

  test('Falha de persistência mantém escolha aplicada e mensagem humana',
      () async {
    final repository = _FakeSensoryPreferencesRepository(
      null,
      shouldFail: true,
    );
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.update(contrastMode: ContrastMode.high);

    expect(viewModel.preferences.contrastMode, ContrastMode.high);
    expect(viewModel.status, SensoryPreferencesStatus.failure);
    expect(
      viewModel.errorMessage,
      'A preferência foi aplicada, mas não pôde ser salva. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Mesma escolha pode ser tentada novamente após falha', () async {
    final repository = _FakeSensoryPreferencesRepository(
      null,
      shouldFail: true,
    );
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.update(contrastMode: ContrastMode.high);
    expect(viewModel.status, SensoryPreferencesStatus.failure);

    repository.shouldFail = false;
    await viewModel.update(contrastMode: ContrastMode.high);

    expect(repository.calls, 2);
    expect(viewModel.status, SensoryPreferencesStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Última atualização vence quando várias acontecem juntas', () async {
    final first = Completer<void>();
    final second = Completer<void>();
    final repository = _FakeSensoryPreferencesRepository(
      null,
      completers: <Completer<void>>[first, second],
    );
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    final pendingFirst = viewModel.update(soundMode: SoundMode.silent);
    final pendingSecond = viewModel.update(soundMode: SoundMode.enabled);

    // The second write finishes first on purpose: the queued write still has
    // to be the last one persisted.
    second.complete();
    first.complete();
    await Future.wait<void>(<Future<void>>[pendingFirst, pendingSecond]);

    expect(repository.preferences?.soundMode, SoundMode.enabled);
    expect(viewModel.preferences.soundMode, SoundMode.enabled);
    expect(viewModel.status, SensoryPreferencesStatus.success);
  });
}

SensoryPreferencesViewModel _makeViewModel({
  SensoryPreferencesRepository? repository,
}) {
  return SensoryPreferencesViewModel(
    repository: repository ?? _FakeSensoryPreferencesRepository(null),
  );
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  _FakeSensoryPreferencesRepository(
    this.preferences, {
    this.shouldFail = false,
    this.completer,
    this.completers = const <Completer<void>>[],
  });

  SensoryPreferences? preferences;
  bool shouldFail;
  final Completer<void>? completer;
  final List<Completer<void>> completers;
  int calls = 0;

  @override
  Future<SensoryPreferences?> getPreferences() async {
    if (shouldFail) throw Exception('.storage');
    return preferences;
  }

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {
    calls += 1;
    if (shouldFail) throw Exception('.storage');
    final index = calls - 1 < completers.length
        ? calls - 1
        : completers.length - 1;
    final queued = completers.isEmpty ? completer : completers[index];
    if (queued != null) await queued.future;
    this.preferences = preferences;
  }
}
