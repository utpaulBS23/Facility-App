import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/stock_history/stock_history_entry_entity.dart';
import '../../../../domain/entities/stock_history/stock_history_filters.dart';
import '../../../../domain/entities/stock_history/stock_history_result_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/load_more.dart';
import '../riverpod/stock_history_provider.dart';
import '../sheets/date_range_sheet.dart';
import '../widgets/stock_history_entry_tile.dart';
import '../widgets/stock_history_filter_bar.dart';
import '../widgets/stock_history_header_card.dart';
import '../widgets/stock_history_shimmer.dart';

/// The count history of one stock item, grouped by day.
class StockHistoryPage extends ConsumerWidget {
  const StockHistoryPage({
    super.key,
    required this.facilityId,
    required this.itemId,
  });

  final int facilityId;
  final int itemId;

  Future<void> _openRange(
    BuildContext context,
    WidgetRef ref,
    StockHistoryFilter filter,
    StockHistoryResultEntity data,
  ) async {
    final next = await showDateRangeSheet(
      context,
      initial: filter,
      countsByDay: data.countsByDay,
    );
    if (next == null) return;
    ref
        .read(stockHistoryFilterControllerProvider(facilityId, itemId).notifier)
        .apply(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final historyAsync = ref.watch(stockHistoryProvider(facilityId, itemId));
    final filter = ref.watch(
      stockHistoryFilterControllerProvider(facilityId, itemId),
    );
    // WHY valueOrNull: while the scope changes the previous page stays, so only
    // the list is swapped for its shimmer and the controls do not flicker.
    final data = historyAsync.valueOrNull;

    final Widget body;
    if (historyAsync.hasError && data == null) {
      body = AppErrorWidget(
        message: historyAsync.error!.localizedMessage(context),
        onRetry: () => ref.invalidate(stockHistoryProvider(facilityId, itemId)),
      );
    } else if (data == null) {
      body = ListView(
        padding: EdgeInsets.all(spacing.s16),
        children: [
          const StockHistoryHeaderShimmer(),
          Gap(spacing.s16),
          const StockHistoryListShimmer(),
        ],
      );
    } else {
      body = _StockHistoryBody(
        data: data,
        filter: filter,
        isReloading: historyAsync.isLoading,
        onOpenRange: () => _openRange(context, ref, filter, data),
        onPreset: (range) => ref
            .read(
              stockHistoryFilterControllerProvider(facilityId, itemId).notifier,
            )
            .apply(filter.withRange(range)),
        onLoadMore: () => ref
            .read(stockHistoryProvider(facilityId, itemId).notifier)
            .loadMore(),
      );
    }

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(title: context.locale.stockHistory),
      body: body,
    );
  }
}

class _StockHistoryBody extends StatelessWidget {
  const _StockHistoryBody({
    required this.data,
    required this.filter,
    required this.isReloading,
    required this.onOpenRange,
    required this.onPreset,
    required this.onLoadMore,
  });

  final StockHistoryResultEntity data;
  final StockHistoryFilter filter;
  final bool isReloading;
  final VoidCallback onOpenRange;
  final ValueChanged<StockHistoryRange> onPreset;
  final VoidCallback onLoadMore;

  /// Entries are newest first, so a day's entries are neighbours.
  List<({DateTime day, List<StockHistoryEntryEntity> entries})> _groups() {
    final groups = <({DateTime day, List<StockHistoryEntryEntity> entries})>[];
    for (final entry in data.entries.items) {
      if (groups.isNotEmpty && groups.last.day == entry.day) {
        groups.last.entries.add(entry);
      } else {
        groups.add((day: entry.day, entries: [entry]));
      }
    }

    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final groups = _groups();
    final total = data.countsLogged;

    return LoadMoreListener(
      onLoadMore: onLoadMore,
      child: ListView(
        padding: EdgeInsets.all(spacing.s16),
        children: [
          StockHistoryHeaderCard(item: data.item),
          Gap(spacing.s16),
          StockHistoryFilterBar(
            filter: filter,
            totalCounts: total,
            onOpenRange: onOpenRange,
            onPreset: onPreset,
          ),
          Gap(spacing.s12),
          if (isReloading)
            const StockHistoryListShimmer()
          else ...[
            Text(
              context.locale.stockCountsShowing(data.entries.totalRecords),
              style: context.textStyle.bodySmall.copyWith(
                color: color.text.secondary,
              ),
            ),
            Gap(spacing.s12),
            if (groups.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.s32),
                child: Center(
                  child: Text(
                    context.locale.stockNoCounts,
                    style: context.textStyle.bodyMedium.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ),
              ),
            for (final group in groups) ...[
              StockHistoryDayHeader(
                day: group.day,
                count: group.entries.length,
              ),
              Gap(spacing.s8),
              for (final entry in group.entries) ...[
                StockHistoryEntryTile(entry: entry),
                Gap(spacing.s8),
              ],
              Gap(spacing.s8),
            ],
            if (data.entries.hasMore) const LoadMoreFooter(),
          ],
        ],
      ),
    );
  }
}
