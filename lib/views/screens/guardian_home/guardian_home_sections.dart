import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/guardian_home_summary.dart';
import '../../widgets/activity_category_icon.dart';
import '../../widgets/empty_state.dart';

class GuardianHomeHeader extends StatelessWidget {
  const GuardianHomeHeader({
    super.key,
    required this.greeting,
    required this.childLabel,
    required this.onViewProfile,
    required this.onConfigureProfile,
  });

  final String greeting;
  final String? childLabel;
  final VoidCallback onViewProfile;
  final VoidCallback onConfigureProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Text(
                  'Responsável',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              header: true,
              child: Text(greeting, style: theme.textTheme.headlineMedium),
            ),
            const SizedBox(height: 4),
            Text(
              'Acompanhe o dia da criança',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            if (childLabel case final label?)
              _ProfileLink(label: label, onTap: onViewProfile)
            else
              EmptyState(
                icon: Icons.child_care_outlined,
                title: 'Perfil ativo',
                message: 'Configure o perfil da criança para começar.',
                actionLabel: 'Configurar perfil',
                actionIcon: Icons.person_add_outlined,
                onAction: onConfigureProfile,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label: 'Ver perfil da criança. Perfil ativo: $label',
      onTap: onTap,
      child: _buildCard(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CardTheme(
      data: CardTheme.of(context).copyWith(color: colors.surfaceContainerLow),
      child: NinhoCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 285 ||
                MediaQuery.textScalerOf(context).scale(14) > 17;
            final identity = Row(
              children: [
                const _IconBadge(icon: Icons.child_care_outlined),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Perfil ativo', style: theme.textTheme.labelSmall),
                      Text(label, style: theme.textTheme.labelMedium),
                    ],
                  ),
                ),
              ],
            );
            final action = Text(
              'Ver perfil',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            );
            const arrow = ExcludeSemantics(
              child: Icon(Icons.arrow_forward_rounded, size: 18),
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  identity,
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(child: action),
                      arrow,
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: identity),
                const SizedBox(width: AppSpacing.xs),
                action,
                const SizedBox(width: AppSpacing.xs),
                arrow,
              ],
            );
          },
        ),
      ),
    );
  }
}

class GuardianHomeSections extends StatelessWidget {
  const GuardianHomeSections({
    super.key,
    required this.summary,
    required this.onOpenRoute,
  });

  final GuardianHomeSummary summary;
  final ValueChanged<String> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.daySummary case final day?)
          _DayOverview(day: day)
        else ...[
          const _SectionTitle('Resumo de hoje'),
          const SizedBox(height: AppSpacing.xs),
          const NinhoCard(child: Text('Ainda não há atividades hoje.')),
        ],
        const SizedBox(height: AppSpacing.lg),
        const _SectionTitle('Atividades recentes'),
        const SizedBox(height: AppSpacing.xs),
        if (summary.recentActivities.isEmpty)
          NinhoCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: _IconText(
              icon: Icons.history_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nenhuma atividade registrada',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'As atividades concluídas aparecem aqui.',
                    style: _smallText(context),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _ExploreButton(onPressed: () => onOpenRoute('/atividades')),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              for (final activity in summary.recentActivities)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: _RecentActivity(activity: activity),
                ),
            ],
          ),
        if (summary.quickAccess.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          const _SectionTitle('Acesso rápido'),
          const SizedBox(height: AppSpacing.xs),
          _QuickAccessGrid(
            links: summary.quickAccess,
            onOpenRoute: onOpenRoute,
          ),
        ],
      ],
    );
  }
}

class _DayOverview extends StatelessWidget {
  const _DayOverview({required this.day});

