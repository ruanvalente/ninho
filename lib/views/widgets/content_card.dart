import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_button.dart';
import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/tokens.dart';

/// Generic titled card for calm content blocks (PRODUCT.md §10.3).
///
/// A header (optional icon + title), a free-form body and an optional action.
/// Pass [semanticLabel] when the whole card should be announced as one
/// region, following the pattern the home screens already use; otherwise the
/// inner widgets keep their own semantics and the action stays reachable.
class ContentCard extends StatelessWidget {
  const ContentCard({
    super.key,
    this.title,
    this.icon,
    this.leading,
    required this.child,
    this.semanticLabel,
    this.onTap,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionVariant = NinhoButtonVariant.primary,
  });

  /// Header title. When null, no header row is shown.
  final String? title;

  /// Icon shown before the title.
  final IconData? icon;

  /// Widget shown at the start of the body row (for example a large icon).
  /// Ignored when null.
  final Widget? leading;

  /// Main body of the card.
  final Widget child;

  /// When set, the card is announced as a single region with this label and
  /// the inner widgets are excluded from semantics.
  final String? semanticLabel;

  final VoidCallback? onTap;

  /// Optional action shown below the body. No button when null.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final NinhoButtonVariant actionVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title!, style: textTheme.titleMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (leading != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading!,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: child),
            ],
          )
        else
          child,
        if (actionLabel != null) ...[
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NinhoButton(
              label: actionLabel!,
              icon: actionIcon,
              variant: actionVariant,
              onPressed: onAction,
            ),
          ),
        ],
      ],
    );

    final card = NinhoCard(onTap: onTap, child: content);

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
        label: title,
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    return card;
  }
}
