import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/child_profile.dart';
import '../../../viewmodels/child_profile_setup_view_model.dart';
import '../profile/profile_components.dart';
import 'child_profile_editor.dart';
import 'profile_journey_intro.dart';

part 'child_profile_setup_components.dart';

const double _contentMaxWidth = 480;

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
    final origin = ModalRoute.of(context)?.settings.arguments;
    if (widget.viewModel.isEditing ||
        origin == ChildProfileSetupOrigin.profile) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(context)
        .pushReplacementNamed('/preferencias-sensoriais', arguments: origin);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    if (viewModel.isEditing) return ChildProfileEditor(viewModel: viewModel);
    final fromProfile =
        ModalRoute.of(context)?.settings.arguments ==
        ChildProfileSetupOrigin.profile;
    final colors = Theme.of(context).colorScheme;
    final enlargedText = MediaQuery.textScalerOf(context).scale(16) > 20;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        title: Semantics(
          label: 'Perfil da criança',
          child: ExcludeSemantics(
            child: Text(enlargedText ? 'Perfil' : 'Perfil da criança'),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            22,
            AppSpacing.md,
            22,
            AppSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  const ProfileJourneyIntro(
                    icon: Icons.person_outline_rounded,
                    title: 'Vamos conhecer quem vai usar o Ninho',
                    description: 'Personalizaremos atividades, jogos e rotinas conforme o que a criança mais gosta. Você pode deixar detalhes para depois e não pedimos informações médicas.',
                  ),
                  _SetupName(viewModel: viewModel, enlargedText: enlargedText),
                  _SetupAvatars(viewModel: viewModel),
                  _SetupAge(viewModel: viewModel),
                  _SetupFavorites(viewModel: viewModel),
                  const _SetupSection(
                    title: 'Sem pressa e sem exigências',
                    description: 'Você pode alterar ou completar qualquer detalhe depois nas configurações da família.',
                    icon: Icons.favorite_border,
                  ),
                  _SetupActions(
                    viewModel: viewModel,
                    fromProfile: fromProfile,
                    enlargedText: enlargedText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
