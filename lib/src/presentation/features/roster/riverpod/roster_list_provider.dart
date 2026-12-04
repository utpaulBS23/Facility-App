import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/failure.dart';
import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/shift_entity.dart';
import 'publish_roster_provider.dart';

part 'roster_list_provider.g.dart';

@riverpod
class RosterList extends _$RosterList {
  int? _facilityId;
  bool _loadingMore = false;

  @override
  AsyncValue<RosterListEntity?> build() {
    // WHY self-refresh here rather than the caller invalidating this
    // provider after the fact: publishing a roster changes its status in
    // this list — listening once in the data provider itself means a new
    // caller can't forget to wire it.
    ref.listen(publishRosterProvider, (_, next) {
      if (next is AsyncData && next.value != null) refresh();
    });
    return const AsyncValue.data(null);
  }

  Future<void> fetch({required int facilityId}) async {
    if (state.isLoading) return;

    _facilityId = facilityId;
    state = const AsyncValue.loading();

    final Result<RosterListEntity, Failure> result = await ref
        .read(getRostersUseCaseProvider)
        .call(facilityId: facilityId);

    state = result.when(
      success: AsyncValue.data,
      error: (error) => AsyncValue.error(error, StackTrace.current),
    );
  }

  /// Re-fetches the currently-loaded facility. No-op if nothing has been
  /// fetched yet.
  void refresh() {
    final facilityId = _facilityId;
    if (facilityId == null) return;
    fetch(facilityId: facilityId);
  }

  /// Appends the next page of rosters. Does nothing while one is loading or
  /// at the last page.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    final facilityId = _facilityId;
    if (current == null ||
        facilityId == null ||
        current.currentPage >= current.lastPage ||
        _loadingMore) {
      return;
    }

    _loadingMore = true;
    try {
      final result = await ref
          .read(getRostersUseCaseProvider)
          .call(facilityId: facilityId, page: current.currentPage + 1);

      // WHY identical check: a reload (facility change, publish) while this
      // page was in flight must not get the old list's page appended.
      if (!identical(state.valueOrNull, current)) return;
      // WHY quiet on error: the next scroll to the end tries again.
      if (result case Success(:final data) when data != null) {
        state = AsyncValue.data(
          RosterListEntity(
            rosters: [...current.rosters, ...data.rosters],
            currentPage: data.currentPage,
            lastPage: data.lastPage,
            total: data.total,
          ),
        );
      }
    } finally {
      _loadingMore = false;
    }
  }
}
