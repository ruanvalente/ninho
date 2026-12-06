import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/guardian_home_summary.dart';
import '../../../viewmodels/guardian_home_view_model.dart';
import '../../widgets/activity_category_icon.dart';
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

  /// The pushed route may change the data behind this summary (a saved
  /// routine, a completed activity, a configured profile), so reload when
  /// returning to the home. The result is not trusted: the activity flow
  /// replaces its own route after completion and the pushed route then
  /// pops without a result.
  Future<void> _openRoute(String route) async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed(route);
    if (mounted) widget.viewModel.load();
  }

  /// Root-only routes such as the child profile setup live outside the
  /// shell tabs; the nested navigator would show "Página não encontrada".
  Future<void> _openRootRoute(String route, {Object? arguments}) async {
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).pushNamed(
      route,
      arguments: arguments,
    );
    if (mounted) widget.viewModel.load();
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
        return _buildContent(
          viewModel,
          viewModel.summary ?? const GuardianHomeSummary(),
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
              const SizedBox(height: AppSpacing.lg),
              if (summary.childName != null)
                _buildProfileCard(summary, theme)
              else
                EmptyState(
                  icon: Icons.child_care_outlined,
                  title: 'Perfil ativo',
                  message: 'Configure o perfil da criança para começar.',
                  actionLabel: 'Configurar perfil',
                  actionIcon: Icons.person_add_outlined,
                  onAction: () => _openRootRoute(
                    '/child-profile-setup',
                    arguments: ChildProfileSetupOrigin.guardianHome,
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),
              if (summary.daySummary case final day?)
                _buildDaySummaryCard(day, theme)
              else
                EmptyState(
                  icon: Icons.schedule_outlined,
                  title: 'Resumo de hoje',
                  message: 'Ainda não há atividades hoje.',
                  actionLabel: 'Explorar atividades',
                  actionIcon: Icons.grid_view_outlined,
                  onAction: () => _openRoute('/atividades'),
                ),
              const SizedBox(height: AppSpacing.xl),
              if (summary.recentActivities.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text('Atividades recentes', style: textTheme.titleMedium),
                ),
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
              ] else ...[
                EmptyState(
                  icon: Icons.history_outlined,
                  title: 'Atividades recentes',
                  message: 'Nenhuma atividade registrada ainda.',
                  actionLabel: 'Explorar atividades',
                  actionIcon: Icons.grid_view_outlined,
                  onAction: () => _openRoute('/atividades'),
                ),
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
    final routine = day.routine;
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
      progressValue: routine?.value,
      progressSummaryLabel: routine == null
          ? null
          : '${routine.summaryLabel}, ${day.routineCaption}',
      progressSemanticLabel: routine?.summaryLabel,
      percentLabel: routine?.percentLabel,
      semanticLabel: day.semanticLabel,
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
              Icon(
                activityCategoryIcon(activity.category),
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.categoryLabel, style: textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(activity.title, style: textTheme.titleSmall),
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
