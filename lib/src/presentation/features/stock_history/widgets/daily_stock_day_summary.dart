import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/status_dot_tag.dart';
import '../utils/stock_history_format.dart';

/// Initials in a round brand tile: "Shahin Bashar" -> "SB".
class StockPersonAvatar extends StatelessWidget {
  const StockPersonAvatar({super.key, required this.name});

  final String name;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'[\s-]+'))
        .where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p.characters.first.toUpperCase());

    return letters.join();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    return Container(
      width: spacing.s44,
      height: spacing.s44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.brandSubtle,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: context.textStyle.titleSmall.copyWith(color: color.primary),
      ),
    );
  }
}

/// Who updated the day, whether it is still open, and the total used.
class DailyStockDaySummary extends StatelessWidget {
  const DailyStockDaySummary({super.key, required this.detail});

  final DailyStockDayDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Row(
        children: [
          StockPersonAvatar(name: detail.updatedBy),
          Gap(spacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusDotTag(
                  label: detail.isLocked
                      ? context.locale.stockLockedStatus
                      : context.locale.stockOpenForEdits,
                  dotColor: detail.isLocked ? color.icon : color.success,
                ),
                Gap(spacing.s2),
                Text(
                  detail.updatedBy,
                  style: textStyle.titleMedium.copyWith(
                    color: color.text.primary,
                  ),
                ),
                Text(
                  context.locale.stockUpdatedAt(
                    context.stockTime(detail.updatedAt),
                  ),
                  style: textStyle.bodySmall.copyWith(
                    color: color.text.secondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.stockQty(detail.totalConsumed),
                style: textStyle.headlineMedium.copyWith(color: color.primary),
              ),
              Text(
                context.locale.stockUsed,
                style: textStyle.bodySmall.copyWith(
                  color: color.text.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The item table: name and code, opening -> present, and what was used.
class DailyStockLinesTable extends StatelessWidget {
  const DailyStockLinesTable({super.key, required this.lines, this.onLineTap});

  final List<StockEntryLineEntity> lines;

  /// Opens the item's history. Null = the rows are plain (no permission).
  final ValueChanged<StockEntryLineEntity>? onLineTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;
    final header = textStyle.bodySmall.copyWith(color: color.text.secondary);

    return Container(
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(spacing.s12),
            child: Row(
              children: [
                Expanded(child: Text(context.locale.item, style: header)),
                Text(context.locale.stockCurrentToNew, style: header),
                SizedBox(
                  width: spacing.s48,
                  child: Text(
                    context.locale.stockUsedColumn,
                    textAlign: TextAlign.end,
                    style: header,
                  ),
                ),
                if (onLineTap != null) SizedBox(width: spacing.s24),
              ],
            ),
          ),
          for (final line in lines) ...[
            Divider(height: 1, color: color.borderSubtle),
            InkWell(
              onTap: onLineTap == null ? null : () => onLineTap!(line),
              child: Padding(
                padding: EdgeInsets.all(spacing.s12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.name,
                            style: textStyle.titleSmall.copyWith(
                              color: color.text.primary,
                            ),
                          ),
                          Text(
                            line.code,
                            style: textStyle.bodySmall.copyWith(
                              color: color.text.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        text: '${context.stockQty(line.opening)} → ',
                        children: [
                          TextSpan(
                            text: context.stockQty(line.present),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      style: textStyle.bodyMedium.copyWith(
                        color: color.text.primary,
                      ),
                    ),
                    SizedBox(
                      width: spacing.s48,
                      child: Text(
                        context.stockQty(line.consumed),
                        textAlign: TextAlign.end,
                        style: textStyle.titleSmall.copyWith(
                          color: line.consumed > 0
                              ? color.primary
                              : color.text.secondary,
                        ),
                      ),
                    ),
                    // WHY the chevron: it is the only hint that the row
                    // opens the item's history.
                    if (onLineTap != null)
                      SizedBox(
                        width: spacing.s24,
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: spacing.s20,
                          color: color.icon,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
