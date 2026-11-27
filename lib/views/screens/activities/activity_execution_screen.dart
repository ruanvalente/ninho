import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/activity_session_view_model.dart';

const double _executionMaxWidth = 560;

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

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    _exitFocusNode.dispose();
    _continueFocusNode.dispose();
    _confirmExitFocusNode.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  void _advance() => widget.viewModel.advanceStep();

  void _back() {
    if (mounted) Navigator.of(context).pop();
  }

  bool get _hasProgressToLose {
    final status = widget.viewModel.status;
    return status == ActivitySessionStatus.idle ||
        status == ActivitySessionStatus.loading ||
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
          theme: theme,
          icon: Icons.search_off_outlined,
          iconColor: theme.colorScheme.primary,
          title: 'Não encontramos essa atividade',
          message: 'Vamos voltar e escolher outra atividade?',
          actionLabel: 'Voltar',
          onAction: _back,
        );
      case ActivitySessionStatus.failure:
        return _buildStatusCard(
          theme: theme,
          icon: Icons.cloud_off_outlined,
          iconColor: theme.colorScheme.error,
          title: 'Não foi possível preparar a atividade',
          message:
              widget.viewModel.errorMessage ?? 'Tente novamente em instantes.',
          actionLabel: 'Tentar novamente',
          onAction: widget.viewModel.load,
        );
      case ActivitySessionStatus.ready:
        return _buildReady(theme);
      case ActivitySessionStatus.completed:
        return _buildCompleted(theme);
    }
  }

  Widget _buildReady(ThemeData theme) {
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
    return _buildStatusCard(
      theme: theme,
      icon: Icons.check_circle_outlined,
      iconColor: theme.colorScheme.primary,
      title: 'Você completou a atividade.',
      message: 'Cada passo no seu ritmo já é uma conquista.',
      actionLabel: 'Voltar',
      onAction: _back,
    );
  }

  Widget _buildStatusCard({
    required ThemeData theme,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _executionMaxWidth),
          child: NinhoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 36, color: iconColor),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(message, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: NinhoButton(label: actionLabel, onPressed: onAction),
                ),
              ],
            ),
          ),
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
