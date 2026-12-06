import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_selection_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/sensory_preferences.dart';
import '../../../viewmodels/sensory_preferences_view_model.dart';

const double _contentMaxWidth = 480;

const String _headline = 'Como deixar o Ninho mais confortável para você?';
const String _saveLabel = 'Salvar preferências e continuar';
const String _laterLabel = 'Configurar isso mais tarde';

class _Choice<T> {
  const _Choice(this.value, this.label, this.description, this.icon);

  final T value;
  final String label;
  final String description;
  final IconData icon;
}

const List<_Choice<SoundMode>> _soundChoices = <_Choice<SoundMode>>[
  _Choice<SoundMode>(
    SoundMode.enabled,
    'Ativados',
    'Sons orgânicos bem atenuados.',
    Icons.volume_up_outlined,
  ),
  _Choice<SoundMode>(
    SoundMode.silent,
    'Desativados (Silencioso)',
    'Nenhum som emitido pelo aplicativo.',
    Icons.volume_off_outlined,
  ),
];

const List<_Choice<AnimationMode>> _animationChoices =
    <_Choice<AnimationMode>>[
  _Choice<AnimationMode>(
    AnimationMode.normal,
    'Normais',
    'Transições fluidas padrão.',
    Icons.air_outlined,
  ),
  _Choice<AnimationMode>(
    AnimationMode.reduced,
    'Reduzidas',
    'Apenas desvanecimento suave. Recomendado.',
    Icons.blur_on_outlined,
  ),
  _Choice<AnimationMode>(
    AnimationMode.disabled,
    'Desativadas (Estático)',
    'Troca direta de telas, sem deslizar.',
    Icons.stop_screen_share_outlined,
  ),
];

const List<_Choice<FeedbackMode>> _feedbackChoices =
    <_Choice<FeedbackMode>>[
  _Choice<FeedbackMode>(
    FeedbackMode.visualOnly,
    'Apenas Visual',
    'Mudanças visíveis e calmas, sem áudio.',
    Icons.visibility_outlined,
  ),
  _Choice<FeedbackMode>(
    FeedbackMode.visualAndSound,
    'Visual + Som delicado',
    'Feedback visual com som suave.',
    Icons.notifications_active_outlined,
  ),
];

const List<_Choice<ContrastMode>> _contrastChoices =
    <_Choice<ContrastMode>>[
  _Choice<ContrastMode>(
    ContrastMode.soft,
    'Tons Suaves (Padrão Calmo)',
    'Fundos suaves e sem clarões.',
    Icons.spa_outlined,
  ),
  _Choice<ContrastMode>(
    ContrastMode.high,
    'Alto Contraste',
    'Máxima legibilidade e separação de planos.',
    Icons.contrast_outlined,
  ),
];

const List<_Choice<TextSize>> _textSizeChoices = <_Choice<TextSize>>[
  _Choice<TextSize>(
    TextSize.normal,
    'Normal',
    'Tamanho padrão de leitura.',
    Icons.text_fields_outlined,
  ),
  _Choice<TextSize>(
    TextSize.large,
    'Grande',
    'Letras maiores para leitura confortável.',
    Icons.text_increase_outlined,
  ),
  _Choice<TextSize>(
    TextSize.veryLarge,
    'Muito grande',
    'Maior destaque para todas as letras.',
    Icons.text_format_outlined,
  ),
];

class SensoryPreferencesScreen extends StatefulWidget {
  const SensoryPreferencesScreen({super.key, required this.viewModel});

  final SensoryPreferencesViewModel viewModel;

  @override
  State<SensoryPreferencesScreen> createState() =>
      _SensoryPreferencesScreenState();
}

