import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/progress_view_model.dart';
import '../../widgets/activity_category_icon.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/filter_chip.dart';
import '../../widgets/ninho_app_shell.dart';
import '../../widgets/progress_session_tile.dart';
import '../../widgets/v2_journey_layout.dart';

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
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        titleTextStyle: theme.textTheme.titleMedium,
        leading: Navigator.of(context).canPop()
            ? null
            : const ExcludeSemantics(child: Icon(Icons.trending_up_rounded)),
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
        return _buildContent(_buildProgress(theme));
    }
  }

  Widget _buildContent(Widget child) => V2JourneyLayout(
    maxWidth: _contentMaxWidth,
    children: [
      _buildFilter(),
      const SizedBox(height: AppSpacing.sm),
      child,
    ],
  );

  Widget _buildFilter() {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    final selectedFill = highContrast ? colors.primary : colors.surfaceContainer;
    final selectedInk = highContrast ? colors.onPrimary : colors.primary;

    return Semantics(
      container: true,
      label: 'Filtrar período',
      child: ChipTheme(
        data: theme.chipTheme.copyWith(
          backgroundColor: colors.surfaceContainerLowest,
          selectedColor: selectedFill,
          checkmarkColor: selectedInk,
          shape: const StadiumBorder(),
          side: BorderSide(color: highContrast ? colors.outline : colors.outlineVariant),
        ),
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (period, label) in [
              (ProgressPeriod.thisWeek, 'Esta semana'),
              (ProgressPeriod.all, 'Tudo'),
            ])
              NinhoFilterChip(
                label: label,
                selected: viewModel.period == period,
                selectedColor: selectedFill,
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  color: viewModel.period == period ? selectedInk : colors.onSurface,
                ),
                onSelected: (selected) {
                  if (selected) viewModel.setPeriod(period);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(ThemeData theme) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _buildSummary(theme),
      const SizedBox(height: AppSpacing.sm),
      _buildAchievement(theme),
      if (_isGuardian) ...[
        const SizedBox(height: AppSpacing.md),
        _buildCategoryDistribution(theme),
        const SizedBox(height: AppSpacing.md),
        _buildRecentSessions(theme),
      ],
    ],
  );

  Widget _buildSummary(ThemeData theme) {
    final vm = widget.viewModel;
    final title = _isGuardian ? 'Progresso da criança' : 'Seu progresso';
    final summary = vm.activeDaysSummaryLabel;
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$title. ${vm.completedCount} atividades realizadas $_periodLabel. '
          'Tempo junto: ${vm.totalTimeLabel}. $summary.',
      child: V2JourneyPanel(
        emphasis: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: theme.textTheme.headlineSmall)),
                const SizedBox(width: AppSpacing.xs),
                CircleAvatar(
                  backgroundColor: colors.surfaceContainerLowest,
                  foregroundColor: colors.primary,
                  child: const Icon(Icons.trending_up_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildMetrics(theme, [
              ('${vm.completedCount}', 'Atividades realizadas'),
              (vm.totalTimeLabel, 'Tempo junto'),
              ('${vm.activeDays}', 'Dias ativos'),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(summary, style: theme.textTheme.labelMedium),
            if (vm.period == ProgressPeriod.thisWeek) ...[
              const SizedBox(height: AppSpacing.xs),
              NinhoProgress(semanticLabel: summary, value: vm.activeDaysShare),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics(ThemeData theme, List<(String, String)> metrics) =>
      LayoutBuilder(
        builder: (context, limits) {
          final scale = MediaQuery.textScalerOf(context).scale(16);
          final columns = limits.maxWidth >= 240 && scale <= 20 ? 3 : (limits.maxWidth >= 260 && scale <= 28 ? 2 : 1);
          final width = (limits.maxWidth - AppSpacing.xs * (columns - 1)) / columns;
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (value, caption) in metrics)
                SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value, style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
                      Text(caption, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          );
        },
      );

  Widget _buildAchievement(ThemeData theme) {
    final viewModel = widget.viewModel;
    final mostPracticed = viewModel.mostPracticedCategory;
    final count = mostPracticed == null
        ? 0
        : viewModel.sessionsByCategory
              .firstWhere((entry) => entry.key == mostPracticed)
              .value;

    final message = mostPracticed == null
        ? 'Você concluiu ${viewModel.completedCount} atividades $_periodLabel.'
        : 'Você praticou ${mostPracticed.label.toLowerCase()} $count '
            '${count == 1 ? 'vez' : 'vezes'} $_periodLabel.';
    return V2JourneyPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              backgroundColor: theme.colorScheme.surfaceContainer,
              foregroundColor: theme.colorScheme.primary,
              child: const Icon(Icons.star_border_rounded),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Conquistas', theme),
                const SizedBox(height: 4),
                Text(message, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String label, ThemeData theme) =>
      Semantics(header: true, child: Text(label, style: theme.textTheme.titleMedium));

  Widget _buildCategoryDistribution(ThemeData theme) {
    final entries = widget.viewModel.sessionsByCategory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Por categoria', theme),
        const SizedBox(height: AppSpacing.xs),
        V2JourneyPanel(
          child: Column(
            children: [
              for (final entry in entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _buildCategoryRow(entry, theme),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(MapEntry<ActivityCategory, int> entry, ThemeData theme) {
    final times = entry.value == 1 ? '1 vez' : '${entry.value} vezes';
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${entry.key.label}. $times $_periodLabel.',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(activityCategoryIcon(entry.key), color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 4,
              spacing: AppSpacing.xs,
              children: [
                Text(entry.key.label, style: theme.textTheme.labelLarge),
                Text(times, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSessions(ThemeData theme) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _sectionTitle('Atividades recentes', theme),
      const SizedBox(height: AppSpacing.xs),
      for (final session in widget.viewModel.recentSessions) ...[
        ProgressSessionTile(session: session),
        const SizedBox(height: AppSpacing.xs),
      ],
      V2JourneyActions(
        children: [
          NinhoButton(
            label: 'Ver histórico',
            variant: NinhoButtonVariant.secondary,
            icon: Icons.history_rounded,
            onPressed: () => Navigator.of(context).pushNamed('/historico'),
          ),
        ],
      ),
    ],
  );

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
