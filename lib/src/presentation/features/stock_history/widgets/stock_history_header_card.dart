import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/stock_history_item_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/stat_card.dart';
import '../utils/stock_history_format.dart';

/// The item the history belongs to, with its current balance and the total
/// consumed.
class StockHistoryHeaderCard extends StatelessWidget {
  const StockHistoryHeaderCard({super.key, required this.item});

  final StockHistoryItemEntity item;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: spacing.s44,
                height: spacing.s44,
                decoration: BoxDecoration(
                  color: color.brandSubtle,
                  borderRadius: BorderRadius.circular(radius.r10),
                ),
                child: Icon(Icons.inventory_2_outlined, color: color.primary),
              ),
              Gap(spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: context.textStyle.titleMedium.copyWith(
                        color: color.text.primary,
                      ),
                    ),
                    Gap(spacing.s2),
                    Text(
                      context.locale.stockHistoryItemSubtitle(
                        item.code,
                        item.facilityName,
                        item.unit,
                      ),
                      style: context.textStyle.bodySmall.copyWith(
                        color: color.text.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(spacing.s12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  value: context.locale.stockQtyWithUnit(
                    context.stockQty(item.currentQty),
                    item.unit,
                  ),
                  label: context.locale.stockCurrentQty,
                  emphasize: true,
                ),
              ),
              Gap(spacing.s12),
              Expanded(
                child: StatCard(
                  value: context.locale.stockQtyWithUnit(
                    context.stockQty(item.totalConsumed),
                    item.unit,
                  ),
                  label: context.locale.stockTotalConsumed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
