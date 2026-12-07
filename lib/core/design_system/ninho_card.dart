import 'package:material_ui/material_ui.dart';

import 'ninho_focus_ring.dart';
import 'tokens.dart';

class NinhoCard extends StatefulWidget {
  const NinhoCard({
    super.key,
    required this.child,
    this.onTap,
    this.shape,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final RoundedRectangleBorder? shape;
  final EdgeInsetsGeometry padding;

  @override
  State<NinhoCard> createState() => _NinhoCardState();
}

class _NinhoCardState extends State<NinhoCard> {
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
      borderRadius: AppRadius.xl,
      child: Card(
        margin: EdgeInsets.zero,
        shape: widget.shape,
        clipBehavior: widget.shape == null ? Clip.none : Clip.antiAlias,
        child: InkWell(
          focusNode: _focusNode,
          onTap: widget.onTap,
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
  }
}
