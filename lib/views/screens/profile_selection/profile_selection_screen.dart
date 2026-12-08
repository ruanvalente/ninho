import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/usage_profile.dart';
import '../child_profile_setup/profile_journey_intro.dart';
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
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight = (constraints.maxHeight - 2 * AppSpacing.md).clamp(
              0.0,
              double.infinity,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Align(
                  alignment: constraints.maxHeight >= 1050
                      ? Alignment.center
                      : Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _contentMaxWidth,
                    ),
                    child: Column(
                      key: const ValueKey('profile-selection-content'),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [
                        const ProfileJourneyIntro(
                          icon: Icons.groups_2_outlined,
                          title: _title,
                          description: 'Escolha a opção que combina com você.',
                        ),
                        for (final option in _options)
                          _ProfileOptionCard(
                            option: option,
                            onTap: option.profile.isAvailableInMvp
                                ? () => widget.viewModel.select(option.profile)
                                : null,
                          ),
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
}

class _ProfileOptionCard extends StatelessWidget {
  const _ProfileOptionCard({required this.option, required this.onTap});

  final _ProfileOption option;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final available = onTap != null;
    final highContrast = MediaQuery.highContrastOf(context);
    final tile = ProfileJourneyIcon(
      icon: option.icon,
      color: available ? colors.primary : colors.onSurfaceVariant,
    );
    final arrow = ExcludeSemantics(
      child: Icon(Icons.arrow_forward_rounded, color: colors.primary, size: 20),
    );

    return Semantics(
      button: available,
      enabled: available,
      label: option.semanticLabel(available),
      onTap: onTap,
      child: ExcludeSemantics(
        child: CardTheme(
          data: CardTheme.of(context).copyWith(
            color: available
                ? colors.surfaceContainerLowest
                : colors.surfaceContainerLow,
          ),
          child: NinhoCard(
            key: ValueKey(option.profile),
            onTap: onTap,
            shape: highContrast
                ? null
                : const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppRadius.lg),
                    ),
                  ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 90),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 235 ||
                      MediaQuery.textScalerOf(context).scale(16) > 20;
                  final copy = _ProfileOptionCopy(option, stacked: stacked);
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.xs,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [tile, if (available) arrow],
                        ),
                        copy,
                      ],
                    );
                  }
                  return Row(
                    spacing: AppSpacing.sm,
                    children: [
                      tile,
                      Expanded(child: copy),
                      if (available) arrow,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileOptionCopy extends StatelessWidget {
  const _ProfileOptionCopy(this.option, {required this.stacked});

  final _ProfileOption option;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = stacked
        ? option.title.replaceFirst('/', '/\u200b')
        : option.title;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(title, style: text.labelLarge),
        Text(option.description, style: text.bodySmall),
        if (!option.profile.isAvailableInMvp)
          Text('Em breve', style: text.labelMedium),
      ],
    );
  }
}
