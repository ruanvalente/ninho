import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/duration_labels.dart';
import '../../../models/entities/activity_session.dart';
import '../../../viewmodels/history_view_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/ninho_app_shell.dart';

const double _contentMaxWidth = 640;

/// History of finished activities, grouped by day, most recent first
/// (PRODUCT.md §30). Shows real, locally stored sessions only — no demo
/// data, no clinical language.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.viewModel});

  final HistoryViewModel viewModel;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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
  /// activity), so reload when returning to the history. The result is not
  /// trusted: the activity flow replaces its own route after completion
  /// and the pushed route then pops without a result.
  Future<void> _openActivities() async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed('/atividades');
    if (mounted) widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        title: Semantics(header: true, child: const Text('Histórico')),
      ),
      body: SafeArea(child: _buildBody(theme)),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final viewModel = widget.viewModel;

    switch (viewModel.status) {
      case HistoryStatus.idle:
      case HistoryStatus.loading:
        return _buildLoading(theme);
      case HistoryStatus.failure:
        return _buildCenteredState(
          ErrorState(
            title: 'Não foi possível carregar agora',
            message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
            actionLabel: 'Tentar novamente',
            onAction: viewModel.retry,
          ),
        );
      case HistoryStatus.empty:
        return _buildCenteredState(
          EmptyState(
            icon: Icons.history_outlined,
            title: 'Você ainda não realizou nenhuma atividade.',
            message: 'Quando terminar uma atividade, ela aparece aqui.',
            actionLabel: 'Explorar atividades',
            actionIcon: Icons.grid_view_outlined,
            onAction: _openActivities,
          ),
        );
      case HistoryStatus.ready:
        return _buildGroups(viewModel.groups, theme);
    }
  }

  Widget _buildGroups(List<HistoryDayGroup> groups, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < groups.length; index++) ...[
                if (index > 0) const SizedBox(height: AppSpacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    groups[index].label,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                NinhoCard(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var item = 0; item < groups[index].sessions.length; item++) ...[
                        _buildSession(groups[index].sessions[item], theme),
                        if (item < groups[index].sessions.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSession(ActivitySession session, ThemeData theme) {
    final colors = theme.colorScheme;
    final stepsLabel =
        '${session.completedSteps} de ${session.totalSteps} passos concluídos';
    final timeLabel = elapsedLabel(session.elapsed);

    return Semantics(
      container: true,
      label:
          '${session.activity.title}. ${session.activity.categoryLabel}. '
          '$stepsLabel. Tempo: $timeLabel.',
      child: MergeSemantics(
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
                  Icons.check_circle_outline,
                  color: colors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.activity.title,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${session.activity.categoryLabel} · $stepsLabel · $timeLabel',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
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
        label: 'Carregando histórico',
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
                'Preparando seu histórico...',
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
