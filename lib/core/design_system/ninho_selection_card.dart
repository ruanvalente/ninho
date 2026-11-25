import 'package:material_ui/material_ui.dart';

import 'ninho_card.dart';
import 'tokens.dart';

/// Accessible single-choice or multi-choice card used by setup screens.
class NinhoSelectionCard extends StatelessWidget {
  const NinhoSelectionCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.subtitle,
    this.exclusive = false,
  });

  final String label;
  final String? subtitle;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final bool exclusive;

  @override
  Widget build(BuildContext context) {
    final action = enabled ? onTap : null;
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outline;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: exclusive,
      label: subtitle == null ? label : '$label. $subtitle',
      onTap: action,
      child: ExcludeSemantics(
        child: NinhoCard(
          onTap: action,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: textTheme.labelLarge),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(subtitle!, style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
