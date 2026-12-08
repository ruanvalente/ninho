import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';
import '../../../viewmodels/child_profile_setup_view_model.dart';
import '../profile/profile_components.dart';

class ChildProfileEditor extends StatelessWidget {
  const ChildProfileEditor({super.key, required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final pinAction = constraints.maxHeight >= 280 * scale;
            final action = _SaveProfile(viewModel: viewModel);
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: profilePagePadding,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.md,
                          children: [
                            Text(
                              'Atualize apenas o que precisar. As alterações ficam neste aparelho.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            _ChildIdentity(viewModel: viewModel),
                            _AvatarOptions(viewModel: viewModel),
                            _FavoriteOptions(viewModel: viewModel),
                            if (!pinAction) action,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (pinAction)
                  Align(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 524),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          22,
                          AppSpacing.xs,
                          22,
                          AppSpacing.sm,
                        ),
                        child: action,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChildIdentity extends StatelessWidget {
  const _ChildIdentity({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _EditorSection(
    title: 'Sobre a criança',
    children: [
      NinhoTextField(
        label: 'Nome ou apelido da criança',
        controller: viewModel.nameController,
        hintText: 'Como prefere ser chamada?',
        errorText: viewModel.nameError,
        enabled: viewModel.canSubmit,
        keyboardType: TextInputType.name,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          if (viewModel.canSubmit) viewModel.save();
        },
      ),
      const ProfileHeading('Faixa etária aproximada'),
      const Text('Opcional. Não precisa informar a data de nascimento.'),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final range in ChildAgeRange.values)
            ChoiceChip(
              label: Text(range.label),
              selected: viewModel.ageRange == range,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: viewModel.canSubmit
                  ? (_) => viewModel.selectAgeRange(range)
                  : null,
            ),
        ],
      ),
    ],
  );
}

class _AvatarOptions extends StatelessWidget {
  const _AvatarOptions({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _EditorSection(
    title: 'Amigo do perfil',
    children: [
      const Text('Escolha uma ilustração. Opcional.'),
      Wrap(
        spacing: AppSpacing.sm - AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final avatar in ChildAvatar.values)
            _AvatarChoice(
              avatar: avatar,
              selected: viewModel.avatar == avatar,
              onPressed: viewModel.canSubmit
                  ? () => viewModel.selectAvatar(avatar)
                  : null,
            ),
        ],
      ),
    ],
  );
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.avatar,
    required this.selected,
    this.onPressed,
  });

  final ChildAvatar avatar;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highContrast = MediaQuery.highContrastOf(context);
    final icon = Icon(profileAvatarIcon(avatar), size: 21);
    return Semantics(
      container: true,
      button: true,
      label: avatar.label,
      enabled: onPressed != null,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: IconButton(
          tooltip: avatar.label,
          isSelected: selected,
          onPressed: onPressed,
          style:
              IconButton.styleFrom(
                foregroundColor: colors.primary,
                backgroundColor: colors.surfaceContainerLow,
                minimumSize: const Size.square(AppSizes.minimumTouchTarget),
              ).copyWith(
                side: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.focused)) {
                    return BorderSide(color: colors.primary, width: 2);
                  }
                  return highContrast
                      ? BorderSide(color: colors.outline, width: 2)
                      : BorderSide.none;
                }),
              ),
          icon: icon,
          selectedIcon: Badge(
            backgroundColor: colors.primary,
            label: Icon(Icons.check, size: 10, color: colors.onPrimary),
            child: icon,
          ),
        ),
      ),
    );
  }
}

class _FavoriteOptions extends StatelessWidget {
  const _FavoriteOptions({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) => _EditorSection(
    title: 'Atividades favoritas',
    children: [
      const Text('Selecione quantas quiser. Opcional.'),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final activity in FavoriteActivity.values)
            FilterChip(
              label: Text(activity.label),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selected: viewModel.favoriteActivities.contains(activity),
              onSelected: viewModel.canSubmit
                  ? (_) => viewModel.toggleFavorite(activity)
                  : null,
            ),
        ],
      ),
    ],
  );
}

class _EditorSection extends StatelessWidget {
  const _EditorSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ProfilePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [ProfileHeading(title), ...children],
    ),
  );
}

class _SaveProfile extends StatelessWidget {
  const _SaveProfile({required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loading = viewModel.isLoadingFor(ChildProfileSetupAction.save);
    final error = viewModel.errorMessage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        NinhoButton(
          label: 'Salvar perfil',
          onPressed: viewModel.canSubmit ? viewModel.save : null,
          isLoading: loading,
        ),
      ],
    );
  }
}
