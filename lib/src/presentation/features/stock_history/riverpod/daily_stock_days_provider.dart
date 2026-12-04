import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../../../domain/entities/stock_history/stock_history_filters.dart';

part 'daily_stock_days_provider.g.dart';

/// Which days (all / updated / missing) a facility's days list shows.
@riverpod
class DailyStockDayFilterController extends _$DailyStockDayFilterController {
  @override
  DailyStockDayFilter build(int facilityId) => DailyStockDayFilter.all;

  void select(DailyStockDayFilter filter) => state = filter;
}

/// A facility's days, newest first. Rebuilds when the chip changes; [loadMore]
/// appends the next page.
@riverpod
class DailyStockDays extends _$DailyStockDays {
  bool _loadingMore = false;

  @override
  Future<DailyStockDaysResultEntity> build(int facilityId) async {
    final status = ref.watch(dailyStockDayFilterControllerProvider(facilityId));
    final result = await ref
        .read(getDailyStockDaysUseCaseProvider)
        .call(
          DailyStockDaysQueryFilter(facilityId: facilityId, status: status),
        );

    return switch (result) {
      Success(:final data?) => data,
      Error(:final error) => throw error,
      _ => throw Failure.emptyResponse('get daily stock days'),
    };
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.days.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final result = await ref
          .read(getDailyStockDaysUseCaseProvider)
          .call(
            DailyStockDaysQueryFilter(
              facilityId: facilityId,
              status: ref.read(
                dailyStockDayFilterControllerProvider(facilityId),
              ),
              page: current.days.currentPage + 1,
            ),
          );

      if (!identical(state.valueOrNull, current)) return;
      if (result case Success(:final data?)) {
        state = AsyncValue.data(current.withNextPage(data));
      }
    } finally {
      _loadingMore = false;
    }
  }
}
