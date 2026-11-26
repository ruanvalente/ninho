import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/home_summary.dart';
import '../../../viewmodels/home_view_model.dart';

const double _contentMaxWidth = 640;

IconData _categoryIcon(HomeCategory category) => switch (category) {
  HomeCategory.attention => Icons.center_focus_strong_outlined,
  HomeCategory.memory => Icons.psychology_outlined,
  HomeCategory.emotions => Icons.sentiment_satisfied_outlined,
  HomeCategory.communication => Icons.chat_bubble_outline,
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  void _openRoute(String route) {
    if (mounted) Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        automaticallyImplyLeading: false,
        title: Semantics(header: true, child: const Text('Ninho')),
      ),
      body: SafeArea(child: _buildBody(viewModel, theme)),
    );
  }

  Widget _buildBody(HomeViewModel viewModel, ThemeData theme) {
    switch (viewModel.status) {
      case HomeStatus.idle:
      case HomeStatus.loading:
        return _buildLoading(theme.textTheme);
      case HomeStatus.failure:
        return _buildScrollableState(_buildError(viewModel, theme));
      case HomeStatus.success:
        final summary = viewModel.summary;
        if (summary == null || summary.isEmpty) {
          return _buildScrollableState(_buildEmpty(theme.textTheme));
        }
        return _buildContent(viewModel, summary, theme);
    }
  }

  Widget _buildScrollableState(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > AppSpacing.lg * 2
                  ? constraints.maxHeight - AppSpacing.lg * 2
                  : 0,
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }

  Widget _buildLoading(TextTheme textTheme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando sua página inicial',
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
                'Preparando seu espaço...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(HomeViewModel viewModel, ThemeData theme) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: NinhoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 36,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                'Não foi possível carregar agora',
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              viewModel.errorMessage ?? 'Tente novamente em instantes.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            NinhoButton(
              label: 'Tentar novamente',
              icon: Icons.refresh,
              onPressed: viewModel.retry,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(TextTheme textTheme) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: NinhoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.spa_outlined,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                'Ainda não há atividades por aqui',
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Quando houver novidades, elas aparecem neste espaço.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            NinhoButton(
              label: 'Explorar atividades',
              icon: Icons.grid_view_outlined,
              onPressed: () => _openRoute('/atividades'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    HomeViewModel viewModel,
    HomeSummary summary,
    ThemeData theme,
  ) {
    final textTheme = theme.textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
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
                      viewModel.headline,
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('O que vamos fazer hoje?', style: textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.lg),
                  if (summary.routine case final routine?)
                    _buildRoutineCard(routine, theme),
                  if (summary.routine != null)
                    const SizedBox(height: AppSpacing.xl),
                  if (summary.continueActivity case final activity?) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'Continue de onde parou',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildContinueCard(activity, theme),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  if (summary.suggestions.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'Explorar por categoria',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${summary.suggestions.length} áreas',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final suggestion in summary.suggestions)
                          SizedBox(
                            width: _suggestionCardWidth(constraints.maxWidth),
                            child: _buildSuggestionCard(suggestion, theme),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  if (summary.achievement case final achievement?) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'Pequenas conquistas de hoje',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildAchievementCard(
                      achievement,
                      viewModel.achievementMessage ?? achievement.message,
                      theme,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _buildPauseCard(theme),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  double _suggestionCardWidth(double availableWidth) {
    final contentWidth =
        (availableWidth > _contentMaxWidth
            ? _contentMaxWidth
            : availableWidth) -
        AppSpacing.lg * 2;
    const minimumCardWidth = 132.0;
    final fourColumns = minimumCardWidth * 4 + AppSpacing.sm * 3;
    final twoColumns = minimumCardWidth * 2 + AppSpacing.sm;
    final columns = contentWidth >= fourColumns
        ? 4
        : contentWidth >= twoColumns
        ? 2
        : 1;
    return (contentWidth - AppSpacing.sm * (columns - 1)) / columns;
  }

  Widget _buildRoutineCard(HomeRoutineProgress routine, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.task_alt, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Minha rotina de hoje',
                    style: textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (routine.nextStep != null) ...[
            Text('A seguir no seu ritmo', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Próximo: ${routine.nextStep}', style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
          ],
          NinhoProgress(
            value: routine.value,
            semanticLabel: routine.summaryLabel,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(routine.summaryLabel, style: textTheme.bodySmall),
              ),
              Text(
                routine.percentLabel,
                style: textTheme.labelLarge?.copyWith(color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NinhoButton(
              label: 'Ver minha rotina',
              variant: NinhoButtonVariant.secondary,
              icon: Icons.calendar_month_outlined,
              onPressed: () => _openRoute('/rotina'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContinueCard(HomeContinueActivity activity, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.psychology_outlined, color: colors.primary, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(activity.subtitle, style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      activity.progressLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NinhoButton(
              label: 'Continuar jogando',
              icon: Icons.play_arrow,
              onPressed: () => _openRoute('/atividade'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(HomeSuggestion suggestion, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      button: true,
      label: '${suggestion.semanticLabel} Abrir atividades',
      onTap: () => _openRoute('/atividades'),
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => _openRoute('/atividades'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_categoryIcon(suggestion.category), color: colors.primary),
              const SizedBox(height: AppSpacing.sm),
              Text(
                suggestion.categoryLabel,
                style: textTheme.labelSmall?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(suggestion.title, style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(suggestion.subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementCard(
    HomeAchievement achievement,
    String message,
    ThemeData theme,
  ) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return NinhoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.star_border_rounded, color: colors.tertiary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(achievement.title, style: textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(message, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPauseCard(ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return NinhoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.spa_outlined, color: colors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pausa para respirar', style: textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tudo bem descansar sempre que você precisar.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
