import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../models/entities/home_summary.dart';
import '../../../viewmodels/home_view_model.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/content_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../discovery/discovery_layout.dart';

const double _contentMaxWidth = 640;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onViewModelChanged);
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
  Future<void> _openRoute(String route, {Object? arguments}) async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (mounted) widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      body: SafeArea(bottom: false, child: _buildBody(viewModel, theme)),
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
    final welcome = viewModel.welcome;
    final greeting = viewModel.greeting;

    final shape = theme.cardTheme.shape;
    final layout = DiscoveryLayout(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DiscoveryHeading(
            eyebrow: 'Seu espaço no Ninho',
            title: welcome ?? greeting,
            subtitle: welcome == null ? null : greeting,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _openRoute('/atividades'),
                  style: FilledButton.styleFrom(
                    alignment: AlignmentDirectional.centerStart,
                    backgroundColor: theme.colorScheme.surfaceContainerLow,
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(0, 49),
                  ),
                  icon: const Icon(Icons.search_outlined),
                  label: Text('Buscar atividades', style: textTheme.bodySmall),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              DiscoveryFilterButton(
                onPressed: () => _openRoute(
                  '/atividades',
                  arguments: DiscoveryEntry.categories,
                ),
              ),
            ],
          ),
        ],
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.categories.isNotEmpty) ...[
            const DiscoverySectionTitle('Categorias'),
            const SizedBox(height: AppSpacing.xs),
            DiscoveryCategories(
              opensCatalog: true,
              categories: discoveryCategoryOrder
                  .where(summary.categories.contains)
                  .toList(),
              onSelect: (category) =>
                  _openRoute('/atividades', arguments: category),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (summary.activities.isNotEmpty) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const DiscoverySectionTitle('Para você'),
                TextButton(
                  onPressed: () => _openRoute('/atividades'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.minimumTouchTarget),
                  ),
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            DiscoveryActivities(
              activities: summary.activities,
              onOpen: (Activity activity) =>
                  _openRoute('/atividade', arguments: activity.id),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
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
        ],
      ),
      belowFold: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          ] else
            const EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'Pequenas conquistas de hoje',
              message: 'Suas conquistas aparecerão aqui.',
            ),
          const SizedBox(height: AppSpacing.xl),
          _buildPauseCard(theme),
        ],
      ),
    );
    if (MediaQuery.highContrastOf(context) || shape is! RoundedRectangleBorder) {
      return layout;
    }
    return CardTheme(
      data: theme.cardTheme.copyWith(shape: shape.copyWith(side: BorderSide.none)),
      child: layout,
    );
  }

  Widget _buildRoutineCard(HomeRoutineProgress routine) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color:
          colors.brightness == Brightness.light &&
              !MediaQuery.highContrastOf(context)
          ? const Color(0xFFDFEBFF)
          : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(Icons.calendar_today_outlined, color: colors.primary),
        title: Text('Minha rotina de hoje', style: theme.textTheme.labelMedium),
        subtitle: Text(
          routine.summaryLabel,
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: colors.primary),
        onTap: () => _openRoute('/rotina'),
      ),
    );
  }

  Widget _buildAchievementCard(HomeAchievement achievement, String message) {
    return AchievementCard(title: achievement.title, message: message);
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
