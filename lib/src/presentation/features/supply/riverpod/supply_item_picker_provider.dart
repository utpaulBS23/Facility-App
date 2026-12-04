import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/common/paginated_list_entity.dart';
import '../../../../domain/entities/stock/facility_stock_balance_entity.dart';
import '../../../../domain/entities/stock/facility_stock_balance_filter.dart';

part 'supply_item_picker_provider.g.dart';

const _pageSize = 20;

/// The items a facility can still request: its stock balance without the
/// healthy (`ok`) ones, 20 rows a page.
///
/// WHY the filter is here: the endpoint's `status` takes one value, so "not
/// ok" cannot be asked for. A page that is all healthy items would show
/// nothing, so [_fetch] keeps reading pages until one adds a row or the
/// list ends.
@riverpod
class SupplyItemPicker extends _$SupplyItemPicker {
  bool _loadingMore = false;

  @override
  Future<PaginatedListEntity<FacilityStockBalanceEntity>> build(
    int facilityId,
  ) {
    return _fetch(
      const PaginatedListEntity<FacilityStockBalanceEntity>.empty(),
    );
  }

  /// Appends the next page. Does nothing while one is loading or at the end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final next = await _fetch(current);
      state = AsyncValue.data(next);
    } on Object {
      // WHY quiet: the next scroll to the end tries again.
    } finally {
      _loadingMore = false;
    }
  }

  Future<PaginatedListEntity<FacilityStockBalanceEntity>> _fetch(
    PaginatedListEntity<FacilityStockBalanceEntity> from,
  ) async {
    final useCase = ref.read(getFacilityStockBalanceUseCaseProvider);
    final items = [...from.items];
    var page = from.items.isEmpty && !from.hasMore ? 1 : from.currentPage + 1;
    var hasMore = true;
    var added = false;

    while (hasMore && !added) {
      final result = await useCase(
        FacilityStockBalanceFilter(
          facilityId: facilityId,
          page: page,
          perPage: _pageSize,
        ),
      );
      final data = switch (result) {
        Success(:final data?) => data,
        Error(:final error) => throw error,
        _ => throw Failure.emptyResponse('get facility stock balance'),
      };
      final visible = data.items.where(
        (item) => item.status != FacilityStockStatus.ok,
      );
      items.addAll(visible);
      added = visible.isNotEmpty;
      hasMore = data.hasMore;
      page = data.currentPage + 1;
    }

    return PaginatedListEntity(
      items: items,
      currentPage: page - 1,
      pageSize: _pageSize,
      totalRecords: items.length,
      hasMore: hasMore,
    );
  }
}
