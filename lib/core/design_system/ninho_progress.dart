import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Calm progress bar (Serene Nest) that announces itself as a single
/// semantics node.
///
/// The [semanticLabel] — and the percent as the node's value — is announced
/// on its own. The [Semantics] wrapper is a container, so the label does
/// not merge into an ancestor: inside a card, [NinhoCard]'s [InkWell]
/// would otherwise absorb it and a screen reader would announce the whole
/// card at once, with the summary repeated. The inner indicator is excluded
/// from semantics because the wrapper already announces it.
class NinhoProgress extends StatelessWidget {
  const NinhoProgress({
    super.key,
    required this.semanticLabel,
    this.value,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// Label announced for the progress bar, such as "3 de 5 etapas
  /// concluídas".
  final String semanticLabel;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final percentValue =
        value == null ? null : '${(value! * 100).round()}%';
    return Semantics(
      container: true,
      label: semanticLabel,
      value: percentValue,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.progressHeight / 2),
          child: LinearProgressIndicator(
            value: value,
            minHeight: AppSizes.progressHeight,
          ),
        ),
      ),
    );
  }
}
