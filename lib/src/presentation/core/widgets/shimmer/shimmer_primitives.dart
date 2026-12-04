import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../theme/theme.dart';

/// A grey block the skeletons are drawn from.
///
/// WHY it lives in core: every feature kept its own copy of this box; the
/// shared skeletons below are built from this one.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  /// Null stretches to the available width.
  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.color.borderSubtle,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : borderRadius ??
                  BorderRadius.circular(context.dimensions.radius.r4),
      ),
    );
  }
}

/// Animates its [child]'s [ShimmerBox]es with the app's shimmer colors.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.color.borderSubtle,
      highlightColor: context.color.scaffoldBackground,
      child: child,
    );
  }
}

/// [count] copies of a skeleton row in a non-scrolling list — the stand-in for
/// a page's list while its first page loads.
class ShimmerList extends StatelessWidget {
  const ShimmerList({
    super.key,
    required this.itemBuilder,
    this.count = 6,
    this.padding,
    this.gap,
    this.shrinkWrap = false,
  });

  final WidgetBuilder itemBuilder;
  final int count;
  final EdgeInsetsGeometry? padding;

  /// Space between rows; defaults to the 12 the real lists use.
  final double? gap;

  /// True when the list sits inside another scroll view.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return AppShimmer(
      child: ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? EdgeInsets.all(spacing.s16),
        itemCount: count,
        separatorBuilder: (_, _) => SizedBox(height: gap ?? spacing.s12),
        itemBuilder: (context, _) => itemBuilder(context),
      ),
    );
  }
}

/// The bordered white card the app's list items sit in, minus its content.
class ShimmerCardFrame extends StatelessWidget {
  const ShimmerCardFrame({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: context.color.onPrimary,
        border: Border.all(color: context.color.borderSubtle),
        borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
      ),
      child: child,
    );
  }
}
