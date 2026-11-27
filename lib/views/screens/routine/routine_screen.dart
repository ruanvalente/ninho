import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/routine.dart';
import '../../../viewmodels/routine_view_model.dart';

const double _contentMaxWidth = 640;

IconData _stepIcon(RoutineStepIcon icon) => switch (icon) {
      RoutineStepIcon.sunrise => Icons.wb_sunny_outlined,
      RoutineStepIcon.toothbrush => Icons.cleaning_services_outlined,
      RoutineStepIcon.breakfast => Icons.coffee_outlined,
      RoutineStepIcon.backpack => Icons.backpack_outlined,
      RoutineStepIcon.school => Icons.school_outlined,
      RoutineStepIcon.activity => Icons.auto_awesome_outlined,
      RoutineStepIcon.check => Icons.check_circle_outline,
    };

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key, required this.viewModel});

  final RoutineViewModel viewModel;

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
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
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openEditor() async {
    final saved = await Navigator.of(context).pushNamed('/criar-rotina');
    if (mounted && saved == true) widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        title: Semantics(header: true, child: const Text('Minha rotina')),
      ),
      body: SafeArea(child: _buildBody(theme)),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final viewModel = widget.viewModel;

    switch (viewModel.status) {
      case RoutineStatus.idle:
      case RoutineStatus.loading:
        return _buildLoading(theme);
      case RoutineStatus.failure:
        return _buildCenteredState(
          theme: theme,
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar agora',
          message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
          actionLabel: 'Tentar novamente',
          onAction: viewModel.load,
          isError: true,
        );
      case RoutineStatus.success:
        final snapshot = viewModel.snapshot;
        if (snapshot == null || snapshot.routine == null) {
          return _buildCenteredState(
            theme: theme,
            icon: Icons.event_note_outlined,
            title: 'Crie uma rotina para organizar seu dia.',
            message: 'Você pode acrescentar etapas no seu próprio ritmo.',
            actionLabel: 'Criar rotina',
            onAction: _openEditor,
          );
        }
        return _buildRoutine(snapshot.routine!, snapshot.dayProgress.completedIds, theme);
    }
  }

  Widget _buildRoutine(
    Routine routine,
    Set<String> completedIds,
    ThemeData theme,
  ) {
    final viewModel = widget.viewModel;
    final progress = viewModel.progress;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  viewModel.todayLabel,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${routine.name} · no seu ritmo',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildProgress(progress, theme),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: Text('Etapas do dia', style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: AppSpacing.sm),
              NinhoCard(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < routine.steps.length; index++) ...[
                      _buildStep(
                        step: routine.steps[index],
                        isCompleted: completedIds.contains(routine.steps[index].id),
                        theme: theme,
                      ),
                      if (index < routine.steps.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              if (viewModel.actionErrorMessage case final message?) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NinhoButton(
                  label: 'Editar rotina',
                  variant: NinhoButtonVariant.secondary,
                  icon: Icons.edit_outlined,
                  onPressed: _openEditor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress(RoutineProgress progress, ThemeData theme) {
    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${progress.summaryLabel} no seu ritmo',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          NinhoProgress(
            value: progress.value,
            semanticLabel: progress.summaryLabel,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(progress.percentLabel, style: theme.textTheme.labelMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required RoutineStep step,
    required bool isCompleted,
    required ThemeData theme,
  }) {
    final colors = theme.colorScheme;
    final stateLabel = isCompleted ? 'Concluída' : 'Não concluída';

    return Semantics(
      container: true,
      checked: isCompleted,
      label: '${step.title}. $stateLabel. Toque para '
          '${isCompleted ? 'desmarcar' : 'concluir'}.',
      child: MergeSemantics(
        child: InkWell(
          onTap: () => widget.viewModel.toggleStep(step.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    _stepIcon(step.icon),
                    color: colors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(step.title, style: theme.textTheme.bodyLarge),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isCompleted ? colors.primary : colors.outline,
                  size: 22,
                ),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    stateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color:
                          isCompleted ? colors.primary : colors.onSurfaceVariant,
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

  Widget _buildCenteredState({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    bool isError = false,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: NinhoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 36,
                  color: isError ? theme.colorScheme.error : theme.colorScheme.primary,
                ),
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
        label: 'Carregando rotina',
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
                const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Preparando sua rotina...',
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