class _SensoryPreferencesScreenState extends State<SensoryPreferencesScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _continue() async {
    final origin = ModalRoute.of(context)?.settings.arguments;
    if (origin == ChildProfileSetupOrigin.profile) {
      Navigator.of(context).pop();
      return;
    }
    if (origin == ChildProfileSetupOrigin.guardianHome) {
      if (await Navigator.of(context).maybePop()) return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      origin == ChildProfileSetupOrigin.guardianOnboarding
          ? '/home-responsavel'
          : '/home',
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final preferences = viewModel.preferences;
    final textTheme = Theme.of(context).textTheme;
    final canContinue = !viewModel.isSaving;
    final fromProfile = ModalRoute.of(context)?.settings.arguments ==
        ChildProfileSetupOrigin.profile;
    final announcement = viewModel.errorMessage ?? viewModel.statusMessage ?? '';
    final isError = viewModel.errorMessage != null;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('Preferências sensoriais'),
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
                    child: Text(_headline, style: textTheme.headlineSmall),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Ajuste o ambiente visual e auditivo no seu próprio ritmo. '
                    'Você pode voltar e mudar quando quiser.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildCalmNote(textTheme),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSection(
                    title: 'Sons e efeitos sonoros',
                    subtitle: 'Efeitos suaves em ações e botões.',
                    icon: Icons.volume_up_outlined,
                    choices: _soundChoices,
                    selected: preferences.soundMode,
                    enabled: canContinue,
                    onChanged: (value) =>
                        viewModel.update(soundMode: value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSection(
                    title: 'Animações e movimento',
                    subtitle: 'Evita movimentos rápidos e transições bruscas.',
                    icon: Icons.air_outlined,
                    choices: _animationChoices,
                    selected: preferences.animationMode,
                    enabled: canContinue,
                    onChanged: (value) =>
                        viewModel.update(animationMode: value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSection(
                    title: 'Tipo de feedback',
                    subtitle: 'Como perceber a conclusão de etapas.',
                    icon: Icons.check_circle_outline,
                    choices: _feedbackChoices,
                    selected: preferences.feedbackMode,
                    enabled: canContinue,
                    onChanged: (value) =>
                        viewModel.update(feedbackMode: value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSection(
                    title: 'Contraste e interface',
                    subtitle: 'Modo de exibição para conforto ocular.',
                    icon: Icons.visibility_outlined,
                    choices: _contrastChoices,
                    selected: preferences.contrastMode,
                    enabled: canContinue,
                    onChanged: (value) =>
                        viewModel.update(contrastMode: value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSection(
                    title: 'Tamanho do texto',
                    subtitle: 'Escolha uma leitura confortável.',
                    icon: Icons.text_fields_outlined,
                    choices: _textSizeChoices,
                    selected: preferences.textSize,
                    enabled: canContinue,
                    onChanged: (value) => viewModel.update(textSize: value),
                  ),
                  // One persistent node: screen readers announce label
                  // changes more reliably than nodes added and removed.
                  Semantics(
                    liveRegion: true,
                    label: announcement,
                    child: ExcludeSemantics(
                      child: announcement.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.md,
                              ),
                              child: isError
                                  ? _buildError(announcement, textTheme)
                                  : Text(
                                      announcement,
                                      style: textTheme.bodySmall,
                                    ),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  NinhoButton(
                    label: fromProfile ? 'Concluir' : _saveLabel,
                    icon: Icons.check,
                    onPressed: canContinue ? _continue : null,
                  ),
                  if (!fromProfile) ...[
                    const SizedBox(height: AppSpacing.sm),
                    NinhoButton(
                      label: _laterLabel,
                      variant: NinhoButtonVariant.ghost,
                      onPressed: canContinue ? _continue : null,
                    ),
                  ],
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
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Espaço seguro e adaptável',
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Você pode mudar tudo depois. Cada escolha é aplicada '
                  'e salva automaticamente.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection<T>({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<_Choice<T>> choices,
    required T selected,
    required bool enabled,
    required ValueChanged<T> onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: textTheme.titleMedium),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final choice in choices)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: NinhoSelectionCard(
              label: choice.label,
              subtitle: choice.description,
              icon: choice.icon,
              selected: selected == choice.value,
              enabled: enabled,
              exclusive: true,
              onTap: () => onChanged(choice.value),
            ),
          ),
      ],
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
