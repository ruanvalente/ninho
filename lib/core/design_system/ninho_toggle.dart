import 'package:material_ui/material_ui.dart';

import 'ninho_focus_ring.dart';

class NinhoToggle extends StatefulWidget {
  const NinhoToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? subtitle;

  @override
  State<NinhoToggle> createState() => _NinhoToggleState();
}

class _NinhoToggleState extends State<NinhoToggle> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return NinhoFocusRing(
      focusNode: _focusNode,
      child: SwitchListTile(
        value: widget.value,
        onChanged: widget.onChanged,
        focusNode: _focusNode,
        title: Text(widget.label, style: textTheme.labelLarge),
        subtitle: widget.subtitle == null
            ? null
            : Text(widget.subtitle!, style: textTheme.bodySmall),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

class NinhoCheckbox extends StatefulWidget {
  const NinhoCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool?>? onChanged;

  @override
  State<NinhoCheckbox> createState() => _NinhoCheckboxState();
}

class _NinhoCheckboxState extends State<NinhoCheckbox> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NinhoFocusRing(
      focusNode: _focusNode,
      child: CheckboxListTile(
        value: widget.value,
        onChanged: widget.onChanged,
        focusNode: _focusNode,
        title: Text(
          widget.label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
