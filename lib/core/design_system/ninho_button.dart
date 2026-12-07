import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

enum NinhoButtonVariant { primary, secondary, ghost }

class NinhoButton extends StatelessWidget {
  const NinhoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.focusNode,
    this.variant = NinhoButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.leading,
    this.autofocus = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final NinhoButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final Widget? leading;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final buttonCallback = isLoading ? null : onPressed;
    final button = switch (variant) {
      NinhoButtonVariant.primary => FilledButton(
          onPressed: buttonCallback,
          focusNode: focusNode,
          autofocus: autofocus,
          child: _buildChild(context),
        ),
      NinhoButtonVariant.secondary => OutlinedButton(
          onPressed: buttonCallback,
          focusNode: focusNode,
          autofocus: autofocus,
          child: _buildChild(context),
        ),
      NinhoButtonVariant.ghost => TextButton(
          onPressed: buttonCallback,
          focusNode: focusNode,
          autofocus: autofocus,
          child: _buildChild(context),
        ),
    };

    return Semantics(
      button: true,
      enabled: buttonCallback != null,
      onTap: buttonCallback,
      label: isLoading ? 'Carregando $label' : label,
      child: ExcludeSemantics(child: button),
    );
  }

  Widget _buildChild(BuildContext context) {
    if (isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: switch (variant) {
                NinhoButtonVariant.primary => Theme.of(context).colorScheme.onPrimary,
                _ => Theme.of(context).colorScheme.primary,
              },
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    final leadingWidget = leading ?? (icon == null ? null : Icon(icon, size: 20));
    if (leadingWidget == null) return Text(label);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leadingWidget,
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(label, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
