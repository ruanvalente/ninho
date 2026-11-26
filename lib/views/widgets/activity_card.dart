import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/tokens.dart';
import '../../models/entities/activity.dart';

IconData activityCategoryIcon(ActivityCategory category) => switch (category) {
  ActivityCategory.attention => Icons.center_focus_strong_outlined,
  ActivityCategory.memory => Icons.psychology_outlined,
  ActivityCategory.emotions => Icons.sentiment_satisfied_outlined,
  ActivityCategory.communication => Icons.chat_bubble_outline,
  ActivityCategory.social => Icons.diversity_1_outlined,
  ActivityCategory.autonomy => Icons.eco_outlined,
};

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.activity, this.onTap});

  final Activity activity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final label = onTap == null
        ? '${activity.categoryLabel}. ${activity.title}. ${activity.durationLabel}. ${activity.difficulty.label}'
        : activity.semanticsLabel;

    return Semantics(
      button: onTap != null,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Icon(
                      activityCategoryIcon(activity.category),
                      color: colors.primary,
                      size: 28,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.schedule_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(activity.durationLabel, style: textTheme.labelMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(activity.title, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(activity.description, style: textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Text(
                activity.metadataLabel,
                style: textTheme.labelSmall?.copyWith(color: colors.primary),
              ),
              if (onTap != null) ...[
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Começar',
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: colors.primary,
                      ),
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
}
