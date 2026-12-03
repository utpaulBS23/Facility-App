import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/shimmer/shimmer.dart';

/// Skeleton of the facilities page: the two tiles and four facility cards.
class DailyStockFacilitiesShimmer extends StatelessWidget {
  const DailyStockFacilitiesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.s16),
        children: [
          const Row(
            children: [
              Expanded(child: ShimmerBox(height: 64)),
              SizedBox(width: 12),
              Expanded(child: ShimmerBox(height: 64)),
            ],
          ),
          Gap(spacing.s16),
          const ShimmerBox(width: 120, height: 14),
          Gap(spacing.s12),
          for (var i = 0; i < 4; i++) ...[
            ShimmerCardFrame(
              padding: EdgeInsets.all(spacing.s12),
              child: Column(
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: spacing.s40, height: spacing.s40),
                      Gap(spacing.s12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(width: 170, height: 14),
                            SizedBox(height: 8),
                            ShimmerBox(width: 220, height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(spacing.s12),
                  const ShimmerBox(height: 52),
                ],
              ),
            ),
            Gap(spacing.s12),
          ],
        ],
      ),
    );
  }
}

/// Skeleton of one day row in the days list.
class DailyStockDayRowShimmer extends StatelessWidget {
  const DailyStockDayRowShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      padding: EdgeInsets.all(spacing.s12),
      child: Row(
        children: [
          ShimmerBox(width: spacing.s44, height: spacing.s44),
          Gap(spacing.s12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 80, height: 12),
                SizedBox(height: 8),
                ShimmerBox(width: 130, height: 14),
                SizedBox(height: 8),
                ShimmerBox(width: 180, height: 12),
              ],
            ),
          ),
          const ShimmerBox(width: 32, height: 20),
        ],
      ),
    );
  }
}

/// Skeleton of the days page body: the filter chips and the day rows.
class DailyStockDaysShimmer extends StatelessWidget {
  const DailyStockDaysShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: Column(
        children: [
          for (var i = 0; i < 5; i++) ...[
            const DailyStockDayRowShimmer(),
            Gap(spacing.s12),
          ],
        ],
      ),
    );
  }
}

/// Skeleton of the day detail page: summary card and the item table.
class DailyStockDayDetailShimmer extends StatelessWidget {
  const DailyStockDayDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.s16),
        children: [
          ShimmerCardFrame(
            child: Row(
              children: [
                ShimmerBox(
                  width: spacing.s44,
                  height: spacing.s44,
                  shape: BoxShape.circle,
                ),
                Gap(spacing.s12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 130, height: 12),
                      SizedBox(height: 8),
                      ShimmerBox(width: 110, height: 14),
                      SizedBox(height: 8),
                      ShimmerBox(width: 90, height: 12),
                    ],
                  ),
                ),
                const ShimmerBox(width: 40, height: 28),
              ],
            ),
          ),
          Gap(spacing.s16),
          ShimmerCardFrame(
            child: Column(
              children: [
                for (var i = 0; i < 6; i++) ...[
                  const Row(
                    children: [
                      Expanded(child: ShimmerBox(height: 14)),
                      SizedBox(width: 24),
                      ShimmerBox(width: 56, height: 14),
                      SizedBox(width: 24),
                      ShimmerBox(width: 24, height: 14),
                    ],
                  ),
                  Gap(spacing.s16),
                ],
              ],
            ),
          ),
          Gap(spacing.s16),
          const ShimmerBox(height: 44),
        ],
      ),
    );
  }
}

/// Skeleton of the stock entry form: the facility/date card and item cards.
class StockEntryShimmer extends StatelessWidget {
  const StockEntryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.s16),
        children: [
          const ShimmerBox(height: 120),
          Gap(spacing.s16),
          for (var i = 0; i < 4; i++) ...[
            ShimmerCardFrame(
              padding: EdgeInsets.all(spacing.s12),
              child: const Column(
                children: [
                  Row(
                    children: [
                      ShimmerBox(width: 36, height: 36),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(width: 130, height: 14),
                            SizedBox(height: 8),
                            ShimmerBox(width: 70, height: 12),
                          ],
                        ),
                      ),
                      ShimmerBox(width: 48, height: 24),
                    ],
                  ),
                  SizedBox(height: 12),
                  ShimmerBox(height: 40),
                ],
              ),
            ),
            Gap(spacing.s12),
          ],
        ],
      ),
    );
  }
}
