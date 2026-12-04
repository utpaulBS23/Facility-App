import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/status_dot_tag.dart';
import '../utils/stock_history_format.dart';
import 'stock_action_pill.dart';

/// One day of a facility: its status, who updated it and how much was used,
/// or an "Add entry" prompt when it is missing.
class DailyStockDayTile extends StatelessWidget {
  const DailyStockDayTile({super.key, required this.day, required this.onTap});

  final DailyStockDayEntity day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;
    final language = context.languageCode;
    final missing = day.isMissing;
    final updatedAt = day.updatedAt;
    final locked = day.isLocked;
    final status = missing
        ? context.locale.stockStatusMissing
        : locked
        ? context.locale.stockLockedStatus
        : context.locale.stockStatusUpdated;

    return Semantics(
      button: true,
      label: '${context.stockDate(day.date)}, $status',
      excludeSemantics: true,
      child: Material(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius.r12),
          child: Container(
            padding: EdgeInsets.all(spacing.s12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius.r12),
              border: Border.all(
                color: missing
                    ? color.error.withValues(alpha: 0.4)
                    : color.borderSubtle,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: spacing.s48,
                  padding: EdgeInsets.symmetric(vertical: spacing.s6),
                  decoration: BoxDecoration(
                    color: missing ? color.errorAlt : color.subtle,
                    borderRadius: BorderRadius.circular(radius.r10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('d', language).format(day.date),
                        style: textStyle.titleMedium.copyWith(
                          color: color.text.primary,
                        ),
                      ),
                      Text(
                        DateFormat(
                          'EEE',
                          language,
                        ).format(day.date).toUpperCase(),
                        style: textStyle.bodySmall.copyWith(
                          color: color.text.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(spacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: StatusDotTag(
                              label: status,
                              dotColor: missing
                                  ? color.error
                                  : locked
                                  ? color.icon
                                  : color.success,
                            ),
                          ),
                          if (locked) ...[
                            Gap(spacing.s6),
                            Icon(
                              Icons.lock_outline_rounded,
                              size: spacing.s16,
                              color: color.icon,
                            ),
                          ],
                        ],
                      ),
                      Gap(spacing.s2),
                      Text(
                        context.stockDate(day.date),
                        style: textStyle.titleSmall.copyWith(
                          color: color.text.primary,
                        ),
                      ),
                      Text(
                        missing || updatedAt == null
                            ? context.locale.stockNoEntryForDay
                            : context.locale.stockUpdatedByAt(
                                day.by ?? '',
                                context.stockTime(updatedAt),
                              ),
                        style: textStyle.bodySmall.copyWith(
                          color: color.text.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap(spacing.s8),
                if (missing)
                  PermissionGate(
                    permissions: const [UserPermission.shiftStockCountCreate],
                    child: StockActionPill.tinted(
                      label: context.locale.stockAddEntry,
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        context.stockQty(day.consumed ?? 0),
                        style: textStyle.titleLarge.copyWith(
                          color: color.text.primary,
                        ),
                      ),
                      Text(
                        context.locale.stockUsed,
                        style: textStyle.bodySmall.copyWith(
                          color: color.text.secondary,
                        ),
                      ),
                    ],
                  ),
                Icon(Icons.chevron_right_rounded, color: color.icon),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
