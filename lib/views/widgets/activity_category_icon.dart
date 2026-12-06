import 'package:material_ui/material_ui.dart';

import '../../models/entities/activity.dart';

/// Category icon shared by the child home and the guardian home, so the
/// same category always shows the same icon.
IconData activityCategoryIcon(ActivityCategory category) => switch (category) {
      ActivityCategory.memory => Icons.psychology_outlined,
      ActivityCategory.attention => Icons.center_focus_strong_outlined,
      ActivityCategory.emotions => Icons.sentiment_satisfied_outlined,
      ActivityCategory.communication => Icons.chat_bubble_outline,
      ActivityCategory.social => Icons.group_outlined,
      ActivityCategory.autonomy => Icons.checklist_outlined,
    };
