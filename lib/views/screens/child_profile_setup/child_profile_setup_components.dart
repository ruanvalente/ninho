part of 'child_profile_setup_screen.dart';

class _SetupSection extends StatelessWidget {
  const _SetupSection({
    required this.title,
    this.description,
    this.children = const [],
    this.icon,
  });

  final String title;
  final String? description;
  final List<Widget> children;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ProfilePanel(
      tinted: icon != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (icon case final symbol?)
            ExcludeSemantics(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icon(symbol, color: theme.colorScheme.primary),
              ),
            ),
          ProfileHeading(title),
          if (description case final text?)
            Text(text, style: theme.textTheme.bodySmall),
          ...children,
        ],
      ),
    );
  }
}

class _SetupName extends StatelessWidget {
  const _SetupName({required this.viewModel, required this.enlargedText});

  static const _label = 'Nome ou apelido da criança';

  final ChildProfileSetupViewModel viewModel;
  final bool enlargedText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SetupSection(
      title: 'Sobre a criança',
      children: [
        if (enlargedText) const Text(_label),
        Theme(
          data: theme.copyWith(
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              helperMaxLines: 4,
              errorMaxLines: 4,
            ),
          ),
          child: NinhoTextField(
            label: enlargedText ? 'Nome ou apelido' : _label,
            controller: viewModel.nameController,
            hintText: 'Como prefere ser chamada?',
            helperText: 'Usado nas saudações e pequenas conquistas.',
            errorText: viewModel.nameError,
            enabled: viewModel.canSubmit,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (viewModel.canSubmit) viewModel.save();
            },
          ),
        ),
      ],
    );
  }
}

class _SetupAvatars extends StatelessWidget {
  const _SetupAvatars({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _SetupSection(
    title: 'Amigo do perfil',
    description: 'Escolha uma ilustração carinhosa. Opcional.',
    children: [
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final avatar in ChildAvatar.values)
            _SetupChoice(
              label: avatar.label,
              icon: profileAvatarIcon(avatar),
              selected: avatar == viewModel.avatar,
              onTap: viewModel.canSubmit
                  ? () => viewModel.selectAvatar(avatar)
                  : null,
              exclusive: true,
            ),
        ],
      ),
    ],
  );
}

class _SetupAge extends StatelessWidget {
  const _SetupAge({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _SetupSection(
    title: 'Faixa etária aproximada',
    description: 'Opcional. Ajuda a adaptar o tamanho das letras e o ritmo das brincadeiras.',
    children: [
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final age in ChildAgeRange.values)
            _SetupChoice(
              label: age.label,
              selected: age == viewModel.ageRange,
              onTap: viewModel.canSubmit
                  ? () => viewModel.selectAgeRange(age)
                  : null,
              exclusive: true,
            ),
        ],
      ),
    ],
  );
}

class _SetupFavorites extends StatelessWidget {
  const _SetupFavorites({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _SetupSection(
    title: 'O que ela mais gosta de fazer?',
    description: 'Selecione quantos tópicos desejar. Opcional.',
    children: [
      for (final favorite in FavoriteActivity.values)
        _SetupChoice(
          label: favorite.label,
          icon: profileFavoriteIcon(favorite),
          selected: viewModel.favoriteActivities.contains(favorite),
          onTap: viewModel.canSubmit
              ? () => viewModel.toggleFavorite(favorite)
              : null,
        ),
    ],
  );
}

class _SetupChoice extends StatelessWidget {
  const _SetupChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.exclusive = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool exclusive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    final enabled = onTap != null;
    final ink = enabled ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      label: label,
      selected: selected,
      button: true,
      enabled: enabled,
      inMutuallyExclusiveGroup: exclusive,
      onTap: onTap,
      child: ExcludeSemantics(
        child: OutlinedButton(
          onPressed: onTap,
          style:
              OutlinedButton.styleFrom(
                backgroundColor: selected
                    ? colors.surfaceContainer
                    : colors.surfaceContainerLow,
                foregroundColor: colors.onSurface,
                minimumSize: const Size(0, AppSizes.minimumTouchTarget),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
              ).copyWith(
                side: WidgetStateBorderSide.resolveWith((states) {
                  if (states.contains(WidgetState.focused)) {
                    return BorderSide(color: ink, width: 3);
                  }
                  if (selected) return BorderSide(color: ink, width: 2);
                  return highContrast
                      ? BorderSide(color: colors.outline)
                      : BorderSide.none;
                }),
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (icon case final symbol?) Icon(symbol, size: 19, color: ink),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: enabled ? colors.onSurface : colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (selected) Icon(Icons.check_rounded, size: 18, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetupActions extends StatelessWidget {
  const _SetupActions({
    required this.viewModel,
    required this.fromProfile,
    required this.enlargedText,
  });

  final ChildProfileSetupViewModel viewModel;
  final bool fromProfile;
  final bool enlargedText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finishTheme = theme.filledButtonTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (viewModel.statusMessage case final status?)
          Semantics(
            liveRegion: true,
            label: status,
            child: ExcludeSemantics(
              child: Text(status, style: theme.textTheme.bodySmall),
            ),
          ),
        if (viewModel.errorMessage case final message?)
          Semantics(
            liveRegion: true,
            label: message,
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.error,
                    size: 20,
                  ),
                  Expanded(
                    child: Text(
                      message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        FilledButtonTheme(
          data: enlargedText
              ? FilledButtonThemeData(
                  style: finishTheme.style?.copyWith(
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                    shape: const WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                  ),
                )
              : finishTheme,
          child: NinhoButton(
            label: fromProfile ? 'Salvar perfil' : 'Concluir e entrar no Ninho',
            onPressed: viewModel.canSubmit ? viewModel.save : null,
            isLoading: viewModel.isLoadingFor(ChildProfileSetupAction.save),
          ),
        ),
        if (!fromProfile)
          NinhoButton(
            label: 'Configurar isso mais tarde',
            variant: NinhoButtonVariant.ghost,
            onPressed: viewModel.canSubmit ? viewModel.configureLater : null,
            isLoading: viewModel.isLoadingFor(
              ChildProfileSetupAction.configureLater,
            ),
          ),
      ],
    );
  }
}
