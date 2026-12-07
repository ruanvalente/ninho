import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/routine.dart';
import '../../../viewmodels/routine_view_model.dart';
import '../../widgets/error_state.dart';
import '../../widgets/ninho_app_shell.dart';
import '../../widgets/v2_journey_layout.dart';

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
  bool? _wasActive;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = ShellTabVisibility.of(context);
    final wasActive = _wasActive;
    _wasActive = active;
    if (wasActive == false && active) {
      widget.viewModel.load();
    }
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
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        titleTextStyle: theme.textTheme.titleMedium,
        leading: Navigator.of(context).canPop()
            ? null
            : const ExcludeSemantics(child: Icon(Icons.calendar_month_outlined)),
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
          ErrorState(
            title: 'Não foi possível carregar agora',
            message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
            actionLabel: 'Tentar novamente',
            onAction: viewModel.load,
          ),
        );
      case RoutineStatus.success:
        final snapshot = viewModel.snapshot;
        if (snapshot == null || snapshot.routine == null) {
          return _buildEmpty(theme);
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
    final error = viewModel.actionErrorMessage;
    return V2JourneyLayout(
      maxWidth: _contentMaxWidth,
      children: [
        _buildProgress(theme, routine.name, viewModel.progress),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text('Etapas do dia', style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final step in routine.steps) ...[
          _RoutineStepTile(
            key: ValueKey(step.id),
            step: step,
            isCompleted: completedIds.contains(step.id),
            onToggle: () => viewModel.toggleStep(step.id),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(error, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        V2JourneyActions(
          children: [
            NinhoButton(
              label: 'Editar rotina',
              variant: NinhoButtonVariant.secondary,
              icon: Icons.edit_outlined,
              onPressed: _openEditor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgress(ThemeData theme, String name, RoutineProgress progress) {
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final nextStep = progress.nextStep;
    return V2JourneyPanel(
      emphasis: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.viewModel.todayLabel, style: text.labelMedium),
                    const SizedBox(height: 4),
                    Semantics(header: true, child: Text(name, style: text.headlineSmall)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _RoutineGlyph(icon: Icons.calendar_month_outlined, color: colors.primary, fill: colors.surfaceContainerLowest),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              Text(progress.summaryLabel, style: text.labelLarge),
              Text(progress.percentLabel, style: text.labelLarge?.copyWith(color: colors.primary)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          NinhoProgress(value: progress.value, semanticLabel: progress.summaryLabel),
          if (nextStep != null) ...[
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Row(
                  children: [
                    ExcludeSemantics(child: Icon(Icons.arrow_forward_rounded, size: 18, color: colors.primary)),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text('A seguir: $nextStep', style: text.labelMedium?.copyWith(color: colors.primary)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    final colors = theme.colorScheme;
    return V2JourneyLayout(
      maxWidth: _contentMaxWidth,
      children: [
        V2JourneyPanel(
          emphasis: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: _RoutineGlyph(
                  icon: Icons.event_note_outlined,
                  color: colors.primary,
                  fill: colors.surfaceContainerLowest,
                  size: 34,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                header: true,
                child: Text(
                  'Vamos montar sua rotina?',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Organize seu dia em etapas simples, no seu ritmo.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              NinhoButton(label: 'Criar rotina', icon: Icons.add_rounded, onPressed: _openEditor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCenteredState(Widget child) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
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



class _RoutineStepTile extends StatelessWidget {
  const _RoutineStepTile({
    super.key,
    required this.step,
    required this.isCompleted,
    required this.onToggle,
  });

  final RoutineStep step;
  final bool isCompleted;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    final color = isCompleted && !highContrast ? AppColors.onSuccessContainer : colors.primary;
    final fill = isCompleted && !highContrast ? AppColors.successContainer : colors.surfaceContainer;
    final state = isCompleted ? 'Concluída' : 'Não concluída';

    return Semantics(
      container: true,
      checked: isCompleted,
      label: '${step.title}. $state. Toque para ${isCompleted ? 'desmarcar' : 'concluir'}.',
      onTap: onToggle,
      excludeSemantics: true,
      child: NinhoCard(
        onTap: onToggle,
        shape: highContrast
            ? null
            : const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg))),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            _RoutineGlyph(icon: _stepIcon(step.icon), color: color, fill: fill),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title, style: theme.textTheme.labelLarge),
                  Text(
                    state,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isCompleted ? color : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: color,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutineGlyph extends StatelessWidget {
  const _RoutineGlyph({
    required this.icon,
    required this.color,
    required this.fill,
    this.size = 22,
  });

  final IconData icon;
  final Color color;
  final Color fill;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Icon(icon, color: color, size: size),
      ),
    ),
  );
}
