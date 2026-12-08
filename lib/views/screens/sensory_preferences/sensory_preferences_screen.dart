import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/sensory_preferences.dart';
import '../../../viewmodels/sensory_preferences_view_model.dart';

part 'sensory_preferences_components.dart';

const double _contentMaxWidth = 480;
const String _saveLabel = 'Salvar preferências e continuar';
const String _laterLabel = 'Configurar isso mais tarde';

enum _PreferenceGroup { sound, movement, feedback, contrast, text }

class SensoryPreferencesScreen extends StatefulWidget {
  const SensoryPreferencesScreen({super.key, required this.viewModel});

  final SensoryPreferencesViewModel viewModel;

  @override
  State<SensoryPreferencesScreen> createState() =>
      _SensoryPreferencesScreenState();
}

class _SensoryPreferencesScreenState extends State<SensoryPreferencesScreen> {
  _PreferenceGroup _lastEdited = _PreferenceGroup.sound;

  Future<void> _continue(ChildProfileSetupOrigin? origin) async {
    final navigator = Navigator.of(context);
    if (origin == ChildProfileSetupOrigin.profile) {
      navigator.pop();
      return;
    }
    if (origin == ChildProfileSetupOrigin.guardianHome &&
        await navigator.maybePop()) {
      return;
    }
    if (!mounted) return;
    navigator.pushReplacementNamed(
      origin == ChildProfileSetupOrigin.guardianOnboarding
          ? '/home-responsavel'
          : '/home',
    );
  }

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final origin = arguments is ChildProfileSetupOrigin ? arguments : null;
    final color = Theme.of(context).colorScheme;
    final expandedText = MediaQuery.textScalerOf(context).scale(16) > 20;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: color.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        title: Text(expandedText ? 'Preferências' : 'Preferências sensoriais'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) => _buildContent(
              context,
              origin: origin,
              pinned:
                  origin == ChildProfileSetupOrigin.profile &&
                  constraints.maxHeight >= 540 &&
                  !expandedText,
              useRows: expandedText || constraints.maxWidth < 360,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required ChildProfileSetupOrigin? origin,
    required bool pinned,
    required bool useRows,
  }) {
    final viewModel = widget.viewModel;
    final fromProfile = origin == ChildProfileSetupOrigin.profile;
    final failed = viewModel.errorMessage != null;
    final finish = NinhoButton(
      label: fromProfile ? 'Concluir' : _saveLabel,
      icon: Icons.check,
      onPressed: viewModel.isSaving || failed ? null : () => _continue(origin),
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _PreferencesIntro(),
                    if (!failed || _lastEdited != _PreferenceGroup.sound) ...[
                      const SizedBox(height: AppSpacing.md),
                      const _AutosaveNote(),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    ..._groups(useRows: useRows),
                    if (!pinned) finish,
                    if (!fromProfile) ...[
                      const SizedBox(height: AppSpacing.sm),
                      NinhoButton(
                        label: _laterLabel,
                        variant: NinhoButtonVariant.ghost,
                        onPressed: viewModel.isSaving
                            ? null
                            : () => _continue(origin),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (pinned)
          ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                  child: SizedBox(width: double.infinity, child: finish),
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _groups({required bool useRows}) {
    final viewModel = widget.viewModel;
    final preferences = viewModel.preferences;

    Widget group<T>({
      required _PreferenceGroup id,
      required String title,
      required String description,
      required IconData icon,
      required Map<T, String> options,
      required T selected,
      required ValueChanged<T> onChanged,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (id == _lastEdited) _PreferenceWriteStatus(viewModel: viewModel),
            _PreferenceSection<T>(
              title: title,
              description: description,
              icon: icon,
              options: options,
              selected: selected,
              useRows: useRows,
              onChanged: viewModel.isSaving
                  ? null
                  : (value) {
                      _lastEdited = id;
                      onChanged(value);
                    },
            ),
          ],
        ),
      );
    }

    return [
      group(
        id: _PreferenceGroup.sound,
        title: 'Sons',
        description: 'Escolha se o Ninho pode emitir sons.',
        icon: Icons.volume_up_outlined,
        options: const {
          SoundMode.enabled: 'Ativados',
          SoundMode.silent: 'Silencioso',
        },
        selected: preferences.soundMode,
        onChanged: (value) => viewModel.update(soundMode: value),
      ),
      group(
        id: _PreferenceGroup.movement,
        title: 'Movimento',
        description: 'Prefira transições mais calmas ou estáticas.',
        icon: Icons.air_outlined,
        options: const {
          AnimationMode.normal: 'Normal',
          AnimationMode.reduced: 'Reduzido',
          AnimationMode.disabled: 'Desativado',
        },
        selected: preferences.animationMode,
        onChanged: (value) => viewModel.update(animationMode: value),
      ),
      group(
        id: _PreferenceGroup.feedback,
        title: 'Feedback',
        description: 'Como o Ninho indica que uma ação terminou.',
        icon: Icons.task_alt_outlined,
        options: const {
          FeedbackMode.visualOnly: 'Só visual',
          FeedbackMode.visualAndSound: 'Visual e som',
        },
        selected: preferences.feedbackMode,
        onChanged: (value) => viewModel.update(feedbackMode: value),
      ),
      group(
        id: _PreferenceGroup.contrast,
        title: 'Contraste',
        description: 'Deixe os textos e limites mais visíveis.',
        icon: Icons.contrast_outlined,
        options: const {
          ContrastMode.soft: 'Suave',
          ContrastMode.high: 'Alto contraste',
        },
        selected: preferences.contrastMode,
        onChanged: (value) => viewModel.update(contrastMode: value),
      ),
      group(
        id: _PreferenceGroup.text,
        title: 'Tamanho do texto',
        description: 'Adapte a leitura ao seu conforto.',
        icon: Icons.text_fields_outlined,
        options: const {
          TextSize.normal: 'Normal',
          TextSize.large: 'Grande',
          TextSize.veryLarge: 'Muito grande',
        },
        selected: preferences.textSize,
        onChanged: (value) => viewModel.update(textSize: value),
      ),
    ];
  }
}
