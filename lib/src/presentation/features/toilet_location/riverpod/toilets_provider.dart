import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/toilet_location/toilet_filter.dart';
import '../../../../domain/entities/toilet_location/toilet_list_page_entity.dart';

part 'toilets_provider.g.dart';

@riverpod
class Toilets extends _$Toilets {
  ToiletListFilter _selectedFilter = ToiletListFilter.all;
  bool _loadingMore = false;

  @override
  Future<ToiletListPageEntity> build() async {
    return fetch(filter: _selectedFilter);
  }

  Future<ToiletListPageEntity> fetch({
    ToiletListFilter filter = ToiletListFilter.all,
  }) async {
    _selectedFilter = filter;

    state = const AsyncValue.loading();

    final result = await ref
        .read(getToiletsUseCaseProvider)
        .call(ToiletListQueryFilter(status: filter.status));

    final page = result.when(
      success: (data) => data ?? const ToiletListPageEntity.empty(),
      error: (error) => throw error,
    );

    state = AsyncValue.data(page);
    return page;
  }

  void filter(ToiletListFilter filter) {
    fetch(filter: filter);
  }

  /// Appends the next page. Does nothing while one is loading or at the end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.list.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final result = await ref
          .read(getToiletsUseCaseProvider)
          .call(
            ToiletListQueryFilter(
              status: _selectedFilter.status,
              page: current.list.currentPage + 1,
            ),
          );

      // WHY identical check: a filter change while this page was in flight
      // must not get the old filter's page appended.
      if (!identical(state.valueOrNull, current)) return;
      // WHY quiet on error: the next scroll to the end tries again.
      if (result case Success(:final data) when data != null) {
        state = AsyncValue.data(
          ToiletListPageEntity(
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
