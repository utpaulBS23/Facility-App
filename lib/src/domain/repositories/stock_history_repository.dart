import '../../core/base/failure.dart';
import '../../core/base/repository.dart';
import '../../core/base/result.dart';
import '../entities/stock_history/daily_stock_day_detail_entity.dart';
import '../entities/stock_history/daily_stock_day_entity.dart';
import '../entities/stock_history/daily_stock_facility_entity.dart';
import '../entities/stock_history/stock_entry_form_entity.dart';
import '../entities/stock_history/stock_history_filter.dart';
import '../entities/stock_history/stock_history_result_entity.dart';

abstract base class StockHistoryRepository extends Repository {
  /// One page of an item's count history, newest day first.
  Future<Result<StockHistoryResultEntity, Failure>> getItemHistory({
    required int itemId,
    required StockHistoryFilter filter,
  });

  /// The supervisor's facilities with how current each one's stock is.
  Future<Result<DailyStockOverviewEntity, Failure>> getDailyStockOverview();

  /// One page of a facility's days, newest first.
  Future<Result<DailyStockDaysResultEntity, Failure>> getDailyStockDays({
    required int facilityId,
    required DailyStockDayFilter filter,
    int page = 1,
  });

  Future<Result<DailyStockDayDetailEntity, Failure>> getDailyStockDayDetail({
    required int facilityId,
    required DateTime date,
  });

  /// The items to count for [date], and which days already have an entry.
  Future<Result<StockEntryFormEntity, Failure>> getStockEntryForm({
    required int facilityId,
    required DateTime date,
  });

  Future<Result<void, Failure>> saveStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  });

  /// Changes a saved day. A reason is required so the history can explain it.
  Future<Result<void, Failure>> editStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
    required String reason,
  });

  Future<Result<void, Failure>> lockStockDay({
    required int facilityId,
    required DateTime date,
  });
}
