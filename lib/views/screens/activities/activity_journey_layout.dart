import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';

class ActivityJourneyLayout extends StatefulWidget {
  const ActivityJourneyLayout({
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
  State<ActivityJourneyLayout> createState() => _ActivityJourneyLayoutState();
}

class _ActivityJourneyLayoutState extends State<ActivityJourneyLayout> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(ActivityJourneyLayout oldWidget) {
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

class ActivityJourneyPanel extends StatelessWidget {
  const ActivityJourneyPanel({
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

class ActivityJourneyActions extends StatelessWidget {
  const ActivityJourneyActions({super.key, required this.children});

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
