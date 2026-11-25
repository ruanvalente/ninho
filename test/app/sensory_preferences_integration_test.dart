import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/app/sensory_preferences_scope.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Preferências salvas são aplicadas na casca da app', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final repository = _FakeSensoryPreferencesRepository(
      SensoryPreferences.defaults.copyWith(
        animationMode: AnimationMode.disabled,
        contrastMode: ContrastMode.high,
        textSize: TextSize.large,
      ),
    );
    final viewModel = SensoryPreferencesViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await tester.pumpWidget(_buildApp(viewModel));
    await tester.pump(const Duration(milliseconds: 1));

    final context = tester.element(find.text('Ninho'));
    final mediaQuery = MediaQuery.of(context);
    final theme = Theme.of(context);

    expect(theme.colorScheme.primary, const Color(0xFF003B37));
    expect(mediaQuery.highContrast, isTrue);
    expect(mediaQuery.reduceMotion, isTrue);
    expect(mediaQuery.disableAnimations, isTrue);
    expect(mediaQuery.textScaler.scale(16), closeTo(1.5 * 1.2 * 16, 0.01));
    expect(
      theme.pageTransitionsTheme.builders[TargetPlatform.android].runtimeType
          .toString(),
      contains('_InstantPageTransition'),
    );
  });

  testWidgets('Mudança é aplicada de imediato e persistida', (tester) async {
    final repository = _FakeSensoryPreferencesRepository();
    final viewModel = SensoryPreferencesViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await tester.pumpWidget(_buildApp(viewModel));
    await tester.pump(const Duration(seconds: 2));

    var context = tester.element(find.text('Ninho'));
    expect(SensoryPreferencesScope.soundFeedbackEnabled(context), isFalse);

    await viewModel.update(
      animationMode: AnimationMode.normal,
      contrastMode: ContrastMode.soft,
      feedbackMode: FeedbackMode.visualAndSound,
      textSize: TextSize.veryLarge,
    );
    await tester.pump();

    context = tester.element(find.text('Ninho'));
    final mediaQuery = MediaQuery.of(context);

    expect(mediaQuery.highContrast, isFalse);
    expect(mediaQuery.reduceMotion, isFalse);
    expect(mediaQuery.disableAnimations, isFalse);
    expect(mediaQuery.textScaler.scale(16), closeTo(1.4 * 16, 0.01));
    expect(SensoryPreferencesScope.soundEnabled(context), isTrue);
    expect(SensoryPreferencesScope.soundFeedbackEnabled(context), isTrue);
    expect(repository.preferences?.textSize, TextSize.veryLarge);
    expect(repository.preferences?.animationMode, AnimationMode.normal);
  });
}

Widget _buildApp(SensoryPreferencesViewModel viewModel) {
  return NinhoApp(
    startupRepository: _PendingStartupRepository(),
    authRepository: LocalAuthRepository(),
    onboardingRepository: _FakeOnboardingRepository(),
    childProfileRepository: _FakeChildProfileRepository(),
    sensoryPreferencesViewModel: viewModel,
  );
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  _FakeSensoryPreferencesRepository([this.preferences]);

  SensoryPreferences? preferences;

  @override
  Future<SensoryPreferences?> getPreferences() async => preferences;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {
    this.preferences = preferences;
  }
}

class _PendingStartupRepository implements StartupRepository {
  @override
  Future<StartupDestination> getInitialDestination() =>
      Completer<StartupDestination>().future;
}

class _FakeOnboardingRepository implements OnboardingRepository {
  @override
  Future<bool> isCompleted() async => false;

  @override
  Future<void> markCompleted() async {}
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  @override
  Future<ChildProfile?> getProfile() async => null;

  @override
  Future<void> saveProfile(ChildProfile profile) async {}

  @override
  Future<void> clearProfile() async {}
}
