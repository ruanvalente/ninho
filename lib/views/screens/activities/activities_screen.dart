import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../../viewmodels/activities_view_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../discovery/discovery_layout.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({
    super.key,
    required this.viewModel,
    this.initialCategory,
    this.openCategories = false,
  });

  final ActivitiesViewModel viewModel;
  final ActivityCategory? initialCategory;
  final bool openCategories;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _categoriesFocus = FocusNode();
  final GlobalKey _categoriesKey = GlobalKey();
  bool _didFocusCategories = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.setCategory(widget.initialCategory);
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    _searchController.dispose();
    _categoriesFocus.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    if (_searchController.text != widget.viewModel.query) {
      _searchController.text = widget.viewModel.query;
    }
    setState(() {});
    if (widget.openCategories &&
        !_didFocusCategories &&
        widget.viewModel.status == ActivitiesStatus.success) {
      _didFocusCategories = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusCategories();
      });
    }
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
      backgroundColor: colors.surfaceContainerLowest,
      body: SafeArea(bottom: false, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;

    return switch (viewModel.status) {
      ActivitiesStatus.idle ||
      ActivitiesStatus.loading => _buildLoading(textTheme),
      ActivitiesStatus.failure => _buildLayout(content: _buildError(viewModel)),
      ActivitiesStatus.success => _buildLayout(
        withFilters: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              key: _categoriesKey,
              focusNode: _categoriesFocus,
              skipTraversal: true,
              child: const DiscoverySectionTitle('Categorias'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _buildFilters(),
            const SizedBox(height: AppSpacing.md),
            if (viewModel.visibleActivities.isEmpty)
              _buildEmpty(viewModel)
            else ...[
              const DiscoverySectionTitle('Escolha uma atividade'),
              const SizedBox(height: AppSpacing.xs),
              DiscoveryActivities(
                activities: viewModel.visibleActivities,
                onOpen: _openActivity,
              ),
            ],
          ],
        ),
      ),
    };
  }

  Widget _buildLayout({required Widget content, bool withFilters = false}) {
    return DiscoveryLayout(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DiscoveryHeading(
            eyebrow: 'Explore no seu tempo',
            title: 'Atividades',
            leading: ModalRoute.of(context)?.canPop == true
                ? const BackButton()
                : null,
          ),
          if (withFilters) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _buildSearch()),
                const SizedBox(width: AppSpacing.xs),
                DiscoveryFilterButton(onPressed: _focusCategories),
              ],
            ),
          ],
        ],
      ),
      content: content,
    );
  }

  void _focusCategories() {
    final categories = _categoriesKey.currentContext;
    if (categories == null) return;
    _categoriesFocus.requestFocus();
    Scrollable.ensureVisible(categories);
  }

  Widget _buildSearch() {
    final theme = Theme.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, _) => TextField(
        controller: _searchController,
        style: theme.textTheme.bodySmall,
        textInputAction: TextInputAction.search,
        onChanged: widget.viewModel.setQuery,
        decoration: InputDecoration(
          labelText: 'Buscar atividades',
          labelStyle: theme.textTheme.bodySmall,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 16,
          ),
          constraints: const BoxConstraints(minHeight: 49),
          floatingLabelBehavior: FloatingLabelBehavior.never,
          prefixIcon: const Icon(Icons.search_outlined),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  onPressed: () {
                    _searchController.clear();
                    widget.viewModel.setQuery('');
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerLow,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final viewModel = widget.viewModel;
    return DiscoveryCategories(
      categories: discoveryCategoryOrder,
      selected: viewModel.selectedCategory,
      onSelect: (category) => viewModel.setCategory(
        viewModel.selectedCategory == category ? null : category,
      ),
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
