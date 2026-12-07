import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_card.dart';
import '../../../core/design_system/ninho_focus_ring.dart';
import '../../../core/design_system/tokens.dart';
import '../../../models/entities/activity.dart';
import '../../widgets/activity_category_icon.dart';

class DiscoveryLayout extends StatelessWidget {
  const DiscoveryLayout({
    super.key,
    required this.header,
    required this.content,
    this.belowFold,
  });

  final Widget header;
  final Widget content;
  final Widget? belowFold;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surface,
      child: LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: viewport.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLowest,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(36),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(22, 18, 22, 19),
                            child: header,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                          child: content,
                        ),
                      ],
                    ),
                  ),
                  if (belowFold case final section?)
                    Padding(padding: const EdgeInsets.all(22), child: section),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoveryHeading extends StatelessWidget {
  const DiscoveryHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.leading,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ?leading,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.headlineMedium),
              ),
              if (subtitle case final text?)
                Text(text, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        ExcludeSemantics(
          child: CircleAvatar(
            backgroundColor: theme.colorScheme.surfaceContainer,
            foregroundColor: theme.colorScheme.primary,
            radius: 20,
            child: const Icon(Icons.face_outlined),
          ),
        ),
      ],
    );
  }
}

class DiscoveryCategory extends StatefulWidget {
  const DiscoveryCategory({
    super.key,
    required this.onTap,
    required this.category,
    this.selected,
    this.semanticLabel,
  });

  final ActivityCategory category;
  final bool? selected;
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  State<DiscoveryCategory> createState() => _DiscoveryCategoryState();
}

class _DiscoveryCategoryState extends State<DiscoveryCategory> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = widget.category;
    final selected = widget.selected == true;
    final (fill, ink) = _categoryColors(theme.colorScheme, category);
    final label = category.label;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.semanticLabel ?? label,
      onTap: widget.onTap,
      child: NinhoFocusRing(
        focusNode: _focus,
        borderRadius: AppRadius.md,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            focusNode: _focus,
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: widget.onTap,
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: selected ? theme.colorScheme.primary : fill,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            _discoveryCategoryIcon(category),
                            color: selected ? theme.colorScheme.onPrimary : ink,
                          ),
                          if (selected)
                            PositionedDirectional(
                              top: 3,
                              end: 3,
                              child: CircleAvatar(
                                radius: 8,
                                backgroundColor: theme.colorScheme.onPrimary,
                                foregroundColor: theme.colorScheme.primary,
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoveryActivities extends StatelessWidget {
  const DiscoveryActivities({
    super.key,
    required this.activities,
    required this.onOpen,
  });

  final List<Activity> activities;
  final ValueChanged<Activity> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.sm;
        final twoColumns =
            constraints.maxWidth >= 320 &&
            MediaQuery.textScalerOf(context).scale(16) <= 21;
        final width = twoColumns
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final activity in activities)
              SizedBox(
                width: width,
                child: _DiscoveryActivity(
                  activity: activity,
                  onTap: () => onOpen(activity),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DiscoveryActivity extends StatelessWidget {
  const _DiscoveryActivity({required this.activity, required this.onTap});

  final Activity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final blue = activity.id == 'pares' || activity.id == 'sequencia';
    final (fill, ink) = colors.brightness == Brightness.dark
        ? (colors.surfaceContainerHighest, colors.onSurface)
        : blue
        ? (const Color(0xFFDFEBFF), const Color(0xFF285CBB))
        : (const Color(0xFFFFE9CB), const Color(0xFF91491C));
    return Semantics(
      button: true,
      label: activity.semanticsLabel,
      hint: activity.description,
      onTap: onTap,
      child: ExcludeSemantics(
        child: NinhoCard(
          padding: const EdgeInsets.all(9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: MediaQuery.highContrastOf(context)
                ? BorderSide(color: colors.outline)
                : BorderSide.none,
          ),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 99,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(-13, -4),
                      child: Transform.rotate(
                        angle: -.26,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.brightness == Brightness.dark
                                ? ink.withValues(alpha: .28)
                                : blue
                                ? const Color(0xFFA9C7FF)
                                : const Color(0xFFF3BE88),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: const SizedBox(width: 59, height: 66),
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: .15,
                      child: Container(
                        width: 49,
                        height: 58,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLowest,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x260E2340),
                              offset: Offset(0, 6),
                            ),
                          ],
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          blue ? Icons.extension : Icons.search,
                          size: 30,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(3, 8, 3, 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activity.categoryLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.schedule_outlined, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            activity.durationLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) _categoryColors(ColorScheme colors, ActivityCategory category) {
  if (colors.brightness == Brightness.dark) {
    return (colors.surfaceContainerHighest, colors.onSurface);
  }
  return switch (category) {
    ActivityCategory.memory => (
      const Color(0xFFDDEAFF),
      const Color(0xFF2456D2),
    ),
    ActivityCategory.attention => (
      const Color(0xFFE6E5FF),
      const Color(0xFF51439C),
    ),
    ActivityCategory.emotions => (
      const Color(0xFFFFEDD8),
      const Color(0xFF854522),
    ),
    ActivityCategory.communication => (
      const Color(0xFFEAE4FC),
      const Color(0xFF543A88),
    ),
    ActivityCategory.social || ActivityCategory.autonomy => (
      const Color(0xFFDCEFE9),
      const Color(0xFF165D50),
    ),
  };
}

enum DiscoveryEntry { categories }

const discoveryCategoryOrder = [
  ActivityCategory.memory,
  ActivityCategory.attention,
  ActivityCategory.emotions,
  ActivityCategory.autonomy,
  ActivityCategory.communication,
  ActivityCategory.social,
];

IconData _discoveryCategoryIcon(ActivityCategory category) =>
    switch (category) {
      ActivityCategory.memory => Icons.extension,
      ActivityCategory.autonomy => Icons.calendar_month_outlined,
      _ => activityCategoryIcon(category),
    };

class DiscoveryCategories extends StatelessWidget {
  const DiscoveryCategories({
    super.key,
    required this.categories,
    required this.onSelect,
    this.selected,
    this.opensCatalog = false,
  });

  final List<ActivityCategory> categories;
  final ValueChanged<ActivityCategory> onSelect;
  final ActivityCategory? selected;
  final bool opensCatalog;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final width = constraints.maxWidth / 4;
        final itemWidth = width
            .clamp(68 * textScale, double.infinity)
            .toDouble();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final category in categories)
                SizedBox(
                  width: itemWidth,
                  child: DiscoveryCategory(
                    category: category,
                    selected: opensCatalog ? null : selected == category,
                    semanticLabel: opensCatalog
                        ? '${category.label}. Abrir atividades'
                        : null,
                    onTap: () => onSelect(category),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class DiscoveryFilterButton extends StatelessWidget {
  const DiscoveryFilterButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: 'Ir para categorias',
    style: IconButton.styleFrom(
      minimumSize: const Size.square(49),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    onPressed: onPressed,
    icon: const Icon(Icons.tune),
  );
}

class DiscoverySectionTitle extends StatelessWidget {
  const DiscoverySectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontSize: 17, height: 1.4),
    ),
  );
}
