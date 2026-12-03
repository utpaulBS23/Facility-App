import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../entities/stock_history/daily_stock_day_entity.dart';
import '../../entities/stock_history/daily_stock_facility_entity.dart';
import '../../entities/stock_history/stock_entry_form_entity.dart';
import '../../entities/stock_history/stock_history_filter.dart';
import '../../entities/stock_history/stock_history_result_entity.dart';
import '../../repositories/stock_history_repository.dart';

final class GetStockItemHistoryUseCase {
  GetStockItemHistoryUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<StockHistoryResultEntity, Failure>> call({
    required int itemId,
    required StockHistoryFilter filter,
  }) => repository.getItemHistory(itemId: itemId, filter: filter);
}

final class GetDailyStockOverviewUseCase {
  GetDailyStockOverviewUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<DailyStockOverviewEntity, Failure>> call() =>
      repository.getDailyStockOverview();
}

final class GetDailyStockDaysUseCase {
  GetDailyStockDaysUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<DailyStockDaysResultEntity, Failure>> call({
    required int facilityId,
    required DailyStockDayFilter filter,
    int page = 1,
  }) => repository.getDailyStockDays(
    facilityId: facilityId,
    filter: filter,
    page: page,
  );
}

final class GetDailyStockDayDetailUseCase {
  GetDailyStockDayDetailUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<DailyStockDayDetailEntity, Failure>> call({
    required int facilityId,
    required DateTime date,
  }) => repository.getDailyStockDayDetail(facilityId: facilityId, date: date);
}

final class GetStockEntryFormUseCase {
  GetStockEntryFormUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<StockEntryFormEntity, Failure>> call({
    required int facilityId,
    required DateTime date,
  }) => repository.getStockEntryForm(facilityId: facilityId, date: date);
}

final class SaveStockEntryUseCase {
  SaveStockEntryUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<void, Failure>> call({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  }) => repository.saveStockEntry(
    facilityId: facilityId,
    date: date,
    consumedByItem: consumedByItem,
  );
}

final class EditStockEntryUseCase {
  EditStockEntryUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<void, Failure>> call({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
    required String reason,
  }) => repository.editStockEntry(
    facilityId: facilityId,
    date: date,
    consumedByItem: consumedByItem,
    reason: reason,
  );
}

final class LockStockDayUseCase {
  LockStockDayUseCase({required this.repository});

  final StockHistoryRepository repository;

  Future<Result<void, Failure>> call({
    required int facilityId,
    required DateTime date,
  }) => repository.lockStockDay(facilityId: facilityId, date: date);
}
