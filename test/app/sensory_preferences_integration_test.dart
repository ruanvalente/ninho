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
import 'package:ninho/views/screens/activities/activity_execution_screen.dart';

void main() {
  testWidgets('Preferências salvas são aplicadas na casca da app', (
    tester,
  ) async {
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

  testWidgets(
    'preferências do sistema não são apagadas pelo modo normal do app',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(
            highContrast: true,
            reduceMotion: true,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final repository = _FakeSensoryPreferencesRepository(
        SensoryPreferences.defaults.copyWith(
          animationMode: AnimationMode.normal,
        ),
      );
      final viewModel = SensoryPreferencesViewModel(repository: repository);
      addTearDown(viewModel.dispose);
      await viewModel.load();
      await tester.pumpWidget(_buildApp(viewModel));
      await tester.pump(const Duration(seconds: 2));

      final context = tester.element(find.text('Ninho'));
      expect(Theme.of(context).colorScheme.primary, const Color(0xFF003B37));
      expect(MediaQuery.highContrastOf(context), isTrue);
      expect(MediaQuery.reduceMotionOf(context), isTrue);
      expect(MediaQuery.disableAnimationsOf(context), isFalse);
      expect(
        Theme.of(context).pageTransitionsTheme.builders[TargetPlatform.android],
        isA<FadeForwardsPageTransitionsBuilder>(),
      );

      await viewModel.update(animationMode: AnimationMode.disabled);
      await tester.pump();
      final staticContext = tester.element(find.text('Ninho'));
      expect(MediaQuery.disableAnimationsOf(staticContext), isTrue);
      final transition = Theme.of(staticContext)
          .pageTransitionsTheme
          .builders[TargetPlatform.android]!;
      expect(transition.transitionDuration, Duration.zero);
      expect(transition.reverseTransitionDuration, Duration.zero);
      expect(repository.preferences?.animationMode, AnimationMode.disabled);
      expect(repository.preferences?.contrastMode, ContrastMode.soft);
    },
  );

  for (final systemContrast in [false, true]) {
    final origin = systemContrast ? 'do sistema' : 'do app';
    testWidgets('Opção selecionada tem texto legível no alto contraste $origin', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.25;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      if (systemContrast) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(highContrast: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }

      final repository = _FakeSensoryPreferencesRepository();
      final viewModel = SensoryPreferencesViewModel(repository: repository);
      addTearDown(viewModel.dispose);
      await viewModel.load();
      await tester.pumpWidget(_buildApp(viewModel));
      await tester.pump();

      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed('/preferencias-sensoriais');
      await tester.pumpAndSettle();

      if (!systemContrast) {
        final highContrast = find.text('Alto contraste');
        await tester.ensureVisible(highContrast);
        await tester.pumpAndSettle();
        await tester.tap(highContrast);
        await tester.pumpAndSettle();
        expect(repository.preferences?.contrastMode, ContrastMode.high);
      }

      final label = find.text('Ativados');
      await tester.ensureVisible(label);
      await tester.pumpAndSettle();
      final chip = find.ancestor(of: label, matching: find.byType(ChoiceChip));
      expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
      expect(MediaQuery.highContrastOf(tester.element(label)), isTrue);

      final paragraph = tester.widget<RichText>(
        find.descendant(of: label, matching: find.byType(RichText)),
      );
      final ink = tester.widget<Ink>(
        find.descendant(of: chip, matching: find.byType(Ink)),
      );
      final foreground = paragraph.text.style!.color!;
      final background = (ink.decoration! as ShapeDecoration).color!;
      final luminance = [
        foreground.computeLuminance(),
        background.computeLuminance(),
      ]..sort();
      final ratio = (luminance.last + 0.05) / (luminance.first + 0.05);

      expect(ratio, greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets('movimento desativado no sistema chega à execução do jogo', (
    tester,
  ) async {
    final repository = _FakeSensoryPreferencesRepository(
      SensoryPreferences.defaults.copyWith(animationMode: AnimationMode.normal),
    );
    final viewModel = SensoryPreferencesViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await viewModel.load();
    await tester.pumpWidget(_buildApp(viewModel));
    await tester.pump();

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushNamed('/execucao-atividade', arguments: 'pares');
    await tester.pumpAndSettle();
    final execution = find.byType(ActivityExecutionScreen);
    expect(
      tester.widget<ActivityExecutionScreen>(execution).viewModel.animationMode,
      AnimationMode.disabled,
    );

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ActivityExecutionScreen>(execution).viewModel.animationMode,
      AnimationMode.reduced,
    );
    expect(repository.preferences?.animationMode, AnimationMode.normal);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tamanho local preserva o escalonamento não linear em tela estreita',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const deviceScaler = _DeviceTextScaler();
      final viewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(viewModel.dispose);

      final app = _buildApp(viewModel);
      await tester.pumpWidget(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: deviceScaler),
            child: app,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      final initial = MediaQuery.textScalerOf(
        tester.element(find.text('Ninho')),
      );
      expect(initial, same(deviceScaler));

      await viewModel.update(textSize: TextSize.veryLarge);
      await tester.pump();
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      navigator.pushNamed('/login');
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Que bom ter você de volta.'));
      final actual = MediaQuery.textScalerOf(context);
      expect(actual.scale(12), closeTo(deviceScaler.scale(12) * 1.4, 0.01));
      expect(actual.scale(30), closeTo(deviceScaler.scale(30) * 1.4, 0.01));
      expect(tester.takeException(), isNull);
    },
  );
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

class _DeviceTextScaler extends TextScaler {
  const _DeviceTextScaler();

  @override
  double scale(double fontSize) =>
      fontSize <= 16 ? fontSize * 1.5 : 24 + (fontSize - 16) * 1.2;

  @override
  double get textScaleFactor => 1.5;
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
