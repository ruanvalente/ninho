import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/ninho_progress.dart';
import '../../core/design_system/tokens.dart';

/// One metric shown in a [ProgressCard], such as "4 / atividades no ritmo
/// da criança".
class ProgressMetric {
  const ProgressMetric({required this.value, required this.caption});

  final String value;
  final String caption;
}

/// Day summary with metrics and a calm progress bar (PRODUCT.md §22, §29, §30).
///
/// Shows participation only — counts and time in the child's own rhythm — and
/// never frames progress as a clinical result or a comparison.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.title,
    this.titleStyle,
    this.icon = Icons.schedule_outlined,
    this.subtitle,
    this.metrics = const <ProgressMetric>[],
    this.progressTitle,
    this.progressValue,
    this.progressSummaryLabel,
    this.progressSemanticLabel,
    this.percentLabel,
    this.semanticLabel,
  }) : assert(progressValue == null ||
            (progressValue >= 0 && progressValue <= 1));

  final String title;

  /// Defaults to [TextTheme.titleMedium]. Pass a body style when the title
  /// is a summary line rather than a section heading.
  final TextStyle? titleStyle;

  /// Icon shown before the title. Pass null for a title without an icon.
  final IconData? icon;

  /// Small label shown at the end of the header row (for example the weekday).
  final String? subtitle;

  /// Metric columns shown between the header and the progress bar.
  final List<ProgressMetric> metrics;

  /// Label shown above the progress bar (for example the routine name).
  final String? progressTitle;

  /// Progress from 0 to 1. Null hides the bar — use when the period has no
  /// declared denominator (for example the Progress screen's "Tudo" filter,
  /// where the span since the first session is not stated in the label).
  final double? progressValue;

  /// Human summary shown below the bar, such as "4 de 5 etapas concluídas".
  /// Hidden when null.
  final String? progressSummaryLabel;

  /// Label announced for the progress bar. Defaults to
  /// [progressSummaryLabel] or the title.
  final String? progressSemanticLabel;

  /// Human percentage such as "80%". Hidden when null.
  final String? percentLabel;

  /// When set, the card is announced as a single region with this label and
  /// the inner widgets are excluded from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: titleStyle ?? textTheme.titleMedium,
                ),
              ),
            ),
            if (subtitle != null)
              Text(subtitle!, style: textTheme.labelSmall),
          ],
        ),
        if (metrics.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final metric in metrics)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metric.value,
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(metric.caption, style: textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (progressTitle != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(progressTitle!, style: textTheme.labelMedium),
        ],
        if (progressValue != null) ...[
          const SizedBox(height: AppSpacing.sm),
          NinhoProgress(
            value: progressValue,
            semanticLabel:
                progressSemanticLabel ?? progressSummaryLabel ?? title,
          ),
        ],
        if (progressSummaryLabel != null || percentLabel != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: progressSummaryLabel == null
                ? MainAxisAlignment.end
                : MainAxisAlignment.spaceBetween,
            children: [
              if (progressSummaryLabel != null)
                Expanded(
                  child: Text(
                    progressSummaryLabel!,
                    style: textTheme.bodySmall,
                  ),
                ),
              if (percentLabel != null)
                Text(
                  percentLabel!,
                  style: textTheme.labelLarge?.copyWith(color: colors.primary),
                ),
            ],
          ),
        ],
      ],
    );

    final card = NinhoCard(child: content);

    if (semanticLabel == null) return card;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: card),
    );
  }
}
