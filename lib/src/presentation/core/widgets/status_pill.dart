import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Small rounded label used to mark state on a card.
///
/// WHY shared: slot status, "slot full" and any future card marker must stay
/// visually identical — one widget owns the pill's metrics so callers only
/// choose the colours and the copy.
class StatusPill extends StatelessWidget {
  /// Creates a [StatusPill].
  const StatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  /// A pill whose tint is the text colour at 12% — so the text and the fill
  /// always belong together, whichever status colour is passed.
  ///
  /// WHY: the theme's `*Alt` fills are not equally strong (the amber one is
  /// almost white next to the green one), so pairing `warning` with
  /// `warningAlt` looks mismatched beside `success` with `successAlt`.
  StatusPill.tone({
    super.key,
    required this.label,
    required Color color,
    this.icon,
  }) : background = color.withValues(alpha: 0.12),
       foreground = color;

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final dimensions = context.dimensions;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dimensions.spacing.s8,
        vertical: dimensions.spacing.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(dimensions.radius.r6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dimensions.spacing.s12, color: foreground),
            SizedBox(width: dimensions.spacing.s4),
          ],
          // WHY height 1 and an even split: the font's own line height adds
          // more space above the glyphs than below, which pushes the text
          // off-centre in a short pill.
          Text(
            label,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: context.textStyle.bodySmall.copyWith(
              color: foreground,
              height: 1.2,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
        ],
      ),
    );
  }
}
