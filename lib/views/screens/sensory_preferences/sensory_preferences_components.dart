part of 'sensory_preferences_screen.dart';

class _PreferencePanel extends StatelessWidget {
  const _PreferencePanel({
    required this.child,
    this.radius = AppRadius.lg,
    this.color,
  });

  final Widget child;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(radius),
        border: highContrast
            ? Border.all(color: scheme.outline, width: 2)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        child: child,
      ),
    );
  }
}

class _PreferenceBadge extends StatelessWidget {
  const _PreferenceBadge(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs + 2),
          child: Icon(icon, color: scheme.primary),
        ),
      ),
    );
  }
}

class _PreferencesIntro extends StatelessWidget {
  const _PreferencesIntro();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _PreferencePanel(
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PreferenceBadge(Icons.tune_rounded),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            header: true,
            child: Text('Do seu jeito', style: text.headlineMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Ajuste som, movimento e leitura no seu ritmo.',
            style: text.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AutosaveNote extends StatelessWidget {
  const _AutosaveNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'As mudanças são aplicadas e salvas a cada escolha.',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _PreferenceSection<T> extends StatelessWidget {
  const _PreferenceSection({
    required this.title,
    required this.description,
    required this.icon,
    required this.options,
    required this.selected,
    required this.useRows,
    required this.onChanged,
  });

  final String title;
  final String description;
  final IconData icon;
  final Map<T, String> options;
  final T selected;
  final bool useRows;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final choices = [
      for (final option in options.entries)
        _PreferenceChoice(
          label: option.value,
          section: title,
          selected: option.key == selected,
          useRow: useRows,
          onTap: onChanged == null ? null : () => onChanged!(option.key),
        ),
    ];
    return _PreferencePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PreferenceBadge(icon),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: text.titleMedium),
                    ),
                    Text(description, style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (useRows)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: choices,
            )
          else
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: choices,
            ),
        ],
      ),
    );
  }
}

class _PreferenceChoice extends StatelessWidget {
  const _PreferenceChoice({
    required this.label,
    required this.section,
    required this.selected,
    required this.useRow,
    required this.onTap,
  });

  final String label;
  final String section;
  final bool selected;
  final bool useRow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$section: $label',
      onTap: onTap,
      child: ExcludeSemantics(
        child: useRow
            ? OutlinedButton(
                onPressed: onTap,
                child: Row(
                  children: [
                    Icon(selected ? Icons.check_circle : Icons.circle_outlined),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(label)),
                  ],
                ),
              )
            : ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: onTap == null ? null : (_) => onTap!(),
                showCheckmark: true,
                checkmarkColor: scheme.primary,
                selectedColor: scheme.surfaceContainer,
                labelStyle: selected && onTap != null
                    ? TextStyle(color: scheme.onSurface)
                    : null,
                backgroundColor: scheme.surfaceContainerLow,
                shape: const StadiumBorder(),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: AppSpacing.xs,
                ),
                side: WidgetStateBorderSide.resolveWith((states) {
                  if (states.contains(WidgetState.focused)) {
                    return BorderSide(color: scheme.primary, width: 2);
                  }
                  return MediaQuery.highContrastOf(context)
                      ? BorderSide(color: scheme.outline)
                      : BorderSide.none;
                }),
              ),
      ),
    );
  }
}

class _PreferenceWriteStatus extends StatelessWidget {
  const _PreferenceWriteStatus({required this.viewModel});

  final SensoryPreferencesViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final error = viewModel.errorMessage;
    final progress = viewModel.statusMessage;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          label: error ?? progress ?? '',
          child: ExcludeSemantics(
            child: progress == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(progress, style: theme.textTheme.bodySmall),
                  ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _PreferencePanel(
              color: theme.colorScheme.errorContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ajuste aplicado, mas não salvo',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Tente novamente para manter sua escolha na próxima vez.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  NinhoButton(
                    label: 'Tentar salvar de novo',
                    variant: NinhoButtonVariant.secondary,
                    icon: Icons.refresh_rounded,
                    onPressed: viewModel.update,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
