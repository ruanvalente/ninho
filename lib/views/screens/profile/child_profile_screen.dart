import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, required this.loadProfile});

  final Future<ChildProfile?> Function() loadProfile;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  late Future<ChildProfile?> _profile = widget.loadProfile();

  void _reload() {
    final profile = widget.loadProfile();
    setState(() {
      _profile = profile;
    });
  }

  Future<void> _completeProfile() async {
    final saved = await Navigator.of(context).pushNamed<bool>(
      '/child-profile-setup',
      arguments: ChildProfileSetupOrigin.profile,
    );
    if (mounted && saved == true) _reload();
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
              child: FutureBuilder<ChildProfile?>(
                future: _profile,
                builder: _buildProfile,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildProfile(
    BuildContext context,
    AsyncSnapshot<ChildProfile?> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Text('Carregando perfil…');
    }
    final profile = snapshot.data;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (snapshot.hasError) ...[
          const Text('Não foi possível carregar o perfil agora.'),
          const SizedBox(height: AppSpacing.md),
          NinhoButton(label: 'Tentar novamente', onPressed: _reload),
        ] else if (profile == null || !profile.isConfigured) ...[
          const Text('O perfil da criança ainda não está configurado.'),
          const SizedBox(height: AppSpacing.md),
          NinhoButton(label: 'Completar perfil', onPressed: _completeProfile),
        ] else ...[
          Text(profile.name, style: textTheme.titleLarge),
          if (profile.ageRange case final range?) Text(range.label),
          if (profile.avatar case final avatar?) Text('Avatar: ${avatar.label}'),
          if (profile.favoriteActivities.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Atividades favoritas', style: textTheme.titleMedium),
            for (final activity in profile.favoriteActivities)
              Text(activity.label),
          ],
        ],
      ],
    );
  }
}
