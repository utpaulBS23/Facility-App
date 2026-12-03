import '../../../core/base/failure.dart';
import '../../../core/base/result.dart';
import '../../entities/stock_history/stock_history_payloads.dart';
import '../../repositories/stock_history_repository.dart';
import '../partner_use_case.dart';

final class SaveStockDayUseCase extends PartnerUseCase {
  SaveStockDayUseCase({
    required this.stockHistoryRepository,
    required super.authRepository,
  });

  final StockHistoryRepository stockHistoryRepository;

  Future<Result<void, Failure>> call(SaveStockDayRequestEntity request) async {
    final partnerId = getPartnerId();
    final result = await stockHistoryRepository.saveStockDay(
      request.copyWith(partnerId: partnerId),
    );

    return switch (result) {
      Success() => const Success(),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('save stock day')),
    };
  }
}
