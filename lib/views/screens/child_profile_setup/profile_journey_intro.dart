import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';

class ProfileJourneyIntro extends StatelessWidget {
  const ProfileJourneyIntro({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: MediaQuery.highContrastOf(context)
            ? Border.all(color: colors.outline, width: 2)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            ProfileJourneyIcon(icon: icon, color: colors.primary),
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.headlineMedium),
            ),
            Text(description, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class ProfileJourneyIcon extends StatelessWidget {
  const ProfileJourneyIcon({
    super.key,
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: SizedBox.square(
        dimension: AppSizes.minimumTouchTarget,
        child: Icon(icon, color: color, size: 24),
      ),
    ),
  );
}
