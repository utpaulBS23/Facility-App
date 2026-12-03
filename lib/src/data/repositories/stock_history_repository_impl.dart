import '../../core/base/failure.dart';
import '../../core/base/result.dart';
import '../../core/utils/api_date.dart';
import '../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../domain/entities/stock_history/stock_history_filters.dart';
import '../../domain/entities/stock_history/stock_history_payloads.dart';
import '../../domain/entities/stock_history/stock_history_result_entity.dart';
import '../../domain/repositories/stock_history_repository.dart';
import '../extension/stock_history_mapper.dart';
import '../models/stock_history/stock_day_detail_model.dart';
import '../models/stock_history/stock_day_facility_model.dart';
import '../models/stock_history/stock_day_model.dart';
import '../models/stock_history/stock_history_model.dart';
import '../services/network/rest_client.dart';

final class StockHistoryRepositoryImpl extends StockHistoryRepository {
  StockHistoryRepositoryImpl({required this.remote});

  final RestClient remote;

  @override
  Future<Result<StockHistoryResultEntity, Failure>> getItemHistory(
    StockHistoryFilter filter,
  ) {
    return asyncGuard(() async {
      final response = await remote.getFacilityStockHistory(
        partnerId: filter.partnerId!,
        facilityId: filter.facilityId!,
        stockItemId: filter.itemId,
        from: filter.from == null ? null : ApiDate.date(filter.from!),
        to: filter.to == null ? null : ApiDate.date(filter.to!),
        page: filter.page,
        perPage: filter.perPage,
      );
      final model = StockHistoryResponseModel.fromJson(response.data);

      return model.toEntity();
    });
  }

  @override
  Future<Result<DailyStockOverviewEntity, Failure>> getDailyStockOverview(
    DailyStockFacilitiesFilter filter,
  ) {
    return asyncGuard(() async {
      final response = await remote.getStockDayFacilities(
        partnerId: filter.partnerId!,
        page: filter.page,
        perPage: filter.perPage,
      );
      final model = StockDayFacilityListResponseModel.fromJson(response.data);

      return model.toEntity();
    });
  }

  @override
  Future<Result<DailyStockDaysResultEntity, Failure>> getDailyStockDays(
    DailyStockDaysQueryFilter filter,
  ) {
    return asyncGuard(() async {
      final response = await remote.getStockDays(
        partnerId: filter.partnerId!,
        facilityId: filter.facilityId,
        status: filter.status.name,
        from: filter.from == null ? null : ApiDate.date(filter.from!),
        to: filter.to == null ? null : ApiDate.date(filter.to!),
        page: filter.page,
        perPage: filter.perPage,
      );
      final model = StockDayListResponseModel.fromJson(response.data);

      return model.toEntity();
    });
  }

  @override
  Future<Result<DailyStockDayDetailEntity, Failure>> getDailyStockDayDetail(
    StockDayRequestEntity request,
  ) {
    return asyncGuard(() async {
      final detail = await _fetchDay(request);

      return detail.toEntity();
    });
  }

  @override
  Future<Result<StockEntryFormEntity, Failure>> getStockEntryForm(
    StockDayRequestEntity request,
  ) {
    return asyncGuard(() async {
      final detail = await _fetchDay(request);
      // WHY a second call: the days that already have an entry (the calendar
      // dots) only come with the days list summary.
      final daysResponse = await remote.getStockDays(
        partnerId: request.partnerId!,
        facilityId: request.facilityId,
        page: 1,
        perPage: 1,
      );
      final days = StockDayListResponseModel.fromJson(daysResponse.data);
      final filled = {
        for (final raw in days.summary?.entryDates ?? const <String>[])
          ApiDate.parseDate(raw),
      };

      return detail.toFormEntity(filled);
    });
  }

  @override
  Future<Result<void, Failure>> saveStockDay(
    SaveStockDayRequestEntity request,
  ) {
    return asyncGuard(() async {
      await remote.saveStockDay(
        partnerId: request.partnerId!,
        date: ApiDate.date(request.date),
        body: request.toBody(),
      );
    });
  }

  @override
  Future<Result<void, Failure>> lockStockDay(StockDayRequestEntity request) {
    return asyncGuard(() async {
      await remote.lockStockDay(
        partnerId: request.partnerId!,
        date: ApiDate.date(request.date),
        body: request.toBody(),
      );
    });
  }

  Future<StockDayDetailModel> _fetchDay(StockDayRequestEntity request) async {
    final response = await remote.getStockDayDetails(
      partnerId: request.partnerId!,
      date: ApiDate.date(request.date),
      facilityId: request.facilityId,
    );

    return StockDayDetailResponseModel.fromJson(response.data).data;
  }
}
