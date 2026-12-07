import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/activity_detail_view_model.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import 'activity_journey_layout.dart';

const double _detailMaxWidth = 560;

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({super.key, required this.viewModel});

  final ActivityDetailViewModel viewModel;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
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

  Future<void> _openExecution(Activity activity) async {
    if (!mounted) return;
    final completed = await Navigator.of(context, rootNavigator: true)
        .pushNamed<bool>('/execucao-atividade', arguments: activity.id);
    if (completed == true && mounted) _backToActivities();
  }

  void _backToActivities() {
    if (mounted) Navigator.of(context).pushReplacementNamed('/atividades');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigator = Navigator.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        titleTextStyle: theme.textTheme.titleMedium,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
          child: Align(
            alignment: AlignmentDirectional.center,
            child: IconButton.filledTonal(
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: navigator.canPop() ? navigator.maybePop : _backToActivities,
            ),
          ),
        ),
        title: Semantics(header: true, child: const Text('Detalhes da atividade')),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);

    switch (viewModel.status) {
      case ActivityDetailStatus.idle:
      case ActivityDetailStatus.loading:
        return _buildLoading(theme.textTheme);
      case ActivityDetailStatus.notFound:
        return _buildCenteredState(
          EmptyState(
            icon: Icons.search_off_outlined,
            title: 'Não encontramos essa atividade',
            message:
                'Ela pode ter mudado de lugar. Vamos ver as atividades disponíveis?',
            actionLabel: 'Ver atividades',
            onAction: _backToActivities,
          ),
        );
      case ActivityDetailStatus.failure:
        return _buildCenteredState(
          ErrorState(
            title: 'Não foi possível carregar agora',
            message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
            actionLabel: 'Tentar novamente',
            onAction: viewModel.load,
          ),
        );
      case ActivityDetailStatus.success:
        final activity = viewModel.activity;
        if (activity == null) return _buildLoading(theme.textTheme);
        return _buildScrollableContent(activity, theme);
    }
  }

  Widget _buildScrollableContent(Activity activity, ThemeData theme) {
    return ActivityJourneyLayout(
      maxWidth: _detailMaxWidth,
      actions: _buildActions(activity, theme),
      children: [
        _buildHero(activity, theme),
        const SizedBox(height: AppSpacing.sm),
        ActivityJourneyPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle('O que vamos praticar?', theme),
              Text(activity.objective, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              _sectionTitle('Como funciona?', theme),
              for (var index = 0; index < activity.instructions.length; index++)
                _buildStep(index, activity.instructions[index], theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHero(Activity activity, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isMemory = activity.id == 'pares';
    final icon = isMemory
        ? Icons.extension_rounded
        : activityCategoryIcon(activity.category);
    return ActivityJourneyPanel(
      emphasis: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Center(
              child: SizedBox(
                width: 136,
                height: 85,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isMemory)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Transform.rotate(
                          angle: -.20,
                          child: _heroTile(
                            icon,
                            color: colors.primary,
                            fill: colors.surfaceContainerLowest,
                          ),
                        ),
                      ),
                    Align(
                      alignment: isMemory ? Alignment.centerRight : Alignment.center,
                      child: Transform.rotate(
                        angle: isMemory ? .16 : 0,
                        child: _heroTile(
                          icon,
                          color: colors.onPrimary,
                          fill: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Semantics(header: true, child: Text(activity.title, style: textTheme.headlineSmall)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _attribute(activity.categoryLabel, icon, theme),
              _attribute(activity.durationLabel, Icons.schedule_rounded, theme),
              _attribute(activity.difficulty.label, Icons.signal_cellular_alt_rounded, theme),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(activity.description, style: textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _heroTile(IconData icon, {required Color color, required Color fill}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Icon(icon, color: color, size: 38),
        ),
      );

  Widget _attribute(String label, IconData icon, ThemeData theme) {
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 14, color: colors.primary)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, ThemeData theme) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
  );

  Widget _buildStep(int index, String text, ThemeData theme) {
    final colors = theme.colorScheme;
    final number = index + 1;

    return Semantics(
      label: 'Passo $number: $text',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$number',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(Activity activity, ThemeData theme) {
    final viewModel = widget.viewModel;
    final colors = theme.colorScheme;
    final isSaved = viewModel.isInRoutine;
    final isSaving = viewModel.routineStatus == RoutineAdditionStatus.saving;

    return ActivityJourneyActions(
      children: [
        NinhoButton(
          label: 'Começar atividade',
          icon: Icons.play_arrow_rounded,
          onPressed: () => _openExecution(activity),
        ),
        const SizedBox(height: AppSpacing.md),
        NinhoButton(
          label: isSaved ? 'Adicionada à rotina' : 'Adicionar à rotina',
          variant: NinhoButtonVariant.secondary,
          icon: isSaved ? Icons.check : Icons.add_rounded,
          isLoading: isSaving,
          onPressed: isSaved ? null : viewModel.addToRoutine,
        ),
        if (viewModel.routineStatus == RoutineAdditionStatus.failure) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            viewModel.routineErrorMessage ?? 'Tente novamente em instantes.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
          ),
        ],
        if (isSaved) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: 'Atividade adicionada à rotina.',
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Icon(Icons.check_circle_outlined, size: 18, color: colors.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      'Atividade adicionada à rotina.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCenteredState(Widget child) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _detailMaxWidth),
          child: child,
        ),
      ),
    );
  }

  Widget _buildLoading(TextTheme textTheme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando detalhes da atividade',
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (keepStill)
                Icon(
                  Icons.hourglass_top_outlined,
                  size: 36,
                  color: Theme.of(context).colorScheme.primary,
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Preparando os detalhes...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
