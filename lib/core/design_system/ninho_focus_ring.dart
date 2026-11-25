import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Paints a persistent focus outline without changing the child's layout.
class NinhoFocusRing extends StatefulWidget {
  const NinhoFocusRing({
    super.key,
    required this.focusNode,
    required this.child,
    this.borderRadius = AppRadius.md,
  });

  final FocusNode focusNode;
  final Widget child;
  final double borderRadius;

  @override
  State<NinhoFocusRing> createState() => _NinhoFocusRingState();
}

class _NinhoFocusRingState extends State<NinhoFocusRing> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.focusNode.hasFocus
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: widget.child,
    );
  }
}
