import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/tokens.dart';

/// Small, calm celebration of participation (PRODUCT.md §31, §43).
///
/// No score, no ranking and no streak pressure: the message names what
/// happened, in the child's own rhythm.
class AchievementCard extends StatelessWidget {
  const AchievementCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.star_border_rounded,
    this.iconColor,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String message;

  /// Decorative icon. Defaults to a soft star.
  final IconData icon;

  /// Defaults to the theme tertiary color (soft amber).
  final Color? iconColor;

  final VoidCallback? onTap;

  /// When set, the card is announced as a single region with this label and
  /// the inner widgets are excluded from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    final card = NinhoCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor ?? colors.tertiary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(message, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        button: onTap != null,
        label: semanticLabel,
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    if (onTap != null) {
      return Semantics(
        button: true,
        label: '$title. $message',
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    return card;
  }
}
