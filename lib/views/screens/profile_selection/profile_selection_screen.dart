import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/usage_profile.dart';
import '../../../viewmodels/profile_selection_view_model.dart';

const double _contentMaxWidth = 480;
const String _title = 'Como você vai usar o Ninho?';

class _ProfileOption {
  const _ProfileOption({
    required this.profile,
    required this.title,
    required this.description,
    required this.icon,
  });

  final UsageProfile profile;
  final String title;
  final String description;
  final IconData icon;

  String semanticLabel(bool available) {
    final label = StringBuffer(title)
      ..write('. ')
      ..write(description);
    if (!available) label.write(' Em breve.');
    return label.toString();
  }
}

const List<_ProfileOption> _options = <_ProfileOption>[
  _ProfileOption(
    profile: UsageProfile.child,
    title: 'Criança/adolescente',
    description: 'Jogar e ver minha rotina.',
    icon: Icons.auto_stories_outlined,
  ),
  _ProfileOption(
    profile: UsageProfile.guardian,
    title: 'Responsável',
    description: 'Configurar e acompanhar as atividades da criança.',
    icon: Icons.family_restroom_outlined,
  ),
  _ProfileOption(
    profile: UsageProfile.professional,
    title: 'Profissional',
    description: 'Ferramentas para profissionais.',
    icon: Icons.work_outline,
  ),
];

class ProfileSelectionScreen extends StatefulWidget {
  const ProfileSelectionScreen({super.key, required this.viewModel});

  final ProfileSelectionViewModel viewModel;

  @override
  State<ProfileSelectionScreen> createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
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
    final selected = widget.viewModel.selectedProfile;
    if (!mounted || _navigated || selected == null) return;
    _navigated = true;
    unawaited(
      Navigator.of(context).pushReplacementNamed(
        '/child-profile-setup',
        arguments: selected == UsageProfile.guardian
            ? ChildProfileSetupOrigin.guardianOnboarding
            : ChildProfileSetupOrigin.onboarding,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight > 2 * AppSpacing.lg
                ? constraints.maxHeight - 2 * AppSpacing.lg
                : 0.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: availableHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _contentMaxWidth,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            _title,
                            style: textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Escolha a opção que combina com você.',
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        for (final option in _options)
                          _buildOption(option, textTheme),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOption(_ProfileOption option, TextTheme textTheme) {
    final available = option.profile.isAvailableInMvp;
    final VoidCallback? onTap = available
        ? () => widget.viewModel.select(option.profile)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        button: available,
        enabled: available,
        label: option.semanticLabel(available),
        onTap: onTap,
        child: ExcludeSemantics(
          child: NinhoCard(
            onTap: onTap,
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    option.icon,
                    size: 32,
                    color: available
                        ? AppColors.primaryContainer
                        : AppColors.outline,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.title, style: textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(option.description, style: textTheme.bodySmall),
                      if (!available) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Em breve',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
