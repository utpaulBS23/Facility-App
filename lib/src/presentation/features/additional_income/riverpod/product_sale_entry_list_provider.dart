import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/product_sale_entry/product_sale_entry_entity.dart';
import '../../../../domain/entities/product_sale_entry/product_sale_entry_filter.dart';
import 'submit_income_provider/submit_income_provider.dart';

part 'product_sale_entry_list_provider.g.dart';

@riverpod
class ProductSaleEntryList extends _$ProductSaleEntryList {
  int? _facilityId;
  String? _month;
  bool _loadingMore = false;

  @override
  Future<ProductSaleEntryListResultEntity> build() {
    ref.listen(submitIncomeProvider, (previous, next) {
      if (previous?.isLoading == true && next.hasValue && !next.hasError) {
        ref.invalidateSelf();
      }
    });

    return fetch(facilityId: _facilityId, month: _month);
  }

  Future<ProductSaleEntryListResultEntity> fetch({
    int? facilityId,
    String? month,
  }) async {
    _facilityId = facilityId;
    _month = month;

    state = const AsyncValue.loading();

    final result = await ref
        .read(getProductSaleEntriesUseCaseProvider)
        .call(ProductSaleEntryFilter(facilityId: facilityId, month: month));

    return switch (result) {
      Success(:final data) => _onFetchSuccess(
        data ?? const ProductSaleEntryListResultEntity.empty(),
      ),
      Error(:final error) => _onFetchError(error),
      _ => _onFetchError(Failure.emptyResponse('get product sale entries')),
    };
  }

  ProductSaleEntryListResultEntity _onFetchSuccess(
    ProductSaleEntryListResultEntity result,
  ) {
    state = AsyncValue.data(result);
    return result;
  }

  ProductSaleEntryListResultEntity _onFetchError(Failure error) {
    state = AsyncValue.error(error, StackTrace.current);
    return const ProductSaleEntryListResultEntity.empty();
  }

  /// Appends the next page. Does nothing while one is loading or at the end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.list.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final result = await ref
          .read(getProductSaleEntriesUseCaseProvider)
          .call(
            ProductSaleEntryFilter(
              facilityId: _facilityId,
              month: _month,
              page: current.list.currentPage + 1,
            ),
          );

      // WHY identical check: a reload (filter change) while this page was in
      // flight must not get the old filter's page appended.
      if (!identical(state.valueOrNull, current)) return;
      // WHY quiet on error: the next scroll to the end tries again.
      if (result case Success(:final data) when data != null) {
        state = AsyncValue.data(
          ProductSaleEntryListResultEntity(
            list: current.list.appended(data.list),
            summary: current.summary,
            byFacility: current.byFacility,
          ),
        );
      }
    } finally {
      _loadingMore = false;
    }
  }
}
