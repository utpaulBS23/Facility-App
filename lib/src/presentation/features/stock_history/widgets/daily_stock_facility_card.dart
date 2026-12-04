import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/status_pill.dart';
import '../utils/stock_history_format.dart';
import 'stock_action_pill.dart';

/// A facility with how current its daily stock is; opens its days.
class DailyStockFacilityCard extends StatelessWidget {
  const DailyStockFacilityCard({
    super.key,
    required this.facility,
    required this.today,
    required this.onTap,
  });

  final DailyStockFacilityEntity facility;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;

    final (dot, background) = switch (facility.freshness) {
      DailyStockFreshness.updated => (color.success, color.successAlt),
      DailyStockFreshness.pending => (color.warning, color.warningAlt),
      DailyStockFreshness.overdue => (color.error, color.errorAlt),
    };
    final lastUpdated = facility.lastUpdated;
    final lastConsumed = facility.lastConsumed;
    final neverUpdated = lastUpdated == null || lastConsumed == null;

    return Semantics(
      button: true,
      label: context.locale.stockOpenFacility(facility.name),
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
              border: Border.all(color: color.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: spacing.s40,
                      height: spacing.s40,
                      decoration: BoxDecoration(
                        color: color.brandSubtle,
                        borderRadius: BorderRadius.circular(radius.r10),
                      ),
                      child: Icon(Icons.wc_rounded, color: color.primary),
                    ),
                    Gap(spacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            facility.name,
                            style: textStyle.titleMedium.copyWith(
                              color: color.text.primary,
                            ),
                          ),
                          Text(
                            facility.address,
                            style: textStyle.bodySmall.copyWith(
                              color: color.text.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: color.icon),
                  ],
                ),
                Gap(spacing.s12),
                Container(
                  padding: EdgeInsets.all(spacing.s12),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(radius.r10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: spacing.s8,
                                  height: spacing.s8,
                                  decoration: BoxDecoration(
                                    color: dot,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Gap(spacing.s8),
                                Flexible(
                                  child: Text(
                                    neverUpdated
                                        ? context.locale.stockNeverUpdated
                                        : context.locale.dailyStockLastUpdated(
                                            context.stockShortDate(
                                              lastUpdated,
                                            ),
                                          ),
                                    style: textStyle.titleSmall.copyWith(
                                      color: color.text.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!neverUpdated) ...[
                              Gap(spacing.s4),
                              Text(
                                context.locale.stockConsumedBy(
                                  context.locale.stockDaysAgo(
                                    today.difference(lastUpdated).inDays,
                                  ),
                                  context.stockQty(lastConsumed),
                                  facility.lastBy,
                                ),
                                style: textStyle.bodySmall.copyWith(
                                  color: color.text.secondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (facility.needsUpdate)
                        PermissionGate(
                          permissions: const [
                            UserPermission.shiftStockCountCreate,
                          ],
                          child: StockActionPill.filled(
                            label: context.locale.updateStock,
                          ),
                        ),
                    ],
                  ),
                ),
                if (facility.needsUpdate && !neverUpdated) ...[
                  Gap(spacing.s8),
                  StatusPill(
                    label: context.locale.stockOverdueByDays(
                      facility.overdueDays,
                    ),
                    background: color.errorAlt,
                    foreground: color.error,
                    icon: Icons.schedule_rounded,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
