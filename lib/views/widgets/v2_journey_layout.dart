import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ninho_card.dart';
import '../../core/design_system/tokens.dart';

class V2JourneyLayout extends StatefulWidget {
  const V2JourneyLayout({
    super.key,
    required this.children,
    required this.maxWidth,
    this.actions,
    this.stage,
  });

  final List<Widget> children;
  final double maxWidth;
  final Widget? actions;
  final Object? stage;

  @override
  State<V2JourneyLayout> createState() => _V2JourneyLayoutState();
}

class _V2JourneyLayoutState extends State<V2JourneyLayout> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(V2JourneyLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage == widget.stage) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final actions = widget.actions;
        final useFooter = actions != null &&
            constraints.maxHeight >= 640 &&
            MediaQuery.textScalerOf(context).scale(16) <= 20;
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                child: _column([
                  ...widget.children,
                  if (actions != null && !useFooter) ...[
                    const SizedBox(height: AppSpacing.md),
                    actions,
                  ],
                ]),
              ),
            ),
            if (useFooter)
              ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                child: _column([actions]),
              ),
          ],
        );
      },
    );
  }

  Widget _column(List<Widget> items) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  );
}

class V2JourneyPanel extends StatelessWidget {
  const V2JourneyPanel({
    super.key,
    required this.child,
    this.emphasis = false,
    this.color,
  });

  final Widget child;
  final bool emphasis;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.highContrastOf(context)) {
      return NinhoCard(padding: const EdgeInsets.all(AppSpacing.md), child: child);
    }
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? (emphasis ? colors.surfaceContainer : colors.surfaceContainerLowest),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
    );
  }
}

class V2JourneyActions extends StatelessWidget {
  const V2JourneyActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.outlinedButtonTheme.style ?? const ButtonStyle();
    final child = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    if (MediaQuery.highContrastOf(context)) return child;
    return OutlinedButtonTheme(
      data: OutlinedButtonThemeData(
        style: style.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.disabled)
                  ? style.backgroundColor?.resolve(states)
                  : theme.colorScheme.surfaceContainer),
          side: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.focused)
                  ? style.side?.resolve(states)
                  : BorderSide.none),
        ),
      ),
      child: child,
    );
  }
}
