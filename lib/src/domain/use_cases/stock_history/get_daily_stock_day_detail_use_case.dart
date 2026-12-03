import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../entities/stock_history/stock_history_payloads.dart';
import '../../repositories/stock_history_repository.dart';
import '../partner_use_case.dart';

final class GetDailyStockDayDetailUseCase extends PartnerUseCase {
  GetDailyStockDayDetailUseCase({
    required this.stockHistoryRepository,
    required super.authRepository,
  });

  final StockHistoryRepository stockHistoryRepository;

  Future<Result<DailyStockDayDetailEntity, Failure>> call(
    StockDayRequestEntity request,
  ) async {
    final partnerId = getPartnerId();
    final result = await stockHistoryRepository.getDailyStockDayDetail(
      request.copyWith(partnerId: partnerId),
    );

    return switch (result) {
      Success(:final data?) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('get daily stock day detail')),
    };
  }
}
