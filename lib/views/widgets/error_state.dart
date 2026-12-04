import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';

/// Calm state card for load failures (PRODUCT.md §39).
///
/// Human message in pt-BR with a retry action. Never exposes stack traces or
/// technical details. Shares its layout with [EmptyState] so empty and error
/// states stay consistent across screens.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.icon = Icons.cloud_off_outlined,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  /// Decorative icon shown above the title.
  final IconData icon;

  final String title;
  final String message;

  /// Optional retry action. No button is shown when [actionLabel] is null.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      onAction: onAction,
      iconColor: Theme.of(context).colorScheme.error,
    );
  }
}
