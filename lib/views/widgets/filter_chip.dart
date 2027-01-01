import 'package:material_ui/material_ui.dart';

/// Selectable filter chip following the Serene Nest chip rules (DESIGN.md):
/// 40px tall, pill shape, mint surface with a visible checkmark when selected.
///
/// Wraps the Material [FilterChip] so its semantics (button, selected state)
/// and behavior stay unchanged; only the sizing and the default selected
/// color are standardized here.
class NinhoFilterChip extends StatelessWidget {
  const NinhoFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.selectedColor,
    this.labelStyle,
    this.focusNode,
    this.autofocus = false,
  });

  /// Minimum touch height for chips, per DESIGN.md ("Tags, Chips & Filters").
  static const double minHeight = 40;

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  /// Defaults to the theme secondary container (mint).
  final Color? selectedColor;
  final TextStyle? labelStyle;

  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: FilterChip(
        label: Text(label, style: labelStyle),
        selected: selected,
        showCheckmark: true,
        selectedColor:
            selectedColor ?? Theme.of(context).colorScheme.secondaryContainer,
        onSelected: onSelected,
        focusNode: focusNode,
        autofocus: autofocus,
      ),
    );
  }
}
