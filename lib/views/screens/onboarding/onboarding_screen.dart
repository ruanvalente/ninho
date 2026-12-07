import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/onboarding_view_model.dart';
import '../../widgets/entry_illustration_panel.dart';

class _OnboardingContent {
  const _OnboardingContent({
    required this.title,
    required this.body,
    this.icon,
  });

  final String title;
  final String body;
  final IconData? icon;
}

const List<_OnboardingContent> _steps = <_OnboardingContent>[
  _OnboardingContent(
    title: 'Um espaço para aprender no seu ritmo',
    body: 'Brinque, organize sua rotina e descubra novas atividades com calma.',
  ),
  _OnboardingContent(
    title: 'Organize seu dia de forma visual',
    body:
        'Monte uma rotina com pequenas etapas e acompanhe o que já foi feito.',
    icon: Icons.view_week_outlined,
  ),
  _OnboardingContent(
    title: 'Cada pequena conquista importa',
    body:
        'Acompanhe suas atividades e descubra o que funciona melhor para você.',
    icon: Icons.emoji_events_outlined,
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
    final height = MediaQuery.sizeOf(context).height;
    final panelHeight = (height * (height < 700 ? 0.34 : 0.50)).clamp(
      140.0,
      430.0,
    );

    return Scaffold(
      body: SafeArea(
        child: viewModel.isInitializing
            ? Center(child: _buildLoading(textTheme))
            : LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 560,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          EntryIllustrationPanel(
                            height: panelHeight,
                            showWordmark: true,
                            icon: _steps[viewModel.currentStep].icon,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                            child: _buildStep(viewModel, textTheme),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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

  Widget _buildStep(OnboardingViewModel viewModel, TextTheme textTheme) {
    final step = _steps[viewModel.currentStep];
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            step.title,
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: Container(
            width: 46,
            height: 3,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          step.body,
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        _buildError(viewModel.errorMessage, textTheme),
        const SizedBox(height: AppSpacing.lg),
        _StepIndicator(current: viewModel.currentStep),
        const SizedBox(height: AppSpacing.lg),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NinhoButton(
          label: viewModel.isLastStep ? 'Começar' : 'Continuar',
          icon: Icons.arrow_forward_rounded,
          onPressed: canAct ? viewModel.continueOnboarding : null,
          isLoading: viewModel.status == OnboardingStatus.saving,
        ),
        if (!widget.signedIn || viewModel.isLastStep) ...[
          const SizedBox(height: AppSpacing.sm),
          NinhoButton(
            label: widget.signedIn ? 'Pular introdução' : 'Já tenho uma conta',
            variant: NinhoButtonVariant.ghost,
            onPressed: canAct
                ? (widget.signedIn
                      ? viewModel.skipIntroduction
                      : viewModel.skipToLogin)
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
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});
  final int current;

  @override
  Widget build(BuildContext context) {
    const total = OnboardingViewModel.totalSteps;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Etapa ${current + 1} de $total',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < total; index++)
            Container(
              width: index == current ? 23 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: index == current
                    ? colors.primary
                    : colors.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
        ],
      ),
    );
  }
}
