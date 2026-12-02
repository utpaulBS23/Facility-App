import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../theme/theme.dart';
import 'shimmer_primitives.dart';

// Skeletons for the list items the app repeats. Each mirrors the padding, line
// count and rough line widths of the card it stands in for, so the list does
// not jump when the data lands. Place them inside a ShimmerList.

/// Attendance / supervisor-attendance row: name + place, date, time chips.
class AttendanceItemShimmer extends StatelessWidget {
  const AttendanceItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.s12,
        vertical: spacing.s14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: spacing.s200, height: spacing.s16),
          Gap(spacing.s4),
          ShimmerBox(width: spacing.s120, height: spacing.s12),
          Gap(spacing.s10),
          ShimmerBox(width: spacing.s120, height: spacing.s12),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s200, height: spacing.s12),
        ],
      ),
    );
  }
}

/// Attendant row on the Attendance tab: status icon square, name + status tag,
/// facility and shift lines.
class AttendantItemShimmer extends StatelessWidget {
  const AttendantItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.s12,
        vertical: spacing.s14,
      ),
      child: Row(
        children: [
          ShimmerBox(
            width: spacing.s40,
            height: spacing.s40,
            borderRadius: BorderRadius.circular(radius.r10),
          ),
          Gap(spacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerBox(width: spacing.s120, height: spacing.s16),
                    Gap(spacing.s8),
                    ShimmerBox(
                      width: spacing.s56,
                      height: spacing.s20,
                      borderRadius: BorderRadius.circular(radius.r20),
                    ),
                  ],
                ),
                Gap(spacing.s6),
                ShimmerBox(width: spacing.s200, height: spacing.s12),
                Gap(spacing.s6),
                ShimmerBox(width: spacing.s120, height: spacing.s12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Visit row: status chips, title, two info lines.
class VisitItemShimmer extends StatelessWidget {
  const VisitItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerBox(width: spacing.s80, height: spacing.s12),
              Gap(spacing.s8),
              ShimmerBox(width: spacing.s80, height: spacing.s12),
              Gap(spacing.s8),
              ShimmerBox(width: spacing.s80, height: spacing.s12),
            ],
          ),
          Gap(spacing.s12),
          ShimmerBox(width: spacing.s200, height: spacing.s20),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s200, height: spacing.s12),
          Gap(spacing.s6),
          ShimmerBox(width: spacing.s120, height: spacing.s12),
        ],
      ),
    );
  }
}

/// Task row: accent bar, title + status pill, priority, three info lines and
/// the assignee.
class TaskItemShimmer extends StatelessWidget {
  const TaskItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: context.color.borderSubtle),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: context.color.borderSubtle),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(spacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBox(width: spacing.s200, height: spacing.s16),
                        ShimmerBox(
                          width: spacing.s80,
                          height: spacing.s24,
                          borderRadius: BorderRadius.circular(radius.r20),
                        ),
                      ],
                    ),
                    Gap(spacing.s8),
                    ShimmerBox(width: spacing.s80, height: spacing.s12),
                    Gap(spacing.s12),
                    ShimmerBox(width: spacing.s200, height: spacing.s12),
                    Gap(spacing.s4),
                    ShimmerBox(width: spacing.s200, height: spacing.s12),
                    Gap(spacing.s4),
                    ShimmerBox(width: spacing.s120, height: spacing.s12),
                    Gap(spacing.s12),
                    Row(
                      children: [
                        ShimmerBox(
                          width: spacing.s24,
                          height: spacing.s24,
                          shape: BoxShape.circle,
                        ),
                        Gap(spacing.s8),
                        ShimmerBox(width: spacing.s120, height: spacing.s12),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Roster row: facility + pill, week range, active days, progress.
class RosterItemShimmer extends StatelessWidget {
  const RosterItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: spacing.s200, height: spacing.s20),
              ShimmerBox(
                width: spacing.s56,
                height: spacing.s24,
                borderRadius: BorderRadius.circular(radius.r20),
              ),
            ],
          ),
          Gap(spacing.s4),
          ShimmerBox(width: spacing.s200, height: spacing.s20),
          Gap(spacing.s12),
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) Gap(spacing.s8),
                ShimmerBox(
                  width: spacing.s32,
                  height: spacing.s32,
                  shape: BoxShape.circle,
                ),
              ],
            ],
          ),
          Gap(spacing.s12),
          Row(
            children: [
              ShimmerBox(
                width: spacing.s56,
                height: spacing.s24,
                borderRadius: BorderRadius.circular(radius.r20),
              ),
              Gap(spacing.s12),
              Expanded(child: ShimmerBox(height: spacing.s6)),
              Gap(spacing.s8),
              ShimmerBox(width: spacing.s32, height: spacing.s12),
            ],
          ),
        ],
      ),
    );
  }
}

