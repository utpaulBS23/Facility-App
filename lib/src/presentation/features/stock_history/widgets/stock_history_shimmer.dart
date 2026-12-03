import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/shimmer/shimmer.dart';

/// Skeleton of the item header card.
class StockHistoryHeaderShimmer extends StatelessWidget {
  const StockHistoryHeaderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ShimmerCardFrame(
        child: Column(
          children: [
            Row(
              children: [
                ShimmerBox(
                  width: spacing.s44,
                  height: spacing.s44,
                  borderRadius: BorderRadius.circular(
                    context.dimensions.radius.r10,
                  ),
                ),
                Gap(spacing.s12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 160, height: 16),
                      SizedBox(height: 8),
                      ShimmerBox(width: 220, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            Gap(spacing.s12),
            const Row(
              children: [
                Expanded(child: ShimmerBox(height: 56)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 56)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton of the grouped ledger: two day headings with count rows.
class StockHistoryListShimmer extends StatelessWidget {
  const StockHistoryListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final rows in const [2, 3]) ...[
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBox(width: 130, height: 14),
                ShimmerBox(width: 56, height: 12),
              ],
            ),
            Gap(spacing.s8),
            for (var i = 0; i < rows; i++) ...[
              const StockHistoryRowShimmer(),
              Gap(spacing.s8),
            ],
            Gap(spacing.s8),
          ],
        ],
      ),
    );
  }
}

class StockHistoryRowShimmer extends StatelessWidget {
  const StockHistoryRowShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      padding: EdgeInsets.all(spacing.s12),
      child: Row(
        children: [
          ShimmerBox(
            width: spacing.s36,
            height: spacing.s36,
            borderRadius: BorderRadius.circular(context.dimensions.radius.r10),
          ),
          Gap(spacing.s12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 120, height: 14),
                SizedBox(height: 8),
                ShimmerBox(width: 90, height: 12),
              ],
            ),
          ),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerBox(width: 28, height: 18),
              SizedBox(height: 6),
              ShimmerBox(width: 44, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}
