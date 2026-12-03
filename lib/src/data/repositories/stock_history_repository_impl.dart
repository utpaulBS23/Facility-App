import '../../core/base/failure.dart';
import '../../core/base/result.dart';
import '../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../domain/entities/stock_history/stock_history_filter.dart';
import '../../domain/entities/stock_history/stock_history_result_entity.dart';
import '../../domain/repositories/stock_history_repository.dart';
import '../datasources/stock_history_mock_datasource.dart';

/// Serves stock history from the in-memory mock until the API exists.
///
/// WHY it only talks to a data source: swapping in the real endpoints later
/// replaces [StockHistoryMockDataSource] with a REST-backed one and nothing
/// above this class changes.
final class StockHistoryRepositoryImpl extends StockHistoryRepository {
  StockHistoryRepositoryImpl({required this.source});

  final StockHistoryMockDataSource source;

  @override
  Future<Result<StockHistoryResultEntity, Failure>> getItemHistory({
    required int itemId,
    required StockHistoryFilter filter,
  }) => asyncGuard(() => source.getItemHistory(itemId: itemId, filter: filter));

  @override
  Future<Result<DailyStockOverviewEntity, Failure>> getDailyStockOverview() =>
      asyncGuard(source.getDailyStockOverview);

  @override
  Future<Result<DailyStockDaysResultEntity, Failure>> getDailyStockDays({
    required int facilityId,
    required DailyStockDayFilter filter,
    int page = 1,
  }) => asyncGuard(
    () => source.getDailyStockDays(
      facilityId: facilityId,
      filter: filter,
      page: page,
    ),
  );

  @override
  Future<Result<DailyStockDayDetailEntity, Failure>> getDailyStockDayDetail({
    required int facilityId,
    required DateTime date,
  }) => asyncGuard(
    () => source.getDailyStockDayDetail(facilityId: facilityId, date: date),
  );

  @override
  Future<Result<StockEntryFormEntity, Failure>> getStockEntryForm({
    required int facilityId,
    required DateTime date,
  }) => asyncGuard(
    () => source.getStockEntryForm(facilityId: facilityId, date: date),
  );

  @override
  Future<Result<void, Failure>> saveStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  }) => asyncGuard(
    () => source.saveStockEntry(
      facilityId: facilityId,
      date: date,
      consumedByItem: consumedByItem,
    ),
  );

  @override
  Future<Result<void, Failure>> editStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
    required String reason,
  }) async {
    final edited = await source.editStockEntry(
      facilityId: facilityId,
      date: date,
      consumedByItem: consumedByItem,
    );

    // WHY: a locked day is the one expected refusal; it reads as "not allowed".
    return edited ? const Success() : Error(Failure.permissionDenied);
  }

  @override
  Future<Result<void, Failure>> lockStockDay({
    required int facilityId,
    required DateTime date,
  }) async {
    final locked = await source.lockStockDay(
      facilityId: facilityId,
      date: date,
    );

    return locked ? const Success() : Error(Failure.permissionDenied);
  }
}
