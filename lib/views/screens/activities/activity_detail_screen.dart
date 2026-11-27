import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/activity_detail_view_model.dart';
import '../../widgets/activity_card.dart';

const double _detailMaxWidth = 720;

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
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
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
          icon: Icons.search_off_outlined,
          title: 'Não encontramos essa atividade',
          message: 'Ela pode ter mudado de lugar. Vamos ver as atividades disponíveis?',
          actionLabel: 'Ver atividades',
          onAction: _backToActivities,
          theme: theme,
        );
      case ActivityDetailStatus.failure:
        return _buildCenteredState(
          icon: Icons.cloud_off_outlined,
          title: 'Não foi possível carregar agora',
          message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
          actionLabel: 'Tentar novamente',
          onAction: viewModel.load,
          theme: theme,
          isError: true,
        );
      case ActivityDetailStatus.success:
        final activity = viewModel.activity;
        if (activity == null) return _buildLoading(theme.textTheme);
        return _buildScrollableContent(activity, theme);
    }
  }

  Widget _buildScrollableContent(Activity activity, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _detailMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(activity, theme),
              const SizedBox(height: AppSpacing.xl),
              _buildSection(
                title: 'O que vamos praticar?',
                theme: theme,
                child: Text(activity.objective, style: theme.textTheme.bodyMedium),
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildSection(
                title: 'Como funciona?',
                theme: theme,
                child: Column(
                  children: [
                    for (var index = 0; index < activity.instructions.length; index++)
                      _buildStep(index, activity.instructions[index], theme),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildActions(activity, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(Activity activity, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Icon(
            activityCategoryIcon(activity.category),
            color: colors.primary,
            size: 36,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(activity.categoryLabel, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(activity.title, style: textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${activity.difficulty.label} · ${activity.durationLabel}',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Sem contagem regressiva ou pontuações.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(activity.description, style: textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required ThemeData theme,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
        const SizedBox(height: AppSpacing.sm),
        NinhoCard(child: child),
      ],
    );
  }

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
          icon: isSaved ? Icons.check : Icons.bookmark_add_outlined,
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
                  Text(
                    'Atividade adicionada à rotina.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCenteredState({
    required IconData icon,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    required ThemeData theme,
    bool isError = false,
  }) {
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _detailMaxWidth),
          child: NinhoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 36,
                  color: isError ? colors.error : colors.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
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
