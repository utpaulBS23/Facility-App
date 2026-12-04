import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Two-or-more way switch in the app's segmented look: tinted primary when
/// selected, subtle border, rounded corners.
///
/// WHY: the leave form's own/on-behalf switch and the filter sheet's
/// month/date switch must look identical; this is the one place that style
/// lives.
class AppSegmentedSwitch<T> extends StatelessWidget {
  const AppSegmentedSwitch({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label, IconData icon})> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final textStyle = context.textStyle;

    return SegmentedButton<T>(
      segments: [
        for (final segment in segments)
          ButtonSegment<T>(
            value: segment.value,
            label: Text(segment.label),
            icon: Icon(segment.icon),
          ),
      ],
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (newSelection) => onChanged(newSelection.first),
      style: SegmentedButton.styleFrom(
        backgroundColor: color.onPrimary,
        selectedBackgroundColor: color.primary.withValues(alpha: 0.15),
        selectedForegroundColor: color.primary,
        foregroundColor: color.text.secondary,
        textStyle: textStyle.labelLarge.copyWith(fontWeight: FontWeight.bold),
        side: BorderSide(color: color.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
        ),
      ),
    );
  }
}
