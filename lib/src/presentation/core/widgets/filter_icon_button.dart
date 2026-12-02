import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// App bar icon that opens a page's filter sheet, with a primary dot while any
/// filter differs from its default.
///
/// WHY one icon per page: several filter icons beside the title truncated it;
/// every page now shows this single trigger and keeps its filters in
/// `showFilterSheet`.
class FilterIconButton extends StatelessWidget {
  const FilterIconButton({
    super.key,
    required this.onPressed,
    this.hasActiveFilter = false,
    this.icon = Icons.filter_list_rounded,
  });

  final VoidCallback onPressed;
  final bool hasActiveFilter;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(onPressed: onPressed, icon: Icon(icon)),
        if (hasActiveFilter)
          Positioned(
            top: spacing.s8,
            right: spacing.s8,
            child: Container(
              width: spacing.s8,
              height: spacing.s8,
              decoration: BoxDecoration(
                color: context.color.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
