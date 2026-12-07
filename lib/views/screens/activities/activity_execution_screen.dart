import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/sensory_preferences_scope.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity_session.dart';
import '../../../models/entities/memory_pair.dart';
import '../../../models/entities/sensory_preferences.dart';
import '../../../viewmodels/activity_session_view_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/memory_card.dart';

const double _executionMaxWidth = 560;
const double _feedbackAreaMinHeight = 56;
const String _completionBadgeLabel = 'Brincadeira concluída com serenidade';

/// Distraction-free execution of one activity, outside the persistent shell.
class ActivityExecutionScreen extends StatefulWidget {
  const ActivityExecutionScreen({super.key, required this.viewModel});

  final ActivitySessionViewModel viewModel;

  @override
  State<ActivityExecutionScreen> createState() =>
      _ActivityExecutionScreenState();
}

class _ActivityExecutionScreenState extends State<ActivityExecutionScreen> {
  final FocusNode _exitFocusNode = FocusNode(debugLabel: 'sair-atividade');
  final FocusNode _continueFocusNode = FocusNode(
    debugLabel: 'continuar-atividade',
  );
  final FocusNode _confirmExitFocusNode = FocusNode(
    debugLabel: 'confirmar-saida-atividade',
  );
  final FocusNode _resultFocusNode = FocusNode(debugLabel: 'resultado-atividade');
  bool _resultFocusRequested = false;
  bool _precachedArt = false;
  bool _soundFeedbackEnabled = false;
  MemoryFeedbackKind _lastFeedbackKind = MemoryFeedbackKind.none;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _exitFocusNode.dispose();
    _continueFocusNode.dispose();
    _confirmExitFocusNode.dispose();
    _resultFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _soundFeedbackEnabled = _readSoundFeedbackEnabled();
    final mode = _effectiveAnimationMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.viewModel.setAnimationMode(mode);
    });
  }

  /// System motion wins over the app preference; without the scope (tests,
  /// previews) the app default, reduced motion, applies.
  AnimationMode _effectiveAnimationMode() {
    final mediaQuery = MediaQuery.of(context);
    if (mediaQuery.disableAnimations) return AnimationMode.disabled;
    if (mediaQuery.reduceMotion) return AnimationMode.reduced;
    final scope =
        context.dependOnInheritedWidgetOfExactType<SensoryPreferencesScope>();
    return scope?.notifier?.preferences.animationMode ??
        AnimationMode.reduced;
  }

  bool _readSoundFeedbackEnabled() {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SensoryPreferencesScope>();
    final preferences = scope?.notifier?.preferences;
    if (preferences == null) return false;
    return preferences.soundMode == SoundMode.enabled &&
        preferences.feedbackMode == FeedbackMode.visualAndSound;
  }

  void _precacheMemoryArt() {
    for (final pair in memoryPairs) {
      // Precaching is best-effort only: a missing asset must not surface
      // as an unhandled async error — rendering already covers it with
      // errorBuilder, so a failure here just means no warm cache.
      unawaited(
        SvgAssetLoader(
          pair.assetPath,
        ).loadBytes(context).then<void>((_) {}, onError: (_) {}),
      );
    }
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    final viewModel = widget.viewModel;
    if (viewModel.status == ActivitySessionStatus.loading) {
      _precachedArt = false;
    }
    if (viewModel.isMemoryGame &&
        viewModel.status == ActivitySessionStatus.preview &&
        !_precachedArt) {
      _precachedArt = true;
      _precacheMemoryArt();
    }
    if (viewModel.feedbackKind == MemoryFeedbackKind.match &&
        _lastFeedbackKind != MemoryFeedbackKind.match &&
        _soundFeedbackEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
    _lastFeedbackKind = viewModel.feedbackKind;
    setState(() {});
    if (widget.viewModel.status == ActivitySessionStatus.completed &&
        !_resultFocusRequested) {
      _resultFocusRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resultFocusNode.requestFocus();
      });
    }
  }

  void _advance() => widget.viewModel.advanceStep();

  void _back() {
    if (mounted) Navigator.of(context).pop();
  }

  void _restart() {
    _resultFocusRequested = false;
    widget.viewModel.load();
  }

  void _backToActivities() {
    if (mounted) Navigator.of(context, rootNavigator: true).pop(true);
  }

  bool get _hasProgressToLose {
    final status = widget.viewModel.status;
    return status == ActivitySessionStatus.idle ||
        status == ActivitySessionStatus.loading ||
        status == ActivitySessionStatus.preview ||
        status == ActivitySessionStatus.ready;
  }

  Future<void> _requestExit() async {
    if (!_hasProgressToLose) {
      _back();
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _buildExitConfirmationDialog(dialogContext),
    );
    if (!mounted) return;
    if (shouldExit == true) {
      _back();
      return;
    }
    _exitFocusNode.requestFocus();
  }

  Widget _buildExitConfirmationDialog(BuildContext dialogContext) {
    return AlertDialog(
      scrollable: true,
      actionsOverflowButtonSpacing: AppSpacing.sm,
      semanticLabel: 'Sair da atividade?',
      title: Semantics(header: true, child: const Text('Sair da atividade?')),
      content: const Text(
        'Seu progresso desta atividade poderá ser perdido.',
      ),
      actions: <Widget>[
        NinhoButton(
          label: 'Continuar atividade',
          variant: NinhoButtonVariant.secondary,
          focusNode: _continueFocusNode,
          autofocus: true,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        NinhoButton(
          label: 'Sair',
          focusNode: _confirmExitFocusNode,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope<void>(
      canPop: !_hasProgressToLose,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        appBar: AppBar(
          backgroundColor: theme.colorScheme.surface,
          title: Text(
            widget.viewModel.activity?.title ?? 'Execução da atividade',
          ),
          actions: <Widget>[
            IconButton(
              key: const Key('sair-atividade'),
              focusNode: _exitFocusNode,
              icon: const Icon(Icons.close_outlined),
              tooltip: 'Sair da atividade',
              onPressed: _requestExit,
            ),
          ],
        ),
        body: SafeArea(child: _buildBody(theme)),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    switch (widget.viewModel.status) {
      case ActivitySessionStatus.idle:
      case ActivitySessionStatus.loading:
        return _buildLoading(theme);
      case ActivitySessionStatus.notFound:
        return _buildStatusCard(
          EmptyState(
            icon: Icons.search_off_outlined,
            title: 'Não encontramos essa atividade',
            message: 'Vamos voltar e escolher outra atividade?',
            actionLabel: 'Voltar',
            onAction: _back,
          ),
        );
      case ActivitySessionStatus.failure:
        return _buildStatusCard(
          ErrorState(
            title: 'Não foi possível preparar a atividade',
            message:
                widget.viewModel.errorMessage ?? 'Tente novamente em instantes.',
            actionLabel: 'Tentar novamente',
            onAction: widget.viewModel.load,
          ),
        );
      case ActivitySessionStatus.preview:
      case ActivitySessionStatus.ready:
        return _buildReady(theme);
      case ActivitySessionStatus.completed:
        return _buildCompleted(theme);
    }
  }

  Widget _buildReady(ThemeData theme) {
    if (widget.viewModel.isMemoryGame) return _buildMemoryGame(theme);

    final viewModel = widget.viewModel;
    final activity = viewModel.activity;
    if (activity == null) return _buildLoading(theme);

    final currentStep = viewModel.completedSteps + 1;
    final totalSteps = viewModel.totalSteps;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _executionMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'No seu ritmo, sem pressa.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                label: 'Etapa $currentStep de $totalSteps',
                role: ui.SemanticsRole.progressBar,
                minValue: '0',
                maxValue: '$totalSteps',
                value: '$currentStep',
                child: ExcludeSemantics(
                  child: NinhoProgress(
                    semanticLabel: 'Progresso da atividade',
                    value: viewModel.progress,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildInstructionCard(
                theme: theme,
                step: currentStep,
                instruction: viewModel.currentInstruction ?? '',
              ),
              const SizedBox(height: AppSpacing.xl),
              NinhoButton(
                label: viewModel.isLastStep
                    ? 'Concluir atividade'
                    : 'Entendi, continuar',
                icon: viewModel.isLastStep
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _advance,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemoryGame(ThemeData theme) {
    final viewModel = widget.viewModel;
    final preview = viewModel.status == ActivitySessionStatus.preview;
    final phaseMessage = !preview
        ? 'Partida iniciada. Encontre os pares.'
        : viewModel.isPreviewCountingDown
        ? 'A partida começa em 3 segundos.'
        : 'Prévia: observe as cartas no seu ritmo.';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _executionMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'No seu ritmo, sem pressa.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                viewModel.currentInstruction ?? '',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                label: phaseMessage,
                child: ExcludeSemantics(child: Text(phaseMessage)),
              ),
              if (preview) ...[
                const SizedBox(height: AppSpacing.sm),
                NinhoButton(
                  label: 'Começar partida',
                  onPressed: viewModel.startMemoryGame,
                ),
                if (!viewModel.isPreviewCountingDown) ...[
                  const SizedBox(height: AppSpacing.sm),
                  NinhoButton(
                    label: 'Começar em 3 segundos',
                    variant: NinhoButtonVariant.secondary,
                    onPressed: viewModel.startAfterPreview,
                  ),
                ],
              ],
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                label:
                    '${viewModel.matchedPairs} de ${viewModel.totalPairs} pares encontrados',
                role: ui.SemanticsRole.progressBar,
                minValue: '0',
                maxValue: '${viewModel.totalPairs}',
                value: '${viewModel.matchedPairs}',
                child: ExcludeSemantics(
                  child: NinhoProgress(
                    semanticLabel: 'Progresso da atividade',
                    value: viewModel.progress,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 6 / 7,
                ),
                itemCount: viewModel.deck.length,
                itemBuilder: (context, index) {
                  final card = viewModel.deck[index];
                  final pair = memoryPairs.firstWhere(
                    (candidate) => candidate.id == card.pairId,
                  );
                  return RepaintBoundary(
                    child: MemoryCard(
                      key: ValueKey<int>(card.position),
                      state: card,
                      pair: pair,
                      flipDuration: viewModel.flipDuration,
                      rotate:
                          viewModel.animationMode == AnimationMode.normal,
                      onTap: preview ? null : () => viewModel.flipCard(index),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: _feedbackAreaMinHeight,
                ),
                child: _buildMemoryFeedback(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemoryFeedback(ThemeData theme) {
    final message = widget.viewModel.feedbackMessage;
    if (message == null) return const SizedBox.shrink();
    if (widget.viewModel.feedbackKind == MemoryFeedbackKind.match) {
      return Semantics(
        liveRegion: true,
        label: message,
        child: ExcludeSemantics(
          child: Text(
            message,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Text(
      message,
      style: theme.textTheme.bodyMedium,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildInstructionCard({
    required ThemeData theme,
    required int step,
    required String instruction,
  }) {
    return NinhoCard(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 160),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Etapa $step',
                style: theme.textTheme.labelLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              instruction,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleted(ThemeData theme) {
    final session = widget.viewModel.session;
    if (session == null) return _buildLoading(theme);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _executionMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                label: 'Você completou a atividade. Cada passo no seu ritmo já é uma conquista.',
                child: SizedBox.shrink(),
              ),
              _buildCompletionBadge(theme),
              const SizedBox(height: AppSpacing.md),
              Focus(
                focusNode: _resultFocusNode,
                child: Semantics(
                  header: true,
                  child: Text(
                    'Você completou a atividade.',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Cada passo no seu ritmo já é uma conquista.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildMemoriesCard(theme: theme, session: session),
              const SizedBox(height: AppSpacing.xl),
              NinhoButton(
                label: 'Fazer novamente',
                icon: Icons.replay_rounded,
                onPressed: _restart,
              ),
              const SizedBox(height: AppSpacing.md),
              NinhoButton(
                label: 'Voltar para atividades',
                variant: NinhoButtonVariant.secondary,
                icon: Icons.arrow_back_rounded,
                onPressed: _backToActivities,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionBadge(ThemeData theme) {
    return Semantics(
      container: true,
      label: _completionBadgeLabel,
      child: ExcludeSemantics(
        child: Align(
          alignment: AlignmentDirectional.center,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.spa_outlined,
                  size: 18,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    _completionBadgeLabel,
                    maxLines: 2,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemoriesCard({
    required ThemeData theme,
    required ActivitySession session,
  }) {
    final isMemoryGame = widget.viewModel.isMemoryGame;
    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Memórias da brincadeira',
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildMemory(
            theme: theme,
            icon: Icons.hourglass_top_outlined,
            label: 'Tempo no seu ritmo',
            value: _formatElapsed(session.elapsed),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isMemoryGame) ...[
            _buildMemory(
              theme: theme,
              icon: Icons.grid_view_rounded,
              label: 'Pares encontrados',
              value: '${session.completedSteps} de ${session.totalSteps}',
            ),
            if (session.attempts != null &&
                session.correctAnswers != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _buildMemory(
                theme: theme,
                icon: Icons.touch_app_outlined,
                label: 'Tentativas',
                value: '${session.attempts}',
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildMemory(
                theme: theme,
                icon: Icons.check_circle_outlined,
                label: 'Acertos',
                value:
                    '${session.correctAnswers} de ${session.attempts} tentativas',
              ),
            ],
          ] else
            _buildMemory(
              theme: theme,
              icon: Icons.check_circle_outlined,
              label: 'Etapas percorridas',
              value: '${session.completedSteps} de ${session.totalSteps}',
            ),
          const SizedBox(height: AppSpacing.sm),
          _buildMemory(
            theme: theme,
            icon: Icons.spa_outlined,
            label: 'Sem contagem de erros',
            value: 'Só o seu compasso importa aqui',
          ),
        ],
      ),
    );
  }

  Widget _buildMemory({
    required ThemeData theme,
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colors = theme.colorScheme;

    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: colors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(value, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatElapsed(Duration elapsed) {
    final minutes = elapsed.inMinutes;
    return minutes < 1 ? 'menos de 1 min' : '$minutes min';
  }

  Widget _buildStatusCard(Widget child) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _executionMaxWidth),
          child: child,
        ),
      ),
    );
  }

  Widget _buildLoading(ThemeData theme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando atividade',
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (keepStill)
                Icon(
                  Icons.hourglass_top_outlined,
                  size: 36,
                  color: theme.colorScheme.primary,
                )
              else
                CircularProgressIndicator(color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Preparando a atividade...',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
