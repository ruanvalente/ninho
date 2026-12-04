import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_button.dart';
import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/tokens.dart';

/// Calm state card for empty content (PRODUCT.md §38).
///
/// Names the absence, explains it kindly and offers a next step. Copy stays
/// in pt-BR, without blame language or clinical terms.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon = Icons.spa_outlined,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.iconColor,
  });

  /// Decorative icon shown above the title. Excluded from semantics: the
  /// title and the message already describe the state.
  final IconData icon;

  final String title;
  final String message;

  /// Optional next step. No button is shown when [actionLabel] is null.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  /// Defaults to the theme primary color; [ErrorState] passes the error color.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: iconColor ?? colors.primary),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message, style: theme.textTheme.bodyMedium),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NinhoButton(
                label: actionLabel!,
                icon: actionIcon,
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
