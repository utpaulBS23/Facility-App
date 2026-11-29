import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/theme.dart';

class StockStatTile extends StatelessWidget {
  const StockStatTile({
    super.key,
    required this.value,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  final String value;
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    final bgColor = backgroundColor ?? color.onPrimary;
    final txtColor = textColor ?? color.primary;
    final hasBg = backgroundColor != null;

    return Container(
      padding: EdgeInsets.all(spacing.s10),
      decoration: BoxDecoration(
        color: bgColor,
        border: hasBg ? null : Border.all(color: color.borderSubtle),
        borderRadius: BorderRadius.circular(radius.r10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: context.textStyle.titleMedium.copyWith(
              color: txtColor,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          Gap(spacing.s4),
          Text(
            label,
            style: context.textStyle.bodySmall.copyWith(
              color: hasBg ? color.text.secondary : color.text.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
