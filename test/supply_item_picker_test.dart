import 'package:facility_management_app/src/core/base/base.dart';
import 'package:facility_management_app/src/core/di/dependency_injection.dart';
import 'package:facility_management_app/src/domain/entities/login_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock/facility_stock_balance_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock/facility_stock_balance_filter.dart';
import 'package:facility_management_app/src/domain/repositories/authentication_repository.dart';
import 'package:facility_management_app/src/domain/repositories/stock_repository.dart';
import 'package:facility_management_app/src/domain/use_cases/stock/get_facility_stock_balance_use_case.dart';
import 'package:facility_management_app/src/presentation/features/supply/riverpod/supply_item_picker_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeAuth extends AuthenticationRepository {
  @override
  UserSessionEntity? get currentSession => UserSessionEntity(
    permissions: const {},
    accessibleFacilities: const [],
    activePartnerId: 1,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Three pages of 2 rows. Page 1 is all healthy; the others mix statuses.
final class _FakeStock extends StockRepository {
  final requested = <int>[];

  static FacilityStockBalanceEntity _row(int id, FacilityStockStatus s) =>
      FacilityStockBalanceEntity(
        facilityId: 1,
        facilityName: 'Main',
        stockItemId: id,
        itemCode: 'ST-$id',
        itemName: 'Item $id',
        unit: 'piece',
        currentQty: 1,
        status: s,
      );

  @override
  Future<Result<FacilityStockBalanceResultEntity, Failure>>
  getFacilityStockBalance(FacilityStockBalanceFilter filter) async {
    requested.add(filter.page);
    final rows = switch (filter.page) {
      1 => [_row(1, FacilityStockStatus.ok), _row(2, FacilityStockStatus.ok)],
      2 => [_row(3, FacilityStockStatus.low), _row(4, FacilityStockStatus.ok)],
      _ => [_row(5, FacilityStockStatus.out), _row(6, FacilityStockStatus.ok)],
    };

    return Success(
      data: FacilityStockBalanceResultEntity(
        items: rows,
        summary: const FacilityStockBalanceSummaryEntity.zero(),
        currentPage: filter.page,
        hasMore: filter.page < 3,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'hides healthy items, skips an all-healthy page, pages on demand',
    () async {
      final stock = _FakeStock();
      final container = ProviderContainer(
        overrides: [
          getFacilityStockBalanceUseCaseProvider.overrideWithValue(
            GetFacilityStockBalanceUseCase(
              stockRepository: stock,
              authRepository: _FakeAuth(),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final first = await container.read(supplyItemPickerProvider(1).future);
      // Page 1 had nothing to show, so page 2 was read too.
      expect(stock.requested, [1, 2]);
      expect(first.items.map((i) => i.stockItemId), [3]);
      expect(first.hasMore, isTrue);

      await container.read(supplyItemPickerProvider(1).notifier).loadMore();
      final all = container.read(supplyItemPickerProvider(1)).requireValue;
      expect(stock.requested, [1, 2, 3]);
      expect(all.items.map((i) => i.stockItemId), [3, 5]);
      expect(all.hasMore, isFalse);
    },
  );
}
