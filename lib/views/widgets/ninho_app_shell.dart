import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/placeholder_screen.dart';

enum ShellProfile { child, guardian }

enum ShellTab { home, activities, routine, progress, profile }

extension ShellTabRoute on ShellTab {
  String routeFor(ShellProfile profile) => switch (this) {
    ShellTab.home => switch (profile) {
      ShellProfile.child => '/home',
      ShellProfile.guardian => '/home-responsavel',
    },
    ShellTab.activities => '/atividades',
    ShellTab.routine => '/rotina',
    ShellTab.progress => '/progresso',
    ShellTab.profile => '/perfil',
  };
}

/// SF Symbols equivalentes aos destinos Material, usados pelo `UITabBar`
/// nativo no iOS 26+ (Liquid Glass).
const List<CNTabBarItem> _nativeTabItems = <CNTabBarItem>[
  CNTabBarItem(
    label: 'Início',
    semanticLabel: 'Início',
    icon: CNSymbol('house', size: 25),
    activeIcon: CNSymbol('house.fill', size: 25),
  ),
  CNTabBarItem(
    label: 'Atividades',
    semanticLabel: 'Atividades',
    icon: CNSymbol('square.grid.2x2', size: 25),
    activeIcon: CNSymbol('square.grid.2x2.fill', size: 25),
  ),
  CNTabBarItem(
    label: 'Rotina',
    semanticLabel: 'Rotina',
    icon: CNSymbol('calendar', size: 25),
    activeIcon: CNSymbol('calendar.fill', size: 25),
  ),
  CNTabBarItem(
    label: 'Progresso',
    semanticLabel: 'Progresso',
    icon: CNSymbol('chart.line.uptrend.xyaxis', size: 25),
    activeIcon: CNSymbol('chart.line.uptrend.xyaxis.fill', size: 25),
  ),
  CNTabBarItem(
    label: 'Perfil',
    semanticLabel: 'Perfil',
    icon: CNSymbol('person', size: 25),
    activeIcon: CNSymbol('person.fill', size: 25),
  ),
];

const List<NavigationDestination> _destinations = [
  NavigationDestination(
    icon: Icon(Icons.home_rounded),
    selectedIcon: _ActiveTabIcon(Icons.home_rounded),
    label: 'Início',
  ),
  NavigationDestination(
    icon: Icon(Icons.grid_view_rounded),
    selectedIcon: _ActiveTabIcon(Icons.grid_view_rounded),
    label: 'Atividades',
  ),
  NavigationDestination(
    icon: Icon(Icons.calendar_today_outlined),
    selectedIcon: _ActiveTabIcon(Icons.calendar_today_outlined),
    label: 'Rotina',
  ),
  NavigationDestination(
    icon: Icon(Icons.trending_up_rounded),
    selectedIcon: _ActiveTabIcon(Icons.trending_up_rounded),
    label: 'Progresso',
  ),
  NavigationDestination(
    icon: Icon(Icons.person_outline_rounded),
    selectedIcon: _ActiveTabIcon(Icons.person_outline_rounded),
    label: 'Perfil',
  ),
];

class _ActiveTabIcon extends StatelessWidget {
  const _ActiveTabIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 46,
      height: 27,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: colors.surfaceContainer,
        shape: const StadiumBorder(),
      ),
      child: Icon(icon),
    );
  }
}

/// Whether the tab subtree is the currently selected tab. Screens watch
/// this to refresh when their tab becomes active again; outside the shell
/// a screen counts as active, so its first load still happens in
/// `initState`.
class ShellTabVisibility extends InheritedWidget {
  const ShellTabVisibility({
    super.key,
    required this.active,
    required super.child,
  });

  final bool active;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ShellTabVisibility>()
          ?.active ??
      true;

  @override
  bool updateShouldNotify(ShellTabVisibility oldWidget) =>
      active != oldWidget.active;
}

/// Persistent bottom navigation with one independent stack per tab.
class NinhoAppShell extends StatefulWidget {
  const NinhoAppShell({
    super.key,
    required this.profile,
    required this.home,
    required this.tabRoutes,
    this.bottomNavigationKey,
    this.onHomeSelected,
  });

