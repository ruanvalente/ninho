import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_focus_ring.dart';
import '../../../core/design_system/ninho_progress.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/guardian_home_summary.dart';
import '../../../viewmodels/guardian_home_view_model.dart';

const double _contentMaxWidth = 640;
const String _profileSwitchPlaceholder = '/selecao-perfil';
const String _homeRoute = '/home-responsavel';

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

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label, this.route);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}

const List<_NavItem> _navItems = <_NavItem>[
  _NavItem(Icons.home_outlined, Icons.home, 'Início', _homeRoute),
  _NavItem(
    Icons.grid_view_outlined,
    Icons.grid_view_rounded,
    'Atividades',
    '/atividades',
  ),
  _NavItem(
    Icons.calendar_month_outlined,
    Icons.calendar_month,
    'Rotina',
    '/rotina',
  ),
  _NavItem(Icons.trending_up_outlined, Icons.trending_up, 'Progresso', '/progresso'),
  _NavItem(Icons.person_outline, Icons.person, 'Perfil', '/perfil'),
];

class GuardianHomeScreen extends StatefulWidget {
  const GuardianHomeScreen({super.key, required this.viewModel});

  final GuardianHomeViewModel viewModel;

  @override
  State<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

class _GuardianHomeScreenState extends State<GuardianHomeScreen> {
  final List<FocusNode> _navigationFocusNodes = List<FocusNode>.generate(
    _navItems.length,
    (_) => FocusNode(),
  );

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
    for (final node in _navigationFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  void _openRoute(String route) {
    if (mounted) Navigator.of(context).pushNamed(route);
  }

  void _returnHome() {
    // Keep the guardian Home as the destination: the splash replaces its route,
    // so the first route in the stack can be login or the child's Home.
    if (mounted) {
      Navigator.of(context).popUntil(
        (route) => route.settings.name == _homeRoute,
      );
    }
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
      bottomNavigationBar: _buildBottomNavigation(colors, theme.textTheme),
    );
  }

  Widget _buildBody(GuardianHomeViewModel viewModel, ThemeData theme) {
    switch (viewModel.status) {
      case GuardianHomeStatus.idle:
      case GuardianHomeStatus.loading:
        return _buildLoading(theme.textTheme);
      case GuardianHomeStatus.failure:
        return _buildScrollableState(_buildError(viewModel, theme));
      case GuardianHomeStatus.success:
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

  Widget _buildError(GuardianHomeViewModel viewModel, ThemeData theme) {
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
                'Ainda não há novidades para mostrar',
                style: textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Quando houver atividades, elas aparecem neste espaço.',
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
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      container: true,
      label: day.semanticLabel,
      child: ExcludeSemantics(
        child: NinhoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.schedule_outlined, color: colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Resumo de hoje',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ),
                  Text(day.weekdayLabel, style: textTheme.labelSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _buildMetric(day.activityLabel,
                        day.activitiesCaption, theme),
                  ),
                  Expanded(
                    child:
                        _buildMetric(day.minutesLabel, 'tempo leve e guiado', theme),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(day.routineLabel, style: textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              NinhoProgress(
                value: day.routine.value,
                semanticLabel: day.routine.summaryLabel,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${day.routine.summaryLabel}, ${day.routineCaption}',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    day.routine.percentLabel,
                    style: textTheme.labelLarge?.copyWith(color: colors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(String value, String caption, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(caption, style: theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _buildNotesCard(String notes, ThemeData theme) {
    return Semantics(
      container: true,
      label: notes,
      child: ExcludeSemantics(
        child: NinhoCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.eco_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(notes, style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
        ),
      ),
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
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      container: true,
      label: suggestion.semanticLabel,
      child: ExcludeSemantics(
        child: NinhoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.favorite_outline, color: colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        suggestion.title,
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                suggestion.description,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NinhoButton(
                  label: suggestion.actionLabel,
                  variant: NinhoButtonVariant.secondary,
                  icon: Icons.grid_view_outlined,
                  onPressed: () => _openRoute('/atividades'),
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

  Widget _buildBottomNavigation(ColorScheme colors, TextTheme textTheme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - AppSpacing.xs * 2;
        final perItem = availableWidth / _navItems.length;
        final itemWidth = perItem < 66 ? 66.0 : perItem;

        return DecoratedBox(
          key: const Key('guardian-bottom-nav'),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xs,
                horizontal: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  for (var index = 0; index < _navItems.length; index++)
                    SizedBox(
                      width: itemWidth,
                      child: _buildNavigationItem(
                        _navItems[index],
                        index: index,
                        selected: index == 0,
                        colors: colors,
                        textTheme: textTheme,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavigationItem(
    _NavItem item, {
    required int index,
    required bool selected,
    required ColorScheme colors,
    required TextTheme textTheme,
  }) {
    final foreground =
        selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;
    final activate = selected ? _returnHome : () => _openRoute(item.route);
    final focusNode = _navigationFocusNodes[index];

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: activate,
      child: ExcludeSemantics(
        child: NinhoFocusRing(
          focusNode: focusNode,
          borderRadius: AppRadius.xl,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              focusNode: focusNode,
              focusColor: colors.primary,
              onTap: activate,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minimumTouchTarget + 8,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: 2,
                ),
                decoration: selected
                    ? BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? item.selectedIcon : item.icon,
                      color: foreground,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: textTheme.labelSmall?.copyWith(color: foreground),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.clip,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