/// Travel-expense row: destination + status, date/time, route lines.
class TravelExpenseItemShimmer extends StatelessWidget {
  const TravelExpenseItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBox(width: spacing.s200, height: spacing.s20),
              ShimmerBox(
                width: spacing.s80,
                height: spacing.s20,
                borderRadius: BorderRadius.circular(radius.r20),
              ),
            ],
          ),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s200, height: spacing.s12),
          Gap(spacing.s12),
          ShimmerBox(width: spacing.s120, height: spacing.s12),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s200, height: spacing.s12),
        ],
      ),
    );
  }
}

/// Shift slot card: status tag, time range, facility / supervisor / address
/// lines, and the assigned-staff strip.
class SlotItemShimmer extends StatelessWidget {
  const SlotItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: spacing.s80,
            height: spacing.s20,
            borderRadius: BorderRadius.circular(radius.r20),
          ),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s200, height: spacing.s20),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s120, height: spacing.s14),
          Gap(spacing.s8),
          ShimmerBox(width: spacing.s120, height: spacing.s12),
          Gap(spacing.s6),
          ShimmerBox(width: spacing.s200, height: spacing.s12),
          Gap(spacing.s12),
          Row(
            children: [
              ShimmerBox(
                width: spacing.s32,
                height: spacing.s32,
                shape: BoxShape.circle,
              ),
              Gap(spacing.s8),
              ShimmerBox(width: spacing.s120, height: spacing.s12),
            ],
          ),
        ],
      ),
    );
  }
}

/// Update-stock card: item icon and name, then the quantity field.
class StockCountItemShimmer extends StatelessWidget {
  const StockCountItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;

    return ShimmerCardFrame(
      child: Column(
        children: [
          Row(
            children: [
              ShimmerBox(
                width: spacing.s40,
                height: spacing.s40,
                borderRadius: BorderRadius.circular(radius.r12),
              ),
              Gap(spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: spacing.s200, height: spacing.s16),
                    Gap(spacing.s4),
                    ShimmerBox(width: spacing.s120, height: spacing.s12),
                  ],
                ),
              ),
            ],
          ),
          Gap(spacing.s16),
          ShimmerBox(
            height: spacing.s48,
            borderRadius: BorderRadius.circular(radius.r10),
          ),
        ],
      ),
    );
  }
}

/// Staff picker row: avatar and two lines.
class StaffTileShimmer extends StatelessWidget {
  const StaffTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      child: Row(
        children: [
          ShimmerBox(
            width: spacing.s44,
            height: spacing.s44,
            shape: BoxShape.circle,
          ),
          Gap(spacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: spacing.s200, height: spacing.s16),
                Gap(spacing.s4),
                ShimmerBox(width: spacing.s120, height: spacing.s12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A simple two-line row in a bordered card — settings rows, balance rows and
/// other items that are just a title over a detail line.
class TwoLineItemShimmer extends StatelessWidget {
  const TwoLineItemShimmer({super.key, this.trailing = true});

  /// Adds a short value block on the right.
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ShimmerCardFrame(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: spacing.s200, height: spacing.s16),
                Gap(spacing.s8),
                ShimmerBox(width: spacing.s120, height: spacing.s12),
              ],
            ),
          ),
          if (trailing) ShimmerBox(width: spacing.s56, height: spacing.s24),
        ],
      ),
    );
  }
}
