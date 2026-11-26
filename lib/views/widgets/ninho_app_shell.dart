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

const List<NavigationDestination> _destinations = <NavigationDestination>[
  NavigationDestination(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home),
    label: 'Início',
  ),
  NavigationDestination(
    icon: Icon(Icons.grid_view_outlined),
    selectedIcon: Icon(Icons.grid_view_rounded),
    label: 'Atividades',
  ),
  NavigationDestination(
    icon: Icon(Icons.calendar_month_outlined),
    selectedIcon: Icon(Icons.calendar_month),
    label: 'Rotina',
  ),
  NavigationDestination(
    icon: Icon(Icons.trending_up_outlined),
    selectedIcon: Icon(Icons.trending_up),
    label: 'Progresso',
  ),
  NavigationDestination(
    icon: Icon(Icons.person_outline),
    selectedIcon: Icon(Icons.person),
    label: 'Perfil',
  ),
];

/// Persistent bottom navigation with one independent stack per tab.
class NinhoAppShell extends StatefulWidget {
  const NinhoAppShell({
    super.key,
    required this.profile,
    required this.home,
    required this.tabRoutes,
    this.bottomNavigationKey,
  });

  final ShellProfile profile;
  final Widget home;
  final Map<String, WidgetBuilder> tabRoutes;
  final Key? bottomNavigationKey;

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
    setState(() => _selectedIndex = index);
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
                  Navigator(
                    key: _navigatorKeys[index],
                    initialRoute: tabs[index].routeFor(widget.profile),
                    onGenerateRoute: _createRoute,
                    onGenerateInitialRoutes: _initialRoutes,
                  ),
              ],
            ),
          ),
          DecoratedBox(
            key: _bottomNavigationKey,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onDestinationSelected,
                destinations: _destinations,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
