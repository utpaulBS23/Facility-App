import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/stock_history_filters.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/category_filter_chips.dart';
import '../utils/stock_history_format.dart';

/// The date scope controls above the ledger: a button that opens the range
/// sheet, and the quick presets.
class StockHistoryFilterBar extends StatelessWidget {
  const StockHistoryFilterBar({
    super.key,
    required this.filter,
    required this.totalCounts,
    required this.onOpenRange,
    required this.onPreset,
  });

  final StockHistoryFilter filter;

  /// Every count the item has, shown in the "All" chip.
  final int totalCounts;
  final VoidCallback onOpenRange;
  final ValueChanged<StockHistoryRange> onPreset;

  static const _presets = [
    StockHistoryRange.all,
    StockHistoryRange.last7Days,
    StockHistoryRange.thisMonth,
  ];

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final from = filter.from;
    final to = filter.to;

    final label = filter.isCustom && from != null
        ? to == null || to == from
              ? context.stockFieldDate(from)
              : '${context.stockFieldDate(from)} – ${context.stockFieldDate(to)}'
        : context.locale.selectDateRangeHint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: context.locale.filterByDateRange,
          child: InkWell(
            onTap: onOpenRange,
            borderRadius: BorderRadius.circular(radius.r12),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.s12,
                vertical: spacing.s12,
              ),
              decoration: BoxDecoration(
                color: color.onPrimary,
                borderRadius: BorderRadius.circular(radius.r12),
                border: Border.all(
                  color: filter.isCustom ? color.borderBrand : color.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: spacing.s20,
                    color: filter.isCustom ? color.primary : color.icon,
                  ),
                  Gap(spacing.s8),
                  Expanded(
                    child: Text(
                      label,
                      style: context.textStyle.bodyMedium.copyWith(
                        color: filter.isCustom
                            ? color.text.primary
                            : color.text.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Gap(spacing.s12),
        CategoryFilterChips<StockHistoryRange>(
          categories: _presets,
          selectedCategory: filter.range,
          onSelected: onPreset,
          labelBuilder: (context, range) => switch (range) {
            StockHistoryRange.all => context.locale.rangeAllCount(totalCounts),
            StockHistoryRange.last7Days => context.locale.rangeLast7Days,
            StockHistoryRange.thisMonth => context.locale.rangeThisMonth,
            StockHistoryRange.custom => context.locale.rangeCustom,
          },
        ),
      ],
    );
  }
}
