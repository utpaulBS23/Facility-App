import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/stock_history_payloads.dart';
import '../../repositories/stock_history_repository.dart';
import '../partner_use_case.dart';

final class LockStockDayUseCase extends PartnerUseCase {
  LockStockDayUseCase({
    required this.stockHistoryRepository,
    required super.authRepository,
  });

  final StockHistoryRepository stockHistoryRepository;

  Future<Result<void, Failure>> call(StockDayRequestEntity request) async {
    final partnerId = getPartnerId();
    final result = await stockHistoryRepository.lockStockDay(
      request.copyWith(partnerId: partnerId),
    );

    return switch (result) {
      Success() => const Success(),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('lock stock day')),
    };
  }
}
