import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/routine.dart';
import '../../../viewmodels/routine_editor_view_model.dart';
import '../../widgets/v2_journey_layout.dart';

const double _contentMaxWidth = 640;

class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({super.key, required this.viewModel});

  final RoutineEditorViewModel viewModel;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  final _aboutKey = GlobalKey();
  final _stepsKey = GlobalKey();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final Map<String, TextEditingController> _stepControllers =
      <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    for (final controller in _stepControllers.values) {
      controller.dispose();
    }
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    _syncControllers();
    if (mounted) setState(() {});
  }

  void _syncControllers() {
    final viewModel = widget.viewModel;
    if (_nameController.text != viewModel.name) {
      _nameController.text = viewModel.name;
    }
    if (_descriptionController.text != viewModel.description) {
      _descriptionController.text = viewModel.description;
    }

    final stepIds = viewModel.steps.map((step) => step.id).toSet();
    for (final entry in _stepControllers.entries.toList()) {
      if (!stepIds.contains(entry.key)) {
        _stepControllers.remove(entry.key);
        entry.value.dispose();
      }
    }
    for (final step in viewModel.steps) {
      final controller = _controllerFor(step.id, step.title);
      if (controller.text != step.title) controller.text = step.title;
    }
  }

  TextEditingController _controllerFor(String id, String title) =>
      _stepControllers.putIfAbsent(
        id,
        () => TextEditingController(text: title),
      );

  Future<void> _save() async {
    final saved = await widget.viewModel.save();
    if (!mounted) return;
    if (saved) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop(true);
      return;
    }
    final viewModel = widget.viewModel;
    final target = viewModel.nameError != null
        ? _aboutKey
        : viewModel.stepsError != null ? _stepsKey : null;
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = target.currentContext;
      if (mounted && field != null) Scrollable.ensureVisible(field);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = widget.viewModel.isNew ? 'Criar rotina' : 'Editar rotina';

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
        titleTextStyle: theme.textTheme.titleMedium,
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: IconButton.filledTonal(
                    tooltip: 'Voltar',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              )
            : null,
        title: Semantics(header: true, child: Text(title)),
      ),
      body: SafeArea(child: _buildBody(theme)),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final viewModel = widget.viewModel;

    switch (viewModel.status) {
      case RoutineEditorStatus.loading:
        return _buildLoading(theme);
      case RoutineEditorStatus.failure:
        return _buildCenteredState(theme: theme, onAction: viewModel.load);
      case RoutineEditorStatus.idle:
      case RoutineEditorStatus.saving:
      case RoutineEditorStatus.success:
      case RoutineEditorStatus.saveFailure:
        return _buildForm(viewModel, theme);
    }
  }

  Widget _buildForm(RoutineEditorViewModel viewModel, ThemeData theme) {
    final steps = viewModel.steps;
    return InputDecorationTheme(
      data: theme.inputDecorationTheme.copyWith(
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      child: V2JourneyLayout(
        maxWidth: _contentMaxWidth,
        actions: _buildSaveAction(viewModel, theme),
        children: [
          _buildAbout(viewModel, theme),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            key: _stepsKey,
            header: true,
            child: Text('Etapas', style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 4),
          Text('Organize na ordem em que quer fazer.', style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          for (var index = 0; index < steps.length; index++) ...[
            _buildStepEditor(steps[index], index, steps.length),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (viewModel.stepsError case final message?) ...[
            _errorMessage(message, theme),
            const SizedBox(height: AppSpacing.sm),
          ],
          V2JourneyActions(
            children: [
              NinhoButton(
                label: 'Adicionar etapa',
                variant: NinhoButtonVariant.secondary,
                icon: Icons.add_rounded,
                onPressed: viewModel.addStep,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(RoutineEditorViewModel viewModel, ThemeData theme) =>
      V2JourneyPanel(
        key: _aboutKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text('Sobre a rotina', style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 4),
            Text(
              'Dê um nome que ajude a reconhecer o seu plano.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            NinhoTextField(
              key: const Key('routine-name'),
              label: 'Nome da rotina',
              hintText: 'Ex.: Rotina da manhã',
              controller: _nameController,
              errorText: viewModel.nameError,
              onChanged: viewModel.updateName,
            ),
            const SizedBox(height: AppSpacing.sm),
            NinhoTextField(
              key: const Key('routine-description'),
              label: 'Descrição (opcional)',
              hintText: 'Se quiser, acrescente um detalhe',
              controller: _descriptionController,
              onChanged: viewModel.updateDescription,
            ),
          ],
        ),
      );

  Widget _buildSaveAction(RoutineEditorViewModel viewModel, ThemeData theme) =>
      V2JourneyActions(
        children: [
          if (viewModel.errorMessage case final message?) ...[
            _errorMessage(message, theme),
            const SizedBox(height: AppSpacing.xs),
          ],
          NinhoButton(
            label: 'Salvar rotina',
            icon: Icons.save_outlined,
            isLoading: viewModel.isSaving,
            onPressed: _save,
          ),
        ],
      );

  Widget _errorMessage(String message, ThemeData theme) => Semantics(
    liveRegion: true,
    child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
  );

  Widget _buildStepEditor(RoutineStep step, int index, int total) {
    final viewModel = widget.viewModel;
    final name = step.title.trim().isEmpty ? 'etapa ${index + 1}' : step.title;
    return V2JourneyPanel(
      key: ValueKey('routine-step-panel-${step.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NinhoTextField(
            key: ValueKey<String>('step-${step.id}'),
            label: 'Etapa ${index + 1}',
            hintText: 'Ex.: Tomar café da manhã',
            controller: _controllerFor(step.id, step.title),
            onChanged: (value) => viewModel.updateStepTitle(step.id, value),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              IconButton.filledTonal(
                tooltip: 'Mover $name para cima',
                icon: const Icon(Icons.arrow_upward_rounded),
                onPressed: index > 0 ? () => viewModel.moveStep(step.id, up: true) : null,
              ),
              IconButton.filledTonal(
                tooltip: 'Mover $name para baixo',
                icon: const Icon(Icons.arrow_downward_rounded),
                onPressed: index < total - 1 ? () => viewModel.moveStep(step.id, up: false) : null,
              ),
              IconButton.filledTonal(
                tooltip: 'Remover $name',
                icon: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error),
                onPressed: () => viewModel.removeStep(step.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCenteredState({
    required ThemeData theme,
    required VoidCallback onAction,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: NinhoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 36,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(
                    'Não foi possível carregar agora',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.viewModel.errorMessage ?? 'Tente novamente em instantes.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: NinhoButton(label: 'Tentar novamente', onPressed: onAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(ThemeData theme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando rotina',
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (keepStill)
                Icon(
                  Icons.hourglass_top_outlined,
                  size: 36,
                  color: theme.colorScheme.primary,
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Preparando a rotina...',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
