import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../../../domain/entities/stock_history/stock_history_payloads.dart';

part 'stock_entry_form_provider.g.dart';

/// The items to count for one day, with each item's opening balance.
@riverpod
Future<StockEntryFormEntity> stockEntryForm(
  Ref ref, {
  required int facilityId,
  required DateTime date,
}) async {
  final result = await ref
      .read(getStockEntryFormUseCaseProvider)
      .call(StockDayRequestEntity(facilityId: facilityId, date: date));

  return switch (result) {
    Success(:final data?) => data,
    Error(:final error) => throw error,
    _ => throw Failure.emptyResponse('get stock entry form'),
  };
}

/// What the user has typed so far on the entry form: item id -> consumed.
///
/// WHY a provider keyed by day: switching the entry date starts a fresh draft
/// instead of carrying quantities over to a day with different balances.
@riverpod
class StockEntryDraft extends _$StockEntryDraft {
  @override
  Map<int, int> build({required int facilityId, required DateTime date}) =>
      const {};

  void setConsumed(int itemId, int consumed) {
    state = {...state, itemId: consumed};
  }
}
