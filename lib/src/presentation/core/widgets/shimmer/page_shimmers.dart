import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../theme/theme.dart';
import 'shimmer_primitives.dart';

/// A row of [count] summary tiles (counts / totals) above a list.
class StatTilesShimmer extends StatelessWidget {
  const StatTilesShimmer({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) Gap(spacing.s12),
          Expanded(
            child: ShimmerCardFrame(
              padding: EdgeInsets.all(spacing.s12),
              child: Column(
                children: [
                  ShimmerBox(width: spacing.s32, height: spacing.s24),
                  Gap(spacing.s8),
                  ShimmerBox(width: spacing.s56, height: spacing.s12),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The attendance summary: one bordered card holding [count] tinted tiles
/// (count over label), as `_AttendanceStatsCard` draws it.
class SummaryCardShimmer extends StatelessWidget {
  const SummaryCardShimmer({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      padding: EdgeInsets.all(spacing.s8),
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) Gap(spacing.s6),
            Expanded(
              child: ShimmerBox(
                height: spacing.s56 + spacing.s8,
                borderRadius: BorderRadius.circular(radius.r10),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A list page's whole body: an optional [header] (summary tiles), then
/// [count] skeleton rows built by [itemBuilder].
class ListPageShimmer extends StatelessWidget {
  const ListPageShimmer({
    super.key,
    required this.itemBuilder,
    this.count = 6,
    this.header,
    this.padding,
    this.shrinkWrap = false,
  });

  final WidgetBuilder itemBuilder;
  final int count;
  final Widget? header;
  final EdgeInsetsGeometry? padding;

  /// True when placed inside another scroll view.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ListView(
        shrinkWrap: shrinkWrap,
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.all(spacing.s16),
        children: [
          if (header != null) ...[header!, Gap(spacing.s16)],
          for (var i = 0; i < count; i++) ...[
            if (i > 0) Gap(spacing.s12),
            itemBuilder(context),
          ],
        ],
      ),
    );
  }
}

/// A detail page's body: a summary card, then [sections] cards of label/value
/// rows.
class DetailPageShimmer extends StatelessWidget {
  const DetailPageShimmer({super.key, this.sections = 2, this.rows = 4});

  final int sections;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.s16),
        children: [
          ShimmerCardFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: spacing.s200, height: spacing.s24),
                    ShimmerBox(
                      width: spacing.s80,
                      height: spacing.s24,
                      borderRadius: BorderRadius.circular(radius.r20),
                    ),
                  ],
                ),
                Gap(spacing.s12),
                ShimmerBox(width: spacing.s120, height: spacing.s12),
              ],
            ),
          ),
          for (var s = 0; s < sections; s++) ...[
            Gap(spacing.s16),
            ShimmerCardFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: spacing.s120, height: spacing.s16),
                  for (var r = 0; r < rows; r++) ...[
                    Gap(spacing.s16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: spacing.s80, height: spacing.s12),
                        ShimmerBox(width: spacing.s120, height: spacing.s12),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
