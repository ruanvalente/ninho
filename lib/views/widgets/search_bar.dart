import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_text_field.dart';

/// Search field with a clear action (PRODUCT.md §23).
///
/// Wraps [NinhoTextField] with the search icon and a "Limpar busca" button
/// that appears only while there is text. The caller owns the query state:
/// [onChanged] receives every keystroke and [onClear] runs when the user
/// clears the field, so the caller can reset its own filter state too.
class NinhoSearchBar extends StatelessWidget {
  const NinhoSearchBar({
    super.key,
    required this.controller,
    this.label = 'Buscar',
    this.hintText,
    this.focusNode,
    this.onChanged,
    required this.onClear,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final VoidCallback onClear;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return NinhoTextField(
          controller: controller,
          label: label,
          hintText: hintText,
          focusNode: focusNode,
          enabled: enabled,
          textInputAction: TextInputAction.search,
          prefixIcon: const Icon(Icons.search_outlined),
          onChanged: onChanged,
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Limpar busca',
                  onPressed: onClear,
                ),
        );
      },
    );
  }
}
