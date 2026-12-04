import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Calls [onLoadMore] whenever the scroll view below it is within
/// [threshold] pixels of its end, or is too short to scroll at all.
///
/// WHY a listener instead of a ScrollController: it also works for a list
/// that is shrink-wrapped inside a SingleChildScrollView (Extra collection),
/// and it fires when the first page does not fill the screen.
///
/// [onLoadMore] is called often, so it must ignore calls while a page is
/// loading or when there is no next page (the notifiers' `loadMore` do).
class LoadMoreListener extends StatelessWidget {
  const LoadMoreListener({
    super.key,
    required this.onLoadMore,
    required this.child,
    this.threshold = 300,
  });

  final VoidCallback onLoadMore;
  final Widget child;
  final double threshold;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<Notification>(
      onNotification: (notification) {
        final metrics = switch (notification) {
          ScrollNotification(:final metrics, :final depth) =>
            depth == 0 ? metrics : null,
          ScrollMetricsNotification(:final metrics, :final depth) =>
            depth == 0 ? metrics : null,
          _ => null,
        };
        if (metrics != null && metrics.extentAfter < threshold) onLoadMore();

        return false;
      },
      child: child,
    );
  }
}

/// Spinner row shown under a list while more pages remain.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.dimensions.spacing.s16),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
