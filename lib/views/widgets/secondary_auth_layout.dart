import 'package:material_ui/material_ui.dart';

import 'entry_illustration_panel.dart';

class SecondaryAuthLayout extends StatelessWidget {
  const SecondaryAuthLayout({
    super.key,
    required this.title,
    required this.icon,
    required this.illustrationHeight,
    required this.form,
  });

  final String title;
  final IconData icon;
  final double illustrationHeight;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fieldText = theme.textTheme.bodySmall;
    final actionText = theme.textTheme.labelMedium;
    final color = EntryIllustrationPanel.backgroundOf(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final panelHeight =
        illustrationHeight * (viewportHeight / 844).clamp(0.45, 1);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: color,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        actions: [
          if (ModalRoute.of(context)?.canPop ?? false)
            const SizedBox(width: kToolbarHeight),
        ],
        title: const Text(
          'ninho',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AuthIllustration(color: color, height: panelHeight, icon: icon),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Theme(
                          data: theme.copyWith(
                            inputDecorationTheme: theme.inputDecorationTheme
                                .copyWith(
                                  constraints: const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 9,
                                  ),
                                  labelStyle: fieldText,
                                  hintStyle: fieldText,
                                ),
                            filledButtonTheme: FilledButtonThemeData(
                              style: theme.filledButtonTheme.style?.copyWith(
                                textStyle: WidgetStatePropertyAll(actionText),
                              ),
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: theme.textButtonTheme.style?.copyWith(
                                textStyle: WidgetStatePropertyAll(actionText),
                              ),
                            ),
                          ),
                          child: form,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthIllustration extends StatelessWidget {
  const _AuthIllustration({
    required this.color,
    required this.height,
    required this.icon,
  });

  final Color color;
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tileSize = (height * 0.72).clamp(36.0, 106.0);
    return ExcludeSemantics(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(44),
          ),
        ),
        alignment: Alignment.center,
        child: Transform.rotate(
          angle: -0.11,
          child: Container(
            width: tileSize,
            height: tileSize,
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(tileSize * 0.28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33081738),
                  blurRadius: 12,
                  offset: Offset(2, 6),
                ),
              ],
            ),
            child: Icon(icon, color: colors.primary, size: tileSize * 0.5),
          ),
        ),
      ),
    );
  }
}