  final GuardianDaySummary day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final routine = day.routine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Spread(
          start: const _SectionTitle('Resumo de hoje'),
          end: Text(day.weekdayLabel, style: _smallText(context)),
        ),
        const SizedBox(height: AppSpacing.xs),
        NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Spread(
                start: _Metric(
                  value: day.activityLabel,
                  label: 'Atividades realizadas',
                ),
                end: _Metric(
                  value: day.minutesLabel,
                  label: 'Tempo em atividades',
                ),
                equalWidth: true,
              ),
              if (routine != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Divider(color: colors.surfaceContainerHigh, height: 1),
                const SizedBox(height: AppSpacing.xs),
                _Spread(
                  start: Text(
                    day.routineLabel ?? 'Rotina',
                    style: textTheme.labelMedium,
                  ),
                  end: Text(
                    '${routine.completed} de ${routine.total} etapas',
                    semanticsLabel: routine.summaryLabel,
                    style: _smallText(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: routine.value,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    backgroundColor: colors.surfaceContainerHigh,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '$value, $label',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: text.headlineSmall),
          Text(label, style: _smallText(context)),
        ],
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.activity});

  final GuardianRecentActivity activity;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: activity.semanticLabel,
      excludeSemantics: true,
      child: NinhoCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: _IconText(
          icon: activityCategoryIcon(activity.category),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(activity.title, style: text.labelMedium),
              Text(
                '${activity.categoryLabel} · ${activity.description}',
                style: _smallText(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({required this.links, required this.onOpenRoute});

  final List<GuardianQuickAccess> links;
  final ValueChanged<String> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            constraints.maxWidth >= 310 &&
            MediaQuery.textScalerOf(context).scale(14) <= 17;
        final width = twoColumns
            ? (constraints.maxWidth - AppSpacing.xs) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final link in links)
              SizedBox(width: width, child: _buildLink(context, link)),
          ],
        );
      },
    );
  }

  Widget _buildLink(BuildContext context, GuardianQuickAccess link) {
    final (route, icon) = switch (link.kind) {
      GuardianQuickAccessKind.history => ('/historico', Icons.history_outlined),
      GuardianQuickAccessKind.routine => (
        '/rotina',
        Icons.calendar_month_outlined,
      ),
      GuardianQuickAccessKind.activities => (
        '/atividades',
        Icons.grid_view_outlined,
      ),
      GuardianQuickAccessKind.preferences => (
        '/preferencias-sensoriais',
        Icons.tune_outlined,
      ),
    };
    void open() => onOpenRoute(route);
    return Semantics(
      button: true,
      label: link.semanticLabel,
      onTap: open,
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.xs),
          onTap: open,
          child: _IconText(
            icon: icon,
            child: Text(
              link.label,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread({
    required this.start,
    required this.end,
    this.equalWidth = false,
  });

  final Widget start;
  final Widget end;
  final bool equalWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 255 ||
            MediaQuery.textScalerOf(context).scale(14) > 17) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [start, const SizedBox(height: 4), end],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: start),
            const SizedBox(width: AppSpacing.xs),
            if (equalWidth)
              Expanded(child: end)
            else
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: end,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IconBadge(icon: icon),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: child),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, size: 20, color: colors.primary),
      ),
    );
  }
}

TextStyle? _smallText(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12, height: 1.4);

class _ExploreButton extends StatelessWidget {
  const _ExploreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return OutlinedButton(
      style:
          OutlinedButton.styleFrom(
            backgroundColor: colors.surfaceContainerLow,
            foregroundColor: colors.primary,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            side: MediaQuery.highContrastOf(context)
                ? BorderSide(color: colors.outline)
                : BorderSide.none,
          ).copyWith(
            side: WidgetStateProperty.resolveWith(
              (states) =>
                  states.contains(WidgetState.focused) ||
                      MediaQuery.highContrastOf(context)
                  ? BorderSide(color: colors.outline, width: 2)
                  : BorderSide.none,
            ),
          ),
      onPressed: onPressed,
      child: Text(
        'Explorar atividades',
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium?.copyWith(color: colors.primary),
      ),
    );
  }
}