  final ShellProfile profile;
  final Widget home;
  final Map<String, WidgetBuilder> tabRoutes;
  final Key? bottomNavigationKey;

  /// Called when the home tab becomes selected from another tab, so the
  /// home can refresh summaries whose source data changed elsewhere.
  final VoidCallback? onHomeSelected;

  @override
  State<NinhoAppShell> createState() => _NinhoAppShellState();
}

class _NinhoAppShellState extends State<NinhoAppShell> {
  final List<GlobalKey<NavigatorState>> _navigatorKeys =
      List<GlobalKey<NavigatorState>>.generate(
        ShellTab.values.length,
        (_) => GlobalKey<NavigatorState>(),
      );
  int _selectedIndex = 0;

  Route<dynamic> _createRoute(RouteSettings settings) {
    final WidgetBuilder? builder = settings.name == null
        ? null
        : widget.tabRoutes[settings.name];

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) {
        if (settings.name == ShellTab.home.routeFor(widget.profile)) {
          return widget.home;
        }
        if (builder != null) return builder(context);
        return const PlaceholderScreen(title: 'Página não encontrada');
      },
    );
  }

  Key get _bottomNavigationKey =>
      widget.bottomNavigationKey ??
      switch (widget.profile) {
        ShellProfile.child => const Key('child-bottom-nav'),
        ShellProfile.guardian => const Key('guardian-bottom-nav'),
      };

  /// Evita a rota padrão `/` que [Navigator.defaultGenerateInitialRoutes]
  /// inseriria antes da rota inicial da aba.
  List<Route<dynamic>> _initialRoutes(_, String initialRoute) =>
      <Route<dynamic>>[_createRoute(RouteSettings(name: initialRoute))];

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    final wasHome = _selectedIndex == ShellTab.home.index;
    setState(() => _selectedIndex = index);
    if (index == ShellTab.home.index && !wasHome) {
      widget.onHomeSelected?.call();
    }
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop) return;
    final navigator = _navigatorKeys[_selectedIndex].currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return;
    }
    // `maybePop()` would be vetoed by this PopScope (canPop: false) and call
    // this callback again. `pop()` closes the shell route directly.
    Navigator.of(context, rootNavigator: true).pop();
  }

  Widget _buildBottomNavigation(BuildContext context) {
    final theme = Theme.of(context);

    if (theme.platform == TargetPlatform.iOS) {
      // O UITabBar nativo mede a própria altura. O fallback Cupertino precisa
      // de espaço extra quando o usuário aumenta o texto do sistema.
      final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final fallbackHeight = PlatformVersion.shouldUseNativeControls
          ? null
          : 50 * textScale;

      // A UITabBar nativa é transparente: sem este fundo, a área da barra
      // mostra o preto da janela em vez da superfície do app.
      return ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          key: _bottomNavigationKey,
          top: false,
          child: CNTabBar(
            items: _nativeTabItems,
            currentIndex: _selectedIndex,
            onTap: _onDestinationSelected,
            tint: theme.colorScheme.primary,
            iconSize: 22,
            height: fallbackHeight,
          ),
        ),
      );
    }

    final colors = theme.colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(11) / 11;
    return ColoredBox(
      key: _bottomNavigationKey,
      color: colors.surfaceContainerLowest,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: NavigationBar(
            height: 55 * scale.clamp(1, double.infinity),
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: _destinations,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ShellTab.values;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onPopInvoked,
      child: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                for (var index = 0; index < tabs.length; index++)
                  ShellTabVisibility(
                    active: _selectedIndex == index,
                    child: Navigator(
                      key: _navigatorKeys[index],
                      initialRoute: tabs[index].routeFor(widget.profile),
                      onGenerateRoute: _createRoute,
                      onGenerateInitialRoutes: _initialRoutes,
                    ),
                  ),
              ],
            ),
          ),
          _buildBottomNavigation(context),
        ],
      ),
    );
  }
}
