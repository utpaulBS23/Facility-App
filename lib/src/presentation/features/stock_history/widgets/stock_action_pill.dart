import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A pill call-to-action tag ("Update stock", "Add entry"): fixed height, with
/// the label centred in it.
///
/// WHY not StatusPill: that one is a small status marker sized by its text;
/// these are prompts and need a real, even height to read as tappable.
class StockActionPill extends StatelessWidget {
  /// Solid brand pill with white text.
  const StockActionPill.filled({super.key, required this.label})
    : height = 32,
      horizontalPadding = 14,
      fontSize = 12.5,
      _tinted = false;

  /// Light brand tint with brand text; the smaller of the two.
  const StockActionPill.tinted({super.key, required this.label})
    : height = 28,
      horizontalPadding = 12,
      fontSize = 12,
      _tinted = true;

  final String label;
  final double height;
  final double horizontalPadding;
  final double fontSize;
  final bool _tinted;

  @override
  Widget build(BuildContext context) {
    final color = context.color;

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _tinted ? color.primary.withValues(alpha: 0.12) : color.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.textStyle.labelLarge.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          height: 1,
          color: _tinted ? color.primary : color.onPrimary,
        ),
      ),
    );
  }
}
