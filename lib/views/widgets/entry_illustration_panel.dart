import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tokens.dart';

class EntryIllustrationPanel extends StatelessWidget {
  const EntryIllustrationPanel({
    super.key,
    required this.height,
    this.showWordmark = false,
    this.compact = false,
    this.icon,
  });

  static const _art = 'assets/images/onboarding/ninho-welcome.webp';

  static Color backgroundOf(BuildContext context, {bool compact = false}) =>
      MediaQuery.highContrastOf(context)
      ? Theme.of(context).colorScheme.primaryContainer
      : compact
      ? const Color(0xFF3C70D6)
      : const Color(0xFF5086F6);

  final double height;
  final bool showWordmark;
  final bool compact;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final symbol = icon;
    return ExcludeSemantics(
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        decoration: BoxDecoration(
          color: backgroundOf(context, compact: compact),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(44),
          ),
        ),
        child: Column(
          children: [
            if (showWordmark)
              Text(
                'ninho',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: Colors.white),
              ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: symbol == null
                  ? Image.asset(_art, fit: BoxFit.contain)
                  : Icon(symbol, color: Colors.white, size: 76),
            ),
          ],
        ),
      ),
    );
  }
}
