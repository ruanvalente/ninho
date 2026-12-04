import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_button.dart';
import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/ninho_progress.dart';
import '../../core/design_system/tokens.dart';

/// Today's routine at a glance (PRODUCT.md §21): completed/total steps,
/// a calm progress bar and the next step, in the child's own rhythm.
///
/// Pure presentation: every value comes from the caller, already formatted by
/// the model or the ViewModel. Progress is participation, never a clinical
/// assessment.
class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.title,
    this.icon = Icons.task_alt,
    this.nextStep,
    required this.progressValue,
    required this.progressSummaryLabel,
    required this.percentLabel,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionVariant = NinhoButtonVariant.secondary,
  }) : assert(progressValue >= 0 && progressValue <= 1);

  final String title;

  /// Icon shown before the title.
  final IconData icon;

  /// Next step title, when there is one. The "Próximo:" line is hidden
  /// when null.
  final String? nextStep;

  /// Progress from 0 to 1.
  final double progressValue;

  /// Human summary such as "3 de 5 etapas concluídas".
  final String progressSummaryLabel;

  /// Human percentage such as "60%".
  final String percentLabel;

  /// Optional action shown below the progress. No button when null.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final NinhoButtonVariant actionVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return NinhoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: textTheme.titleMedium),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (nextStep != null) ...[
            Text('A seguir no seu ritmo', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Próximo: $nextStep', style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
          ],
          NinhoProgress(
            value: progressValue,
            semanticLabel: progressSummaryLabel,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(progressSummaryLabel, style: textTheme.bodySmall),
              ),
              Text(
                percentLabel,
                style: textTheme.labelLarge?.copyWith(color: colors.primary),
              ),
            ],
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NinhoButton(
                label: actionLabel!,
                variant: actionVariant,
                icon: actionIcon,
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
