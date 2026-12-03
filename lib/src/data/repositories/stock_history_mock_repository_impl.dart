import '../../core/base/failure.dart';
import '../../core/base/result.dart';
import '../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../domain/entities/stock_history/stock_history_filters.dart';
import '../../domain/entities/stock_history/stock_history_payloads.dart';
import '../../domain/entities/stock_history/stock_history_result_entity.dart';
import '../../domain/repositories/stock_history_repository.dart';
import '../datasources/stock_history_mock_datasource.dart';

/// Serves stock history from the in-memory mock; the REST-backed
/// [StockHistoryRepositoryImpl] replaces it once the screens move to the API.
final class StockHistoryMockRepositoryImpl extends StockHistoryRepository {
  StockHistoryMockRepositoryImpl({required this.source});

  final StockHistoryMockDataSource source;

  @override
  Future<Result<StockHistoryResultEntity, Failure>> getItemHistory(
    StockHistoryFilter filter,
  ) => asyncGuard(
    () => source.getItemHistory(itemId: filter.itemId, filter: filter),
  );

  @override
  Future<Result<DailyStockOverviewEntity, Failure>> getDailyStockOverview(
    DailyStockFacilitiesFilter filter,
  ) => asyncGuard(source.getDailyStockOverview);

  @override
  Future<Result<DailyStockDaysResultEntity, Failure>> getDailyStockDays(
    DailyStockDaysQueryFilter filter,
  ) => asyncGuard(
    () => source.getDailyStockDays(
      facilityId: filter.facilityId,
      filter: filter.status,
      page: filter.page,
    ),
  );

  @override
  Future<Result<DailyStockDayDetailEntity, Failure>> getDailyStockDayDetail(
    StockDayRequestEntity request,
  ) => asyncGuard(
    () => source.getDailyStockDayDetail(
      facilityId: request.facilityId,
      date: request.date,
    ),
  );

  @override
  Future<Result<StockEntryFormEntity, Failure>> getStockEntryForm(
    StockDayRequestEntity request,
  ) => asyncGuard(
    () => source.getStockEntryForm(
      facilityId: request.facilityId,
      date: request.date,
    ),
  );

  @override
  Future<Result<void, Failure>> saveStockDay(
    SaveStockDayRequestEntity request,
  ) async {
    if (request.reason == null) {
      return asyncGuard(
        () => source.saveStockEntry(
          facilityId: request.facilityId,
          date: request.date,
          consumedByItem: request.consumedByItem,
        ),
      );
    }
    final edited = await source.editStockEntry(
      facilityId: request.facilityId,
      date: request.date,
      consumedByItem: request.consumedByItem,
    );

    // WHY: a locked day is the one expected refusal; it reads as "not allowed".
    return edited ? const Success() : Error(Failure.permissionDenied);
  }

  @override
  Future<Result<void, Failure>> lockStockDay(
    StockDayRequestEntity request,
  ) async {
    final locked = await source.lockStockDay(
      facilityId: request.facilityId,
      date: request.date,
    );

    return locked ? const Success() : Error(Failure.permissionDenied);
  }
}
