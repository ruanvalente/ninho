import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';
import '../../../viewmodels/child_profile_view_model.dart';

class ChildProfileScreen extends StatelessWidget {
  const ChildProfileScreen({super.key, required this.viewModel});

  final ChildProfileViewModel viewModel;

  Future<void> _openForm(BuildContext context, {ChildProfile? profile}) async {
    final saved = await Navigator.of(context).pushNamed<bool>(
      profile == null ? '/child-profile-setup' : '/editar-perfil-crianca',
      arguments: profile ?? ChildProfileSetupOrigin.profile,
    );
    if (context.mounted && saved == true) await viewModel.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Perfil da criança')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: NinhoCard(
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) => _buildProfile(context),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildProfile(BuildContext context) {
    return switch (viewModel.status) {
      ChildProfileStatus.loading => const Text('Carregando perfil…'),
      ChildProfileStatus.failure => _buildNotice(
        'Não foi possível carregar o perfil agora.',
        NinhoButton(label: 'Tentar novamente', onPressed: viewModel.load),
      ),
      ChildProfileStatus.empty => _buildNotice(
        'O perfil da criança ainda não está configurado.',
        NinhoButton(
          label: 'Completar perfil',
          onPressed: () => _openForm(context),
        ),
      ),
      ChildProfileStatus.ready => _buildDetails(context, viewModel.profile!),
    };
  }

  Widget _buildNotice(String message, NinhoButton action) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(message),
      const SizedBox(height: AppSpacing.md),
      action,
    ],
  );

  Widget _buildDetails(BuildContext context, ChildProfile profile) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(profile.name, style: textTheme.titleLarge),
        if (profile.ageRange case final range?) Text(range.label),
        if (profile.avatar case final avatar?) Text('Avatar: ${avatar.label}'),
        if (profile.favoriteActivities.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Atividades favoritas', style: textTheme.titleMedium),
          for (final activity in profile.favoriteActivities)
            Text(activity.label),
        ],
        const SizedBox(height: AppSpacing.lg),
        NinhoButton(
          label: 'Editar perfil',
          variant: NinhoButtonVariant.secondary,
          onPressed: () => _openForm(context, profile: profile),
        ),
      ],
    );
  }
}
