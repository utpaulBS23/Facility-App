import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// One bordered single-select row — rounded outline, primary border and a
/// check when selected.
///
/// WHY: [SelectionPickerSheet], [FacilityPickerSheet] and the filter sheet's
/// inline option lists all draw this exact row; sharing it keeps every
/// single-select list in the app looking the same.
///
/// Needs a [Material] ancestor (ListTile paints its ink there) — every sheet
/// that hosts it already provides one.
class SelectionOptionTile extends StatelessWidget {
  const SelectionOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.dimensions.radius;

    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.r10),
        side: BorderSide(
          color: selected ? context.color.primary : context.color.borderSubtle,
        ),
      ),
      title: Text(label),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: context.color.primary)
          : null,
    );
  }
}
