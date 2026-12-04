import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/guardian_home_summary.dart';
import '../../../viewmodels/guardian_home_view_model.dart';
import '../../widgets/content_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/progress_card.dart';

const double _contentMaxWidth = 640;
const String _profileSwitchPlaceholder = '/selecao-perfil';

String _quickAccessRoute(GuardianQuickAccessKind kind) => switch (kind) {
      GuardianQuickAccessKind.history => '/historico',
      GuardianQuickAccessKind.routine => '/rotina',
      GuardianQuickAccessKind.activities => '/atividades',
      GuardianQuickAccessKind.preferences => '/preferencias-sensoriais',
    };

IconData _activityIcon(GuardianActivityKind kind) => switch (kind) {
      GuardianActivityKind.memory => Icons.extension_outlined,
      GuardianActivityKind.emotions => Icons.sentiment_satisfied_outlined,
      GuardianActivityKind.focus => Icons.self_improvement_outlined,
    };

IconData _quickAccessIcon(GuardianQuickAccessKind kind) => switch (kind) {
      GuardianQuickAccessKind.history => Icons.history_outlined,
      GuardianQuickAccessKind.routine => Icons.calendar_month_outlined,
      GuardianQuickAccessKind.activities => Icons.grid_view_outlined,
      GuardianQuickAccessKind.preferences => Icons.tune_outlined,
    };

class GuardianHomeScreen extends StatefulWidget {
  const GuardianHomeScreen({super.key, required this.viewModel});

  final GuardianHomeViewModel viewModel;

  @override
  State<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

class _GuardianHomeScreenState extends State<GuardianHomeScreen> {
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        automaticallyImplyLeading: false,
        title: Semantics(
          header: true,
          child: const Text('Ninho'),
        ),
      ),
      body: SafeArea(child: _buildBody(widget.viewModel, theme)),
    );
  }

  Widget _buildBody(GuardianHomeViewModel viewModel, ThemeData theme) {
    switch (viewModel.status) {
      case GuardianHomeStatus.idle:
      case GuardianHomeStatus.loading:
        return _buildLoading(theme.textTheme);
      case GuardianHomeStatus.failure:
        return _buildScrollableState(_buildError(viewModel));
      case GuardianHomeStatus.success:
        final summary = viewModel.summary;
        if (summary == null || summary.isEmpty) {
          return _buildScrollableState(_buildEmpty());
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
        label: 'Carregando o resumo do dia',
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
                'Preparando o resumo...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(GuardianHomeViewModel viewModel) {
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

  Widget _buildEmpty() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: EmptyState(
        title: 'Ainda não há novidades para mostrar',
        message: 'Quando houver atividades, elas aparecem neste espaço.',
        actionLabel: 'Explorar atividades',
        actionIcon: Icons.grid_view_outlined,
        onAction: () => _openRoute('/atividades'),
      ),
    );
  }

  Widget _buildContent(
    GuardianHomeViewModel viewModel,
    GuardianHomeSummary summary,
    ThemeData theme,
  ) {
    final textTheme = theme.textTheme;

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
                child: Text(viewModel.greeting, style: textTheme.headlineSmall),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (summary.intro != null)
                Text(summary.intro!, style: textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              _buildProfileCard(summary, theme),
              const SizedBox(height: AppSpacing.xl),
              if (summary.daySummary case final day?) ...[
                _buildDaySummaryCard(day, theme),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (summary.notes != null) ...[
                Semantics(
                  header: true,
                  child: Text('Um olhar carinhoso', style: textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildNotesCard(summary.notes!, theme),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (summary.recentActivities.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text('Atividades recentes', style: textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('Momentos vivenciados hoje', style: textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Column(
                  children: [
                    for (final activity in summary.recentActivities) ...[
                      _buildRecentActivityCard(activity, theme),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (summary.suggestion case final suggestion?) ...[
                _buildSuggestionCard(suggestion, theme),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (summary.quickAccess.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text('Acesso rápido', style: textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final access in summary.quickAccess)
                      SizedBox(
                        width: 150,
                        child: _buildQuickAccessCard(access, theme),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(GuardianHomeSummary summary, ThemeData theme) {
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      button: true,
      label: 'Perfil ativo: ${summary.childLabel}. Trocar perfil',
      onTap: () => _openRoute(_profileSwitchPlaceholder),
      child: ExcludeSemantics(
        child: NinhoCard(
          onTap: () => _openRoute(_profileSwitchPlaceholder),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: const Icon(Icons.child_care_outlined),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Perfil ativo', style: textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      summary.childLabel,
                      style: textTheme.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 88,
                child: NinhoButton(
                  label: 'Trocar',
                  variant: NinhoButtonVariant.secondary,
                  onPressed: () => _openRoute(_profileSwitchPlaceholder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDaySummaryCard(GuardianDaySummary day, ThemeData theme) {
    return ProgressCard(
      title: 'Resumo de hoje',
      subtitle: day.weekdayLabel,
      metrics: [
        ProgressMetric(
          value: day.activityLabel,
          caption: day.activitiesCaption,
        ),
        ProgressMetric(
          value: day.minutesLabel,
          caption: 'tempo leve e guiado',
        ),
      ],
      progressTitle: day.routineLabel,
      progressValue: day.routine.value,
      progressSummaryLabel:
          '${day.routine.summaryLabel}, ${day.routineCaption}',
      progressSemanticLabel: day.routine.summaryLabel,
      percentLabel: day.routine.percentLabel,
      semanticLabel: day.semanticLabel,
    );
  }

  Widget _buildNotesCard(String notes, ThemeData theme) {
    return ContentCard(
      leading: Icon(Icons.eco_outlined, color: theme.colorScheme.primary),
      semanticLabel: notes,
      child: Text(notes, style: theme.textTheme.bodyMedium),
    );
  }

  Widget _buildRecentActivityCard(
    GuardianRecentActivity activity,
    ThemeData theme,
  ) {
    final textTheme = theme.textTheme;

    return Semantics(
      container: true,
      label: activity.semanticLabel,
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_activityIcon(activity.kind),
                  color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.categoryLabel, style: textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(activity.title, style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(activity.statusLabel, style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(activity.description, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(GuardianSuggestion suggestion, ThemeData theme) {
    return ContentCard(
      icon: Icons.favorite_outline,
      title: suggestion.title,
      semanticLabel: suggestion.semanticLabel,
      actionLabel: suggestion.actionLabel,
      actionIcon: Icons.grid_view_outlined,
      actionVariant: NinhoButtonVariant.secondary,
      onAction: () => _openRoute('/atividades'),
      child: Text(
        suggestion.description,
        style: theme.textTheme.bodyMedium,
      ),
    );
  }

  Widget _buildQuickAccessCard(GuardianQuickAccess access, ThemeData theme) {
    return Semantics(
      button: true,
      label: access.semanticLabel,
      onTap: () => _openRoute(_quickAccessRoute(access.kind)),
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => _openRoute(_quickAccessRoute(access.kind)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_quickAccessIcon(access.kind),
                  color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.sm),
              Text(
                access.label,
                style: theme.textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.clip,
              ),
            ],
          ),
        ),
      ),
    );
  }

}
