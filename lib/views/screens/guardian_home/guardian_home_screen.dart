import 'package:material_ui/material_ui.dart';

import '../../../app/child_profile_setup_origin.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/guardian_home_summary.dart';
import '../../../viewmodels/guardian_home_view_model.dart';
import '../../widgets/error_state.dart';
import 'guardian_home_sections.dart';

const double _contentMaxWidth = 640;

class GuardianHomeScreen extends StatefulWidget {
  const GuardianHomeScreen({super.key, required this.viewModel});

  final GuardianHomeViewModel viewModel;

  @override
  State<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

class _GuardianHomeScreenState extends State<GuardianHomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onViewModelChanged);
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  /// The pushed route may change the data behind this summary (a saved
  /// routine, a completed activity, a configured profile), so reload when
  /// returning to the home. The result is not trusted: the activity flow
  /// replaces its own route after completion and the pushed route then
  /// pops without a result.
  Future<void> _openRoute(String route) async {
    if (!mounted) return;
    await Navigator.of(context).pushNamed(route);
    if (mounted) widget.viewModel.load();
  }

  /// Root-only routes such as the child profile setup live outside the
  /// shell tabs; the nested navigator would show "Página não encontrada".
  Future<void> _openRootRoute(String route, {Object? arguments}) async {
    if (!mounted) return;
    await Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamed(route, arguments: arguments);
    if (mounted) widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(child: _buildBody(widget.viewModel, theme)),
    );
  }

  Widget _buildBody(GuardianHomeViewModel viewModel, ThemeData theme) {
    switch (viewModel.status) {
      case GuardianHomeStatus.idle:
      case GuardianHomeStatus.loading:
        return _buildLoading(theme.textTheme);
      case GuardianHomeStatus.failure:
        return _buildScrollableState(_buildError(viewModel));
      case GuardianHomeStatus.success:
        return _buildContent(
          viewModel,
          viewModel.summary ?? const GuardianHomeSummary(),
          theme,
        );
    }
  }

  Widget _buildScrollableState(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > AppSpacing.lg * 2
                  ? constraints.maxHeight - AppSpacing.lg * 2
                  : 0,
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }

  Widget _buildLoading(TextTheme textTheme) {
    final mediaQuery = MediaQuery.of(context);
    final keepStill = mediaQuery.disableAnimations || mediaQuery.reduceMotion;

    return Center(
      child: Semantics(
        label: 'Carregando o resumo do dia',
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
                'Preparando o resumo...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(GuardianHomeViewModel viewModel) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
      child: ErrorState(
        title: 'Não foi possível carregar agora',
        message: viewModel.errorMessage ?? 'Tente novamente em instantes.',
        actionLabel: 'Tentar novamente',
        actionIcon: Icons.refresh,
        onAction: viewModel.retry,
      ),
    );
  }

  Widget _buildContent(
    GuardianHomeViewModel viewModel,
    GuardianHomeSummary summary,
    ThemeData theme,
  ) {
    final shape = theme.cardTheme.shape;
    final content = SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GuardianHomeHeader(
                greeting: viewModel.greeting,
                childLabel: summary.childName == null
                    ? null
                    : summary.childLabel,
                onViewProfile: () => _openRoute('/perfil-crianca'),
                onConfigureProfile: () => _openRootRoute(
                  '/child-profile-setup',
                  arguments: ChildProfileSetupOrigin.guardianHome,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: GuardianHomeSections(
                  summary: summary,
                  onOpenRoute: _openRoute,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (MediaQuery.highContrastOf(context) ||
        shape is! RoundedRectangleBorder) {
      return content;
    }
    return CardTheme(
      data: theme.cardTheme.copyWith(
        shape: shape.copyWith(
          side: BorderSide.none,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      child: content,
    );
  }
}
