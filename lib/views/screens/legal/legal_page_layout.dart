import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/tokens.dart';

class LegalPageLayout extends StatelessWidget {
  const LegalPageLayout({
    super.key,
    required this.maxWidth,
    required this.children,
  });

  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final margin = MediaQuery.sizeOf(context).width <= 340
        ? AppSpacing.md
        : AppSpacing.lg;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          margin,
          AppSpacing.md,
          margin,
          AppSpacing.lg,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class LegalReadingPanel extends StatelessWidget {
  const LegalReadingPanel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => NinhoCard(
    shape: MediaQuery.highContrastOf(context)
        ? null
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
    padding: padding ?? const EdgeInsets.all(AppRadius.lg),
    child: child,
  );
}
