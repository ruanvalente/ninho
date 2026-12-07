import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tokens.dart';
import '../../models/duration_labels.dart';
import '../../models/entities/activity_session.dart';
import 'activity_category_icon.dart';
import 'v2_journey_layout.dart';

class ProgressSessionTile extends StatelessWidget {
  const ProgressSessionTile({
    super.key,
    required this.session,
    this.showSteps = false,
  });

  final ActivitySession session;
  final bool showSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final activity = session.activity;
    final title = activity.title;
    final category = activity.categoryLabel;
    final steps = '${session.completedSteps} de ${session.totalSteps} passos concluídos';
    final duration = elapsedLabel(session.elapsed);
    final metadata = showSteps ? '$category · $steps' : category;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$title. $category.${showSteps ? ' $steps.' : ''} Tempo: $duration.',
      child: V2JourneyPanel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Icon(activityCategoryIcon(activity.category), color: colors.primary, size: 20),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(metadata, style: theme.textTheme.bodySmall),
                      _DurationPill(duration: duration),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationPill extends StatelessWidget {
  const _DurationPill({required this.duration});

  final String duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 14, color: colors.primary),
            const SizedBox(width: 4),
            Flexible(child: Text(duration, style: theme.textTheme.labelMedium)),
          ],
        ),
      ),
    );
  }
}
