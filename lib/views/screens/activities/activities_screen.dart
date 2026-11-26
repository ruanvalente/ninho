import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/activities_view_model.dart';
import '../../widgets/activity_card.dart';

const double _contentMaxWidth = 720;

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key, required this.viewModel});

  final ActivitiesViewModel viewModel;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final TextEditingController _searchController = TextEditingController();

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
    _searchController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    if (_searchController.text != widget.viewModel.query) {
      _searchController.text = widget.viewModel.query;
    }
    setState(() {});
  }

  void _openActivity(Activity activity) {
    if (mounted) {
      Navigator.of(context).pushNamed('/atividade', arguments: activity.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Semantics(header: true, child: const Text('Ninho')),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);

    switch (viewModel.status) {
      case ActivitiesStatus.idle:
      case ActivitiesStatus.loading:
        return _buildLoading(theme.textTheme);
      case ActivitiesStatus.failure:
        return _buildScrollableState(
          _buildError(viewModel, theme),
          withFilters: false,
        );
      case ActivitiesStatus.success:
        return _buildScrollableState(
          viewModel.visibleActivities.isEmpty
              ? _buildEmpty(viewModel, theme)
              : _buildActivities(viewModel, theme),
        );
    }
  }

  Widget _buildScrollableState(Widget child, {bool withFilters = true}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeading(Theme.of(context).textTheme),
                  if (withFilters) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _buildSearch(),
                    const SizedBox(height: AppSpacing.md),
                    _buildFilters(),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight > AppSpacing.xl * 2
                          ? constraints.maxHeight - AppSpacing.xl * 3
                          : 0,
                    ),
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeading(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Atividades', style: textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Escolha algo tranquilo e divertido para fazer hoje.',
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildSearch() {
    final viewModel = widget.viewModel;

    return NinhoTextField(
      controller: _searchController,
      label: 'Buscar atividades',
      hintText: 'Busque por nome ou categoria',
      prefixIcon: const Icon(Icons.search_outlined),
      onChanged: viewModel.setQuery,
      suffixIcon: viewModel.query.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Limpar busca',
              onPressed: () {
                _searchController.clear();
                viewModel.setQuery('');
              },
            ),
    );
  }

  Widget _buildFilters() {
    final viewModel = widget.viewModel;
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Todas',
            selected: viewModel.selectedCategory == null,
            selectedColor: colors.secondaryContainer,
            onSelected: (_) => viewModel.setCategory(null),
          ),
          for (final category in ActivityCategory.values)
            _buildFilterChip(
              label: category.label,
              selected: viewModel.selectedCategory == category,
              selectedColor: colors.secondaryContainer,
              onSelected: (_) => viewModel.setCategory(category),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Color selectedColor,
    required ValueChanged<bool> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.actionHeight - 12),
        child: FilterChip(
          label: Text(label),
          selected: selected,
          showCheckmark: true,
          selectedColor: selectedColor,
          onSelected: onSelected,
        ),
      ),
    );
  }

  Widget _buildActivities(ActivitiesViewModel viewModel, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final activity in viewModel.visibleActivities) ...[
          ActivityCard(
            activity: activity,
            onTap: () => _openActivity(activity),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildEmpty(ActivitiesViewModel viewModel, ThemeData theme) {
    final hasFilters = viewModel.hasFilters;

    return _buildStateCard(
      icon: hasFilters ? Icons.search_off_outlined : Icons.spa_outlined,
      title: hasFilters ? 'Tudo bem por aqui' : 'Nenhuma atividade por aqui ainda',
      message: hasFilters
          ? 'Não encontramos nenhuma atividade com esses termos. Vamos tentar ver todas?'
          : 'Quando novas atividades estiverem disponíveis, elas vão aparecer aqui. Está tudo bem descansar no seu próprio tempo.',
      actionLabel: hasFilters ? 'Ver todas as atividades' : null,
      onAction: hasFilters ? viewModel.clearFilters : null,
      theme: theme,
    );
  }

  Widget _buildError(ActivitiesViewModel viewModel, ThemeData theme) {
    return _buildStateCard(
      icon: Icons.cloud_off_outlined,
      title: 'Não foi possível carregar agora',
      message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
      actionLabel: 'Tentar novamente',
      onAction: viewModel.retry,
      theme: theme,
      isError: true,
    );
  }

  Widget _buildStateCard({
    required IconData icon,
    required String title,
    required String message,
    required ThemeData theme,
    String? actionLabel,
    VoidCallback? onAction,
    bool isError = false,
  }) {
    final colors = theme.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: NinhoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 36,
              color: isError ? colors.error : colors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: theme.textTheme.bodyMedium),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NinhoButton(
                  label: actionLabel,
                  icon: isError ? Icons.refresh : Icons.grid_view_outlined,
                  onPressed: onAction,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoading(TextTheme textTheme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando atividades',
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (keepStill)
                Icon(
                  Icons.hourglass_top_outlined,
                  size: 36,
                  color: Theme.of(context).colorScheme.primary,
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Preparando as atividades...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
