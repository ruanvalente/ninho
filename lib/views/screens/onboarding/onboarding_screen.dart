import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/onboarding_view_model.dart';

const double _contentMaxWidth = 480;

class _OnboardingContent {
  const _OnboardingContent({
    required this.title,
    required this.body,
    required this.icon,
    required this.semanticLabel,
  });

  final String title;
  final String body;
  final IconData icon;
  final String semanticLabel;
}

const List<_OnboardingContent> _steps = <_OnboardingContent>[
  _OnboardingContent(
    title: 'Um espaço para aprender no seu ritmo',
    body: 'Atividades simples e divertidas para explorar novas habilidades.',
    icon: Icons.auto_stories_outlined,
    semanticLabel: 'Ilustração de atividades',
  ),
  _OnboardingContent(
    title: 'Organize seu dia de forma visual',
    body:
        'Monte uma rotina com pequenas etapas e acompanhe o que já foi feito.',
    icon: Icons.view_week_outlined,
    semanticLabel: 'Ilustração de rotina',
  ),
  _OnboardingContent(
    title: 'Cada pequena conquista importa',
    body:
        'Acompanhe suas atividades e descubra o que funciona melhor para você.',
    icon: Icons.emoji_events_outlined,
    semanticLabel: 'Ilustração de progresso',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.viewModel,
    this.signedIn = false,
  });

  final OnboardingViewModel viewModel;
  final bool signedIn;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(widget.viewModel.initialize());
    });
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted || _navigated) return;
    setState(() {});
    final exit = widget.viewModel.exit;
    if (exit == OnboardingExit.none) return;
    _navigated = true;
    final route = exit == OnboardingExit.profileSelection
        ? '/profile-selection'
        : '/login';
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;
    final mediaQuery = MediaQuery.maybeOf(context);
    final reduceMotion =
        mediaQuery?.reduceMotion == true || mediaQuery?.disableAnimations == true;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight > 2 * AppSpacing.lg
                ? constraints.maxHeight - 2 * AppSpacing.lg
                : 0.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: availableHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                    child: viewModel.isInitializing
                        ? _buildLoading(textTheme)
                        : _buildStep(viewModel, textTheme, reduceMotion),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoading(TextTheme textTheme) {
    return Semantics(
      label: 'Carregando',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryContainer,
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Preparando sua experiência...', style: textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildStep(
    OnboardingViewModel viewModel,
    TextTheme textTheme,
    bool reduceMotion,
  ) {
    final step = _steps[viewModel.currentStep];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        NinhoProgress(
          semanticLabel:
              'Etapa ${viewModel.currentStep + 1} de ${OnboardingViewModel.totalSteps}',
          value: (viewModel.currentStep + 1) / OnboardingViewModel.totalSteps,
        ),
        const SizedBox(height: AppSpacing.xl),
        AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          child: _buildIllustration(step, viewModel.currentStep),
        ),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            step.title,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          step.body,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        _buildError(viewModel.errorMessage, textTheme),
        const SizedBox(height: AppSpacing.xl),
        _buildActions(viewModel),
      ],
    );
  }

  Widget _buildError(String? message, TextTheme textTheme) {
    return Semantics(
      liveRegion: true,
      child: message == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Expanded(
                    child: Text(
                      message,
                      style: textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildActions(OnboardingViewModel viewModel) {
    final canAct = viewModel.status == OnboardingStatus.ready;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NinhoButton(
          label: viewModel.isLastStep ? 'Começar' : 'Continuar',
          onPressed: canAct ? viewModel.continueOnboarding : null,
          isLoading: viewModel.status == OnboardingStatus.saving,
        ),
        if (viewModel.isLastStep) ...[
          const SizedBox(height: AppSpacing.sm),
          NinhoButton(
            label: widget.signedIn ? 'Pular introdução' : 'Já tenho uma conta',
            variant: NinhoButtonVariant.ghost,
            onPressed: canAct
                ? (widget.signedIn ? viewModel.skipIntroduction : viewModel.skipToLogin)
                : null,
          ),
        ],
        if (viewModel.status == OnboardingStatus.failure) ...[
          const SizedBox(height: AppSpacing.sm),
          NinhoButton(
            label: 'Tentar novamente',
            variant: NinhoButtonVariant.secondary,
            onPressed: viewModel.retry,
          ),
        ],
      ],
    );
  }

  Widget _buildIllustration(_OnboardingContent step, int index) {
    return Semantics(
      key: ValueKey<int>(index),
      label: step.semanticLabel,
      image: true,
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceContainerLow,
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              step.icon,
              size: 64,
              color: AppColors.primaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
