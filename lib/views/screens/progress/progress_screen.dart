import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../models/entities/activity_session.dart';
import '../../../viewmodels/progress_view_model.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/filter_chip.dart';
import '../../widgets/ninho_app_shell.dart';
import '../../widgets/progress_card.dart';

const double _contentMaxWidth = 640;

/// Progress of finished activities, from real locally stored sessions only
/// (PRODUCT.md §29 for the child, §30 for the guardian). One route adapted
/// by profile: the child sees participation counts, the guardian also sees
/// the distribution by category and the most recent sessions.
///
/// Counts and time in the child's own rhythm only — no score, no ranking,
/// no streak and no clinical language.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.viewModel, required this.profile});

  final ProgressViewModel viewModel;
  final ShellProfile profile;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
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
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  /// The pushed route may change the data behind this screen (a completed
  /// activity), so reload when returning to the progress. The result is not
  /// trusted: the activity flow replaces its own route after completion
  /// and the pushed route then pops without a result.
  Future<void> _openActivities() async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed('/atividades');
    if (mounted) widget.viewModel.load();
  }

  bool get _isGuardian => widget.profile == ShellProfile.guardian;

  String get _periodLabel =>
      widget.viewModel.period == ProgressPeriod.thisWeek
          ? 'esta semana'
          : 'no total';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        title: Semantics(header: true, child: const Text('Progresso')),
      ),
      body: SafeArea(child: _buildBody(theme)),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final viewModel = widget.viewModel;

    switch (viewModel.status) {
      case ProgressStatus.idle:
      case ProgressStatus.loading:
        return _buildLoading(theme);
      case ProgressStatus.failure:
        return _buildCenteredState(
          ErrorState(
            title: 'Não foi possível carregar agora',
            message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
            actionLabel: 'Tentar novamente',
            onAction: viewModel.retry,
          ),
        );
      case ProgressStatus.empty:
        return _buildContent(
          theme,
          EmptyState(
            icon: Icons.trending_up_outlined,
            title: 'Nada por aqui ainda.',
            message:
                'Quando terminar uma atividade, seu progresso aparece aqui.',
            actionLabel: 'Explorar atividades',
            actionIcon: Icons.grid_view_outlined,
            onAction: _openActivities,
          ),
        );
      case ProgressStatus.ready:
        return _buildContent(theme, _buildProgress(theme));
    }
  }

  Widget _buildContent(ThemeData theme, Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFilter(),
              const SizedBox(height: AppSpacing.lg),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilter() {
    final viewModel = widget.viewModel;

    return Semantics(
      container: true,
      label: 'Filtrar período',
      child: Row(
        children: [
          NinhoFilterChip(
            label: 'Esta semana',
            selected: viewModel.period == ProgressPeriod.thisWeek,
            onSelected: (selected) {
              if (selected) viewModel.setPeriod(ProgressPeriod.thisWeek);
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          NinhoFilterChip(
            label: 'Tudo',
            selected: viewModel.period == ProgressPeriod.all,
            onSelected: (selected) {
              if (selected) viewModel.setPeriod(ProgressPeriod.all);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(ThemeData theme) {
    final viewModel = widget.viewModel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressCard(
          title: _isGuardian ? 'Progresso da criança' : 'Seu progresso',
          icon: Icons.trending_up_outlined,
          metrics: <ProgressMetric>[
            ProgressMetric(
              value: '${viewModel.completedCount}',
              caption: 'Atividades realizadas',
            ),
            ProgressMetric(
              value: viewModel.totalTimeLabel,
              caption: 'Tempo junto',
            ),
            ProgressMetric(
              value: '${viewModel.activeDays}',
              caption: 'Dias ativos',
            ),
          ],
          // The bar is shown only in "Esta semana", where its denominator
          // (7 days) is declared in the label. In "Tudo" the span since the
          // first session is not stated, so the bar is hidden (F-01).
          progressValue: viewModel.period == ProgressPeriod.thisWeek
              ? viewModel.activeDaysShare
              : null,
          progressSummaryLabel: viewModel.activeDaysSummaryLabel,
          progressSemanticLabel: viewModel.activeDaysSummaryLabel,
          semanticLabel:
              '${_isGuardian ? 'Progresso da criança' : 'Seu progresso'}. '
              '${viewModel.completedCount} atividades realizadas $_periodLabel. '
              'Tempo junto: ${viewModel.totalTimeLabel}. '
              '${viewModel.activeDays} dias ativos.',
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildAchievement(theme),
        if (_isGuardian) ...[
          const SizedBox(height: AppSpacing.lg),
          _buildCategoryDistribution(theme),
          const SizedBox(height: AppSpacing.lg),
          _buildRecentSessions(theme),
        ],
      ],
    );
  }

  Widget _buildAchievement(ThemeData theme) {
    final viewModel = widget.viewModel;
    final mostPracticed = viewModel.mostPracticedCategory;
    final count = mostPracticed == null
        ? 0
        : viewModel.sessionsByCategory
              .firstWhere((entry) => entry.key == mostPracticed)
              .value;

    return AchievementCard(
      title: 'Conquistas',
      message: mostPracticed == null
          ? 'Você concluiu ${viewModel.completedCount} atividades $_periodLabel.'
          : 'Você praticou ${mostPracticed.label.toLowerCase()} $count '
              '${count == 1 ? 'vez' : 'vezes'} $_periodLabel.',
      semanticLabel:
          'Conquistas. Você concluiu ${viewModel.completedCount} atividades '
          '$_periodLabel.',
    );
  }

  Widget _buildCategoryDistribution(ThemeData theme) {
    final entries = widget.viewModel.sessionsByCategory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Por categoria',
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < entries.length; index++) ...[
                _buildCategoryRow(entries[index], theme),
                if (index < entries.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(
    MapEntry<ActivityCategory, int> entry,
    ThemeData theme,
  ) {
    final timesLabel = entry.value == 1 ? '1 vez' : '${entry.value} vezes';

    return Semantics(
      container: true,
      label: '${entry.key.label}. $timesLabel $_periodLabel.',
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(entry.key.label, style: theme.textTheme.bodyLarge),
              ),
              Text(timesLabel, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSessions(ThemeData theme) {
    final recent = widget.viewModel.recentSessions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Atividades recentes',
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < recent.length; index++) ...[
                _buildRecentRow(recent[index], theme),
                if (index < recent.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NinhoButton(
            label: 'Ver histórico',
            variant: NinhoButtonVariant.secondary,
            icon: Icons.history_outlined,
            onPressed: () => Navigator.of(context).pushNamed('/historico'),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentRow(ActivitySession session, ThemeData theme) {
    final title = session.activity.title;
    final categoryLabel = session.activity.categoryLabel;

    return Semantics(
      container: true,
      label: '$title. $categoryLabel.',
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: theme.colorScheme.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(title, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(categoryLabel, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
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
        label: 'Carregando progresso',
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
                'Preparando seu progresso...',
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
