import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/daily_stock_day_entity.dart';
import '../../entities/stock_history/stock_history_filters.dart';
import '../../repositories/stock_history_repository.dart';
import '../partner_use_case.dart';

final class GetDailyStockDaysUseCase extends PartnerUseCase {
  GetDailyStockDaysUseCase({
    required this.stockHistoryRepository,
    required super.authRepository,
  });

  final StockHistoryRepository stockHistoryRepository;

  Future<Result<DailyStockDaysResultEntity, Failure>> call(
    DailyStockDaysQueryFilter filter,
  ) async {
    final partnerId = getPartnerId();
    final result = await stockHistoryRepository.getDailyStockDays(
      filter.copyWith(partnerId: partnerId),
    );

    return switch (result) {
      Success(:final data?) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('get daily stock days')),
    };
  }
}
