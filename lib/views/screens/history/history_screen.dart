import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/history_view_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/ninho_app_shell.dart';
import '../../widgets/progress_session_tile.dart';
import '../../widgets/v2_journey_layout.dart';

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
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        titleTextStyle: theme.textTheme.titleMedium,
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: IconButton.filledTonal(
                    tooltip: 'Voltar',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              )
            : null,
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
    return V2JourneyLayout(
      maxWidth: _contentMaxWidth,
      children: [
        V2JourneyPanel(
          emphasis: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      backgroundColor: theme.colorScheme.surfaceContainerLowest,
                      foregroundColor: theme.colorScheme.primary,
                      child: const Icon(Icons.history_rounded),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Atividades realizadas', style: theme.textTheme.titleLarge),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Consulte as sessões concluídas, organizadas por data.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        for (final group in groups) ...[
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(group.label, style: theme.textTheme.titleMedium),
          ),
          for (final session in group.sessions) ...[
            const SizedBox(height: AppSpacing.xs),
            ProgressSessionTile(session: session, showSteps: true),
          ],
        ],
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
