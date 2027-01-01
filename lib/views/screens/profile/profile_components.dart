import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';

const profilePagePadding = EdgeInsets.fromLTRB(22, 14, 22, AppSpacing.xl);

IconData profileAvatarIcon(ChildAvatar avatar) => switch (avatar) {
  ChildAvatar.lion => Icons.pets_outlined,
  ChildAvatar.child => Icons.child_care_outlined,
  ChildAvatar.headphones => Icons.headphones_outlined,
  ChildAvatar.bird => Icons.flutter_dash_outlined,
  ChildAvatar.star => Icons.star_border,
};

IconData profileFavoriteIcon(FavoriteActivity activity) => switch (activity) {
  FavoriteActivity.matchingPairs => Icons.grid_on_outlined,
  FavoriteActivity.findObject => Icons.search_outlined,
  FavoriteActivity.feelings => Icons.mood_outlined,
  FavoriteActivity.sequence => Icons.view_quilt_outlined,
  FavoriteActivity.morningRoutine => Icons.schedule_outlined,
};

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({super.key, required this.child, this.tinted = false});

  final Widget child;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highContrast = MediaQuery.highContrastOf(context);
    return CardTheme(
      data: CardTheme.of(context).copyWith(
        color: !highContrast && tinted
            ? theme.colorScheme.surfaceContainer
            : theme.colorScheme.surfaceContainerLowest,
      ),
      child: NinhoCard(
        shape: highContrast
            ? null
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}

class ProfileHeading extends StatelessWidget {
  const ProfileHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
    ),
  );
}

class ProfileBanner extends StatelessWidget {
  const ProfileBanner({
    super.key,
    required this.icon,
    required this.title,
    this.details,
  });

  final IconData icon;
  final String title;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ProfilePanel(
      tinted: true,
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 29,
              backgroundColor: theme.colorScheme.surfaceContainerLowest,
              foregroundColor: theme.colorScheme.primary,
              child: Icon(icon, size: 29),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineSmall),
                ),
                if (details case final description?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  description,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
