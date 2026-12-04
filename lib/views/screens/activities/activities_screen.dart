import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/activities_view_model.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/filter_chip.dart';
import '../../widgets/search_bar.dart';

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
          _buildError(viewModel),
          withFilters: false,
        );
      case ActivitiesStatus.success:
        return _buildScrollableState(
          viewModel.visibleActivities.isEmpty
              ? _buildEmpty(viewModel)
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

    return NinhoSearchBar(
      controller: _searchController,
      label: 'Buscar atividades',
      hintText: 'Busque por nome ou categoria',
      onChanged: viewModel.setQuery,
      onClear: () {
        _searchController.clear();
        viewModel.setQuery('');
      },
    );
  }

  Widget _buildFilters() {
    final viewModel = widget.viewModel;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Todas',
            selected: viewModel.selectedCategory == null,
            onSelected: (_) => viewModel.setCategory(null),
          ),
          for (final category in ActivityCategory.values)
            _buildFilterChip(
              label: category.label,
              selected: viewModel.selectedCategory == category,
              onSelected: (_) => viewModel.setCategory(category),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: NinhoFilterChip(
        label: label,
        selected: selected,
        onSelected: onSelected,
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

  Widget _buildEmpty(ActivitiesViewModel viewModel) {
    final hasFilters = viewModel.hasFilters;

    return EmptyState(
      icon: hasFilters ? Icons.search_off_outlined : Icons.spa_outlined,
      title: hasFilters
          ? 'Tudo bem por aqui'
          : 'Nenhuma atividade por aqui ainda',
      message: hasFilters
          ? 'Não encontramos nenhuma atividade com esses termos. Vamos tentar ver todas?'
          : 'Quando novas atividades estiverem disponíveis, elas vão aparecer aqui. Está tudo bem descansar no seu próprio tempo.',
      actionLabel: hasFilters ? 'Ver todas as atividades' : null,
      actionIcon: hasFilters ? Icons.grid_view_outlined : null,
      onAction: hasFilters ? viewModel.clearFilters : null,
    );
  }

  Widget _buildError(ActivitiesViewModel viewModel) {
    return ErrorState(
      title: 'Não foi possível carregar agora',
      message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
      actionLabel: 'Tentar novamente',
      actionIcon: Icons.refresh,
      onAction: viewModel.retry,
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
