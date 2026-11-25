import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';
import '../../../viewmodels/child_profile_setup_view_model.dart';

const double _contentMaxWidth = 480;

class _AvatarOption {
  const _AvatarOption(this.avatar, this.icon);

  final ChildAvatar avatar;
  final IconData icon;
}

const List<_AvatarOption> _avatars = <_AvatarOption>[
  _AvatarOption(ChildAvatar.lion, Icons.pets_outlined),
  _AvatarOption(ChildAvatar.child, Icons.child_care_outlined),
  _AvatarOption(ChildAvatar.headphones, Icons.headphones_outlined),
  _AvatarOption(ChildAvatar.bird, Icons.flutter_dash_outlined),
  _AvatarOption(ChildAvatar.star, Icons.star_border),
];

class _FavoriteOption {
  const _FavoriteOption(this.activity, this.icon);

  final FavoriteActivity activity;
  final IconData icon;
}

const List<_FavoriteOption> _favorites = <_FavoriteOption>[
  _FavoriteOption(FavoriteActivity.matchingPairs, Icons.grid_on_outlined),
  _FavoriteOption(FavoriteActivity.findObject, Icons.search_outlined),
  _FavoriteOption(FavoriteActivity.feelings, Icons.mood_outlined),
  _FavoriteOption(FavoriteActivity.sequence, Icons.view_quilt_outlined),
  _FavoriteOption(
    FavoriteActivity.morningRoutine,
    Icons.schedule_outlined,
  ),
];

class ChildProfileSetupScreen extends StatefulWidget {
  const ChildProfileSetupScreen({super.key, required this.viewModel});

  final ChildProfileSetupViewModel viewModel;

  @override
  State<ChildProfileSetupScreen> createState() =>
      _ChildProfileSetupScreenState();
}

class _ChildProfileSetupScreenState extends State<ChildProfileSetupScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    setState(() {});
    if (_navigated || !widget.viewModel.isSuccess) return;
    _navigated = true;
    Navigator.of(context).pushReplacementNamed('/preferencias-sensoriais');
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Perfil da criança'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Vamos conhecer quem vai usar o Ninho',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Personalizaremos atividades, jogos e rotinas conforme o que a criança mais gosta. Você pode deixar detalhes para depois e não pedimos informações médicas.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildCalmNote(textTheme),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSectionTitle('Amigo do perfil'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Escolha uma ilustração carinhosa. Opcional.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final option in _avatars)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 146),
                          child: _buildSelectionCard(
                            label: option.avatar.label,
                            icon: option.icon,
                            selected: viewModel.avatar == option.avatar,
                            enabled: viewModel.canSubmit,
                            exclusive: true,
                            onTap: () =>
                                viewModel.selectAvatar(option.avatar),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  NinhoTextField(
                    label: 'Nome ou apelido da criança',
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
                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionTitle('Faixa etária aproximada'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Opcional. Ajuda a adaptar o tamanho das letras e o ritmo das brincadeiras.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final ageRange in ChildAgeRange.values)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 146),
                          child: _buildSelectionCard(
                            label: ageRange.label,
                            icon: Icons.cake_outlined,
                            selected: viewModel.ageRange == ageRange,
                            enabled: viewModel.canSubmit,
                            exclusive: true,
                            onTap: () => viewModel.selectAgeRange(ageRange),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSectionTitle('O que ela mais gosta de fazer?'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Selecione quantos tópicos desejar. Opcional.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final option in _favorites) ...[
                    _buildSelectionCard(
                      label: option.activity.label,
                      icon: option.icon,
                      selected: viewModel.favoriteActivities
                          .contains(option.activity),
                      enabled: viewModel.canSubmit,
                      onTap: () => viewModel.toggleFavorite(option.activity),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (viewModel.statusMessage != null)
                    Semantics(
                      liveRegion: true,
                      label: viewModel.statusMessage,
                      child: ExcludeSemantics(
                        child: Text(
                          viewModel.statusMessage!,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ),
                  if (viewModel.errorMessage != null)
                    Semantics(
                      liveRegion: true,
                      label: viewModel.errorMessage,
                      child: ExcludeSemantics(
                        child: _buildError(viewModel.errorMessage!, textTheme),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  NinhoButton(
                    label: 'Concluir e entrar no Ninho',
                    onPressed: viewModel.canSubmit ? viewModel.save : null,
                    isLoading:
                        viewModel.isLoadingFor(ChildProfileSetupAction.save),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  NinhoButton(
                    label: 'Configurar isso mais tarde',
                    variant: NinhoButtonVariant.ghost,
                    onPressed: viewModel.canSubmit
                        ? viewModel.configureLater
                        : null,
                    isLoading: viewModel.isLoadingFor(
                      ChildProfileSetupAction.configureLater,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalmNote(TextTheme textTheme) {
    return NinhoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.favorite_border,
            color: AppColors.primaryContainer,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sem pressa e sem exigências',
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Você pode alterar ou completar qualquer detalhe depois nas configurações da família.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _buildSelectionCard({
    required String label,
    required IconData icon,
    required bool selected,
    required bool enabled,
    required VoidCallback onTap,
    bool exclusive = false,
  }) {
    final action = enabled ? onTap : null;
    final color = selected ? AppColors.primaryContainer : AppColors.outline;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: exclusive,
      label: label,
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
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryContainer,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 20,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
