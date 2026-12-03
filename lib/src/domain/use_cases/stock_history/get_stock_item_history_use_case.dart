import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/stock_history_filters.dart';
import '../../entities/stock_history/stock_history_result_entity.dart';
import '../../repositories/stock_history_repository.dart';
import '../partner_use_case.dart';

final class GetStockItemHistoryUseCase extends PartnerUseCase {
  GetStockItemHistoryUseCase({
    required this.stockHistoryRepository,
    required super.authRepository,
  });

  final StockHistoryRepository stockHistoryRepository;

  Future<Result<StockHistoryResultEntity, Failure>> call(
    StockHistoryFilter filter,
  ) async {
    // WHY: the endpoint is per facility; a user with none has no history.
    if (filter.facilityId == null) return Error(Failure.noAccessibleFacility);
    final partnerId = getPartnerId();
    final result = await stockHistoryRepository.getItemHistory(
      filter.copyWith(partnerId: partnerId),
    );

    return switch (result) {
      Success(:final data?) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('get stock item history')),
    };
  }
}
