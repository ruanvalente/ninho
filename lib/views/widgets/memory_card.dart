import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/design_system/ninho_focus_ring.dart';
import '../../core/design_system/tokens.dart';
import '../../models/entities/memory_card_state.dart';
import '../../models/entities/memory_pair.dart';

/// One card of the memory game. Always a button; never only color-coded.
class MemoryCard extends StatefulWidget {
  const MemoryCard({
    super.key,
    required this.state,
    required this.pair,
    required this.flipDuration,
    required this.rotate,
    required this.onTap,
  });

  final MemoryCardState state;
  final MemoryPair pair;
  final Duration flipDuration;
  final bool rotate;
  final VoidCallback? onTap;

  @override
  State<MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<MemoryCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final FocusNode _focusNode;

  bool get _faceUp => widget.state.isFaceUp || widget.state.isMatched;
  bool get _enabled => widget.state.isMatched ? false : widget.onTap != null;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: 'carta-${widget.state.position}');
    _controller = AnimationController(
      vsync: this,
      duration: widget.flipDuration,
      value: _faceUp ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(MemoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.flipDuration != oldWidget.flipDuration) {
      _controller.duration = widget.flipDuration;
    }
    final target = _faceUp ? 1.0 : 0.0;
    if (widget.flipDuration == Duration.zero) {
      _controller.value = target;
    } else if (target == 1.0) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _semanticLabel {
    final state = widget.state;
    if (state.isMatched) return 'Par encontrado: ${widget.pair.label}';
    if (state.isFaceUp) return widget.pair.label;
    return 'Carta virada para baixo, posição ${state.position + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final action = _enabled ? widget.onTap : null;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: _semanticLabel,
      onTap: action,
      child: ExcludeSemantics(
        child: NinhoFocusRing(
          focusNode: _focusNode,
          borderRadius: AppRadius.lg,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              focusNode: _focusNode,
              onTap: action,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _buildFace(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFace(BuildContext context) {
    final value = _controller.value;
    if (!widget.rotate || widget.flipDuration == Duration.zero) {
      return Stack(
        children: [
          Opacity(opacity: 1 - value, child: _buildBack(context)),
          Opacity(opacity: value, child: _buildFront(context)),
        ],
      );
    }
    final angle = value * math.pi;
    if (angle < math.pi / 2) {
      return Transform(
        transform: Matrix4.rotationY(angle),
        alignment: Alignment.center,
        child: _buildBack(context),
      );
    }
    return Transform(
      transform: Matrix4.rotationY(angle - math.pi),
      alignment: Alignment.center,
      child: _buildFront(context),
    );
  }

  Widget _buildBack(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: highContrast ? Border.all(color: colors.outline, width: 2) : null,
      ),
      child: Center(
        child: Icon(Icons.extension_outlined, color: colors.primary, size: 30),
      ),
    );
  }

  Widget _buildFront(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final matched = widget.state.isMatched;
    final highContrast = MediaQuery.highContrastOf(context);
    final fill = matched
        ? (highContrast ? colors.secondaryContainer : AppColors.successContainer)
        : colors.surfaceContainerLowest;
    final ink = matched && !highContrast
        ? AppColors.onSuccessContainer
        : matched ? colors.onSecondaryContainer : colors.onSurface;
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: highContrast ? Border.all(color: colors.outline, width: 2) : null,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SvgPicture.asset(
                      widget.pair.assetPath,
                      excludeFromSemantics: true,
                      errorBuilder: (context, _, _) => Text(
                        widget.pair.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.pair.label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: matched
                        ? colors.onSecondaryContainer
                        : colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (matched)
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: Icon(
                Icons.check_rounded,
                size: 20,
                color: ink,
              ),
            ),
        ],
      ),
    );
  }
}
