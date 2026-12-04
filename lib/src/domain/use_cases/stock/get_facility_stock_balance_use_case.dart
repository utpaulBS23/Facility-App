import '../../../core/base/base.dart';
import '../../entities/stock/facility_stock_balance_entity.dart';
import '../../entities/stock/facility_stock_balance_filter.dart';
import '../../repositories/stock_repository.dart';
import '../partner_use_case.dart';

final class GetFacilityStockBalanceUseCase extends PartnerUseCase {
  GetFacilityStockBalanceUseCase({
    required this.stockRepository,
    required super.authRepository,
  });

  final StockRepository stockRepository;

  Future<Result<FacilityStockBalanceResultEntity, Failure>> call(
    FacilityStockBalanceFilter filter,
  ) async {
    final partnerId = getPartnerId();
    final fullFilter = filter.copyWith(partnerId: partnerId);

    final result = await stockRepository.getFacilityStockBalance(fullFilter);

    return switch (result) {
      Success(:final data) when data != null => Success(data: _sorted(data)),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('get facility stock balance')),
    };
  }

  /// Orders the page by item code so every consumer gets the same order.
  /// The API does not sort, and it pages, so this orders within a page only.
  FacilityStockBalanceResultEntity _sorted(
    FacilityStockBalanceResultEntity data,
  ) {
    final items = [...data.items]
      ..sort((a, b) => compareItemCodes(a.itemCode, b.itemCode));

    return FacilityStockBalanceResultEntity(
      items: items,
      summary: data.summary,
      currentPage: data.currentPage,
      hasMore: data.hasMore,
    );
  }
}

final _codeChunk = RegExp(r'\d+|\D+');

/// Natural, case-insensitive order: "ST-9" comes before "ST-10".
int compareItemCodes(String a, String b) {
  final left = _codeChunk.allMatches(a.toLowerCase()).map((m) => m[0]!);
  final right = _codeChunk.allMatches(b.toLowerCase()).map((m) => m[0]!);
  final l = left.iterator;
  final r = right.iterator;

  while (true) {
    final hasLeft = l.moveNext();
    final hasRight = r.moveNext();
    if (!hasLeft || !hasRight) {
      return hasLeft == hasRight ? 0 : (hasLeft ? 1 : -1);
    }
    final x = int.tryParse(l.current);
    final y = int.tryParse(r.current);
    final order = x != null && y != null
        ? x.compareTo(y)
        : l.current.compareTo(r.current);
    if (order != 0) return order;
  }
}
