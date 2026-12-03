import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/stock_history_entry_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/status_dot_tag.dart';
import '../utils/stock_history_format.dart';

/// A day's heading in the ledger, with how many counts it holds.
class StockHistoryDayHeader extends StatelessWidget {
  const StockHistoryDayHeader({
    super.key,
    required this.day,
    required this.count,
  });

  final DateTime day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.color;

    return Row(
      children: [
        Expanded(
          child: Text(
            context.stockDate(day),
            style: context.textStyle.titleSmall.copyWith(
              color: color.text.primary,
            ),
          ),
        ),
        Text(
          context.locale.stockCountsLabel(count),
          style: context.textStyle.bodySmall.copyWith(
            color: color.text.secondary,
          ),
        ),
      ],
    );
  }
}

/// One stock count: when and by whom, any tag or note, and the balance it
/// left (with the one before it underneath).
class StockHistoryEntryTile extends StatelessWidget {
  const StockHistoryEntryTile({super.key, required this.entry});

  final StockHistoryEntryEntity entry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;
    final note = entry.note;
    final previous = entry.previousQty;

    return Container(
      padding: EdgeInsets.all(spacing.s12),
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: spacing.s36,
            height: spacing.s36,
            decoration: BoxDecoration(
              color: color.brandSubtle,
              borderRadius: BorderRadius.circular(radius.r10),
            ),
            child: Icon(
              Icons.fact_check_outlined,
              size: spacing.s20,
              color: color.primary,
            ),
          ),
          Gap(spacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_tagLabel(context) case final label?) ...[
                  StatusDotTag(label: label, dotColor: _tagColor(context)),
                  Gap(spacing.s4),
                ],
                Text(
                  context.locale.stockUpdatedAt(
                    context.stockTime(entry.countedAt),
                  ),
                  style: textStyle.titleSmall.copyWith(
                    color: color.text.primary,
                  ),
                ),
                Gap(spacing.s4),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: spacing.s14,
                      color: color.text.secondary,
                    ),
                    Gap(spacing.s4),
                    Flexible(
                      child: Text(
                        entry.by,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.bodySmall.copyWith(
                          color: color.text.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (note != null) ...[
                  Gap(spacing.s4),
                  Text(
                    note,
                    style: textStyle.bodySmall.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Gap(spacing.s8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.stockQty(entry.newQty),
                style: textStyle.titleLarge.copyWith(color: color.text.primary),
              ),
              if (previous != null)
                Text(
                  context.locale.stockPrevious(context.stockQty(previous)),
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

  String? _tagLabel(BuildContext context) => switch (entry.tag) {
    StockHistoryEntryTag.none => null,
    StockHistoryEntryTag.firstCount => context.locale.stockTagFirstCount,
    StockHistoryEntryTag.edited => context.locale.stockTagEdited,
    StockHistoryEntryTag.lateEntry => context.locale.stockTagLateEntry,
  };

  Color _tagColor(BuildContext context) => switch (entry.tag) {
    StockHistoryEntryTag.edited => context.color.warning,
    StockHistoryEntryTag.lateEntry => context.color.error,
    _ => context.color.success,
  };
}
