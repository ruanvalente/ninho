import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../models/entities/home_summary.dart';
import '../../../viewmodels/home_view_model.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/activity_category_icon.dart';
import '../../widgets/content_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/routine_card.dart';

const double _contentMaxWidth = 640;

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

  /// The pushed route may change the data behind this summary (a saved
  /// routine, a completed activity), so reload when returning to the home.
  /// The result is not trusted: the activity flow replaces its own route
  /// after completion and the pushed route then pops without a result.
  Future<void> _openRoute(String route) async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed(route);
    if (mounted) widget.viewModel.load();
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
        return _buildScrollableState(_buildError(viewModel));
      case HomeStatus.success:
        return _buildContent(
          viewModel,
          viewModel.summary ?? HomeSummary.empty(),
          theme,
        );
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

  Widget _buildError(HomeViewModel viewModel) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: ErrorState(
        title: 'Não foi possível carregar agora',
        message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
        actionLabel: 'Tentar novamente',
        actionIcon: Icons.refresh,
        onAction: viewModel.retry,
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
                    _buildRoutineCard(routine)
                  else
                    EmptyState(
                      icon: Icons.calendar_month_outlined,
                      title: 'Sua rotina',
                      message: 'Crie uma rotina para organizar seu dia.',
                      actionLabel: 'Criar rotina',
                      actionIcon: Icons.add_outlined,
                      onAction: () => _openRoute('/criar-rotina'),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  if (summary.categories.isNotEmpty) ...[
                    Semantics(
                      header: true,
                      child: Text(
                        'Para você',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final category in summary.categories)
                          SizedBox(
                            width: _categoryCardWidth(constraints.maxWidth),
                            child: _buildCategoryCard(category, theme),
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
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ] else ...[
                    const EmptyState(
                      icon: Icons.emoji_events_outlined,
                      title: 'Pequenas conquistas de hoje',
                      message: 'Suas conquistas aparecerão aqui.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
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

  double _categoryCardWidth(double availableWidth) {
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

  Widget _buildRoutineCard(HomeRoutineProgress routine) {
    return RoutineCard(
      title: 'Minha rotina de hoje',
      nextStep: routine.nextStep,
      progressValue: routine.value,
      progressSummaryLabel: routine.summaryLabel,
      percentLabel: routine.percentLabel,
      actionLabel: 'Ver minha rotina',
      actionIcon: Icons.calendar_month_outlined,
      onAction: () => _openRoute('/rotina'),
    );
  }

  Widget _buildCategoryCard(ActivityCategory category, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      button: true,
      label: '${category.label}. Abrir atividades',
      onTap: () => _openRoute('/atividades'),
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => _openRoute('/atividades'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(activityCategoryIcon(category), color: colors.primary),
              const SizedBox(height: AppSpacing.sm),
              Text(category.label, style: textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementCard(HomeAchievement achievement, String message) {
    return AchievementCard(
      title: achievement.title,
      message: message,
    );
  }

  Widget _buildPauseCard(ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return ContentCard(
      leading: Icon(Icons.spa_outlined, color: colors.primary),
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
    );
  }
}
