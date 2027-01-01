import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';
import '../../../viewmodels/child_profile_view_model.dart';
import 'profile_components.dart';

class ChildProfileScreen extends StatelessWidget {
  const ChildProfileScreen({super.key, required this.viewModel});

  final ChildProfileViewModel viewModel;

  Future<void> _openForm(BuildContext context, {ChildProfile? profile}) async {
    await Navigator.of(context).pushNamed<bool>(
      profile == null ? '/child-profile-setup' : '/editar-perfil-crianca',
      arguments: profile ?? ChildProfileSetupOrigin.profile,
    );
    if (context.mounted) await viewModel.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Perfil da criança')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: profilePagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListenableBuilder(
              listenable: viewModel,
              builder: (context, _) => _buildProfile(context),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildProfile(BuildContext context) {
    return switch (viewModel.status) {
      ChildProfileStatus.loading => ProfilePanel(
        child: Semantics(
          liveRegion: true,
          child: const Text('Carregando perfil…'),
        ),
      ),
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

  Widget _buildNotice(String message, NinhoButton action) => ProfilePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Semantics(liveRegion: true, child: Text(message)),
        action,
      ],
    ),
  );

  Widget _buildDetails(BuildContext context, ChildProfile profile) {
    final theme = Theme.of(context);
    final details = [
      if (profile.ageRange case final range?) range.label,
      if (profile.avatar case final avatar?) avatar.label,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ProfileBanner(
          icon: profile.avatar == null
              ? Icons.child_care_outlined
              : profileAvatarIcon(profile.avatar!),
          title: profile.name,
          details: details.isEmpty
              ? null
              : Text(details.join(' · '), style: theme.textTheme.bodySmall),
        ),
        if (profile.favoriteActivities.isNotEmpty)
          ProfilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                const ProfileHeading('Atividades favoritas'),
                for (final activity in profile.favoriteActivities)
                  Row(
                    spacing: AppSpacing.sm,
                    children: [
                      ExcludeSemantics(
                        child: CircleAvatar(
                          radius: 17,
                          foregroundColor: theme.colorScheme.primary,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerLow,
                          child: Icon(profileFavoriteIcon(activity), size: 19),
                        ),
                      ),
                      Expanded(child: Text(activity.label)),
                    ],
                  ),
              ],
            ),
          ),
        NinhoButton(
          label: 'Editar perfil',
          icon: Icons.edit_outlined,
          onPressed: () => _openForm(context, profile: profile),
        ),
      ],
    );
  }
}
