import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../models/repositories/startup_repository.dart';
import '../../../viewmodels/splash_view_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.viewModel});

  final SplashViewModel viewModel;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  void _initialize() => widget.viewModel.initialize();

  void _onViewModelChanged() {
    if (_navigated || !widget.viewModel.isReady || !mounted) return;
    _navigated = true;
    final destination =
        widget.viewModel.destination ?? StartupDestination.onboarding;
    final route = switch (destination) {
      StartupDestination.onboarding => '/onboarding',
      StartupDestination.login => '/login',
      StartupDestination.home => '/home',
      StartupDestination.accountCleanup => '/limpeza-pendente',
      StartupDestination.consent => '/aceite',
      StartupDestination.profileSelection => '/profile-selection',
    };
    Navigator.of(context).pushReplacementNamed(
      route,
      arguments: destination == StartupDestination.accountCleanup
          ? destination
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion =
        mediaQuery.disableAnimations || mediaQuery.reduceMotion;
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: mediaQuery.highContrast
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surfaceContainer,
                    theme.colorScheme.surface,
                    theme.colorScheme.surfaceContainerLowest,
                  ],
                ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const _NestMark(),
                                const SizedBox(height: 20),
                                Text(
                                  'Ninho',
                                  style: textTheme.headlineLarge?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 320,
                                  ),
                                  child: Text(
                                    'Aprender, explorar e crescer no seu ritmo.',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: widget.viewModel,
                    builder: (context, _) => widget.viewModel.hasFailed
                        ? Column(
                            children: [
                              Semantics(
                                liveRegion: true,
                                child: const Text(
                                  'Não foi possível iniciar o aplicativo. '
                                  'Tente novamente.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 12),
                              NinhoButton(
                                label: 'Tentar novamente',
                                onPressed: _initialize,
                              ),
                            ],
                          )
                        : Semantics(
                            label: 'Carregando',
                            liveRegion: true,
                            child: ExcludeSemantics(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                  if (reduceMotion)
                                    Icon(
                                      Icons.hourglass_empty,
                                      size: 16,
                                      color: theme.colorScheme.primary,
                                    )
                                  else
                                    SizedBox.square(
                                      dimension: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  Text(
                                    'Preparando seu espaço…',
                                    style: textTheme.bodySmall,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NestMark extends StatelessWidget {
  const _NestMark();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Logo do Ninho',
      image: true,
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(34),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1464748B),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.spa_outlined,
            size: 56,
            color: colorScheme.onPrimary,
            semanticLabel: '',
          ),
        ),
      ),
    );
  }
}
