import '../../core/base/failure.dart';
import '../../core/base/repository.dart';
import '../../core/base/result.dart';
import '../entities/stock_history/daily_stock_day_detail_entity.dart';
import '../entities/stock_history/daily_stock_day_entity.dart';
import '../entities/stock_history/daily_stock_facility_entity.dart';
import '../entities/stock_history/stock_entry_form_entity.dart';
import '../entities/stock_history/stock_history_filters.dart';
import '../entities/stock_history/stock_history_payloads.dart';
import '../entities/stock_history/stock_history_result_entity.dart';

abstract base class StockHistoryRepository extends Repository {
  /// One page of an item's count history, newest day first.
  Future<Result<StockHistoryResultEntity, Failure>> getItemHistory(
    StockHistoryFilter filter,
  );

  /// The supervisor's facilities with how current each one's stock is.
  Future<Result<DailyStockOverviewEntity, Failure>> getDailyStockOverview(
    DailyStockFacilitiesFilter filter,
  );

  /// One page of a facility's days, newest first.
  Future<Result<DailyStockDaysResultEntity, Failure>> getDailyStockDays(
    DailyStockDaysQueryFilter filter,
  );

  Future<Result<DailyStockDayDetailEntity, Failure>> getDailyStockDayDetail(
    StockDayRequestEntity request,
  );

  /// The items to count for a day, and which days already have an entry.
  Future<Result<StockEntryFormEntity, Failure>> getStockEntryForm(
    StockDayRequestEntity request,
  );

  /// Adds the day's entry, or edits it when the request carries a reason.
  Future<Result<void, Failure>> saveStockDay(SaveStockDayRequestEntity request);

  Future<Result<void, Failure>> lockStockDay(StockDayRequestEntity request);
}
