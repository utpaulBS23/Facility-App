import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/additional_income/additional_income_entity.dart';
import '../../../../domain/entities/additional_income/additional_income_filter.dart';
import 'submit_income_provider/submit_income_provider.dart';

part 'additional_income_list_provider.g.dart';

@riverpod
class AdditionalIncomeList extends _$AdditionalIncomeList {
  int? _selectedFacilityId;
  bool _loadingMore = false;

  @override
  Future<AdditionalIncomeListResultEntity> build() async {
    ref.listen(submitIncomeProvider, (previous, next) {
      if (previous?.isLoading == true && next.hasValue && !next.hasError) {
        ref.invalidateSelf();
      }
    });

    return fetch(facilityId: _selectedFacilityId);
  }

  Future<AdditionalIncomeListResultEntity> fetch({int? facilityId}) async {
    _selectedFacilityId = facilityId;

    state = const AsyncValue.loading();

    final result = await ref
        .read(getAdditionalIncomesUseCaseProvider)
        .call(AdditionalIncomeFilter(facilityId: facilityId));

    return switch (result) {
      Success(:final data) => _onFetchSuccess(
        data ?? const AdditionalIncomeListResultEntity.empty(),
      ),
      Error(:final error) => _onFetchError(error),
      _ => _onFetchError(Failure.emptyResponse('get additional incomes')),
    };
  }

  AdditionalIncomeListResultEntity _onFetchSuccess(
    AdditionalIncomeListResultEntity result,
  ) {
    state = AsyncValue.data(result);
    return result;
  }

  AdditionalIncomeListResultEntity _onFetchError(Failure error) {
    state = AsyncValue.error(error, StackTrace.current);
    return const AdditionalIncomeListResultEntity.empty();
  }

  /// Appends the next page. Does nothing while one is loading or at the end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.list.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final result = await ref
          .read(getAdditionalIncomesUseCaseProvider)
          .call(
            AdditionalIncomeFilter(
              facilityId: _selectedFacilityId,
              page: current.list.currentPage + 1,
            ),
          );

      // WHY identical check: a reload (facility change) while this page was in
      // flight must not get the old facility's page appended.
      if (!identical(state.valueOrNull, current)) return;
      // WHY quiet on error: the next scroll to the end tries again.
      if (result case Success(:final data) when data != null) {
        state = AsyncValue.data(
          AdditionalIncomeListResultEntity(
            list: current.list.appended(data.list),
            summary: current.summary,
          ),
        );
      }
    } finally {
      _loadingMore = false;
    }
  }
}
