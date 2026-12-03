import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../../domain/entities/stock_history/stock_history_filters.dart';
import '../../../../domain/entities/stock_history/stock_history_result_entity.dart';

part 'stock_history_provider.g.dart';

/// The date scope the ledger of one item is showing.
@riverpod
class StockHistoryFilterController extends _$StockHistoryFilterController {
  @override
  StockHistoryFilter build(int itemId) {
    // WHY the session: the user's facilities come from login. The history
    // endpoint needs one, so take the primary facility, else the first.
    final facilities =
        ref.watch(userSessionProvider)?.accessibleFacilities ?? const [];
    final facility =
        facilities.where((f) => f.isPrimary).firstOrNull ??
        facilities.firstOrNull;

    return StockHistoryFilter(facilityId: facility?.id, itemId: itemId);
  }

  void apply(StockHistoryFilter filter) => state = filter;
}

/// One item's count history. Rebuilds (and so shows its shimmer) whenever the
/// date scope changes; [loadMore] appends the next page.
@riverpod
class StockHistory extends _$StockHistory {
  bool _loadingMore = false;

  @override
  Future<StockHistoryResultEntity> build(int itemId) async {
    final filter = ref.watch(stockHistoryFilterControllerProvider(itemId));
    final result = await ref
        .read(getStockItemHistoryUseCaseProvider)
        .call(filter);

    return switch (result) {
      Success(:final data?) => data,
      Error(:final error) => throw error,
      _ => throw Failure.emptyResponse('get stock history'),
    };
  }

  /// Appends the next page. Does nothing while one is loading or at the end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.entries.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final filter = ref
          .read(stockHistoryFilterControllerProvider(itemId))
          .copyWith(page: current.entries.currentPage + 1);
      final result = await ref
          .read(getStockItemHistoryUseCaseProvider)
          .call(filter);

      // WHY identical check: a scope change while this page was in flight
      // must not get the old scope's page appended.
      if (!identical(state.valueOrNull, current)) return;
      // WHY quiet on error: the next scroll to the end tries again.
      if (result case Success(:final data?)) {
        state = AsyncValue.data(current.withNextPage(data));
      }
    } finally {
      _loadingMore = false;
    }
  }
}
