import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/quantity_stepper_field.dart';
import '../utils/stock_history_format.dart';

/// One item on the entry form: its balance, a stepper for what was consumed,
/// and the balance that leaves.
class StockEntryItemCard extends StatelessWidget {
  const StockEntryItemCard({
    super.key,
    required this.line,
    required this.consumed,
    required this.onChanged,
  });

  final StockEntryLineEntity line;
  final int consumed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;

    return Container(
      padding: EdgeInsets.all(spacing.s12),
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
                width: spacing.s36,
                height: spacing.s36,
                decoration: BoxDecoration(
                  color: color.brandSubtle,
                  borderRadius: BorderRadius.circular(radius.r10),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: spacing.s20,
                  color: color.primary,
                ),
              ),
              Gap(spacing.s12),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    context.locale.stockCurrentBalance,
                    style: textStyle.bodySmall.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                  Text(
                    context.stockQty(line.opening),
                    style: textStyle.titleMedium.copyWith(
                      color: color.text.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Divider(height: spacing.s24, color: color.borderSubtle),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.locale.stockConsumed,
                      style: textStyle.titleSmall.copyWith(
                        color: color.text.primary,
                      ),
                    ),
                    Text(
                      '${context.locale.stockNewBalance} '
                      '${context.locale.stockQtyWithUnit(context.stockQty(line.opening - consumed), line.unit)}',
                      style: textStyle.bodySmall.copyWith(
                        color: color.text.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              QuantityStepperField(
                value: consumed,
                max: line.opening,
                semanticLabel: '${context.locale.stockConsumed}: ${line.name}',
                onChanged: onChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
