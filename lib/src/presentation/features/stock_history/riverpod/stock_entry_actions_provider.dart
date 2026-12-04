import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/stock_history/stock_history_payloads.dart';
import 'daily_stock_day_detail_provider.dart';
import 'daily_stock_days_provider.dart';
import 'daily_stock_overview_provider.dart';
import 'stock_entry_form_provider.dart';
import 'stock_history_provider.dart';

part 'stock_entry_actions_provider.g.dart';

/// The writes of the stock flow (save, edit, lock). Each returns null on
/// success or the [Failure] to show; the state is the in-flight flag for the
/// submit button.
///
/// WHY it refreshes here: a saved day changes the days list, the overview
/// tiles, the ledger and the day detail, so one place invalidates them all.
@riverpod
class StockEntryActions extends _$StockEntryActions {
  @override
  FutureOr<void> build() {}

  Future<Failure?> save({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  }) => _run(
    facilityId,
    date,
    () => ref
        .read(saveStockDayUseCaseProvider)
        .call(
          SaveStockDayRequestEntity(
            facilityId: facilityId,
            date: date,
            consumedByItem: consumedByItem,
          ),
        ),
  );

  Future<Failure?> edit({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
    required String reason,
  }) => _run(
    facilityId,
    date,
    () => ref
        .read(saveStockDayUseCaseProvider)
        .call(
          SaveStockDayRequestEntity(
            facilityId: facilityId,
            date: date,
            consumedByItem: consumedByItem,
            reason: reason,
          ),
        ),
  );

  Future<Failure?> lock({required int facilityId, required DateTime date}) =>
      _run(
        facilityId,
        date,
        () => ref
            .read(lockStockDayUseCaseProvider)
            .call(StockDayRequestEntity(facilityId: facilityId, date: date)),
      );

  Future<Failure?> _run(
    int facilityId,
    DateTime date,
    Future<Result<void, Failure>> Function() action,
  ) async {
    state = const AsyncLoading();
    final result = await action();
    state = const AsyncData(null);

    if (result case Error(:final error)) return error;

    ref
      ..invalidate(dailyStockOverviewProvider)
      ..invalidate(dailyStockDaysProvider(facilityId))
      ..invalidate(
        dailyStockDayDetailProvider(facilityId: facilityId, date: date),
      )
      ..invalidate(stockEntryFormProvider(facilityId: facilityId, date: date))
      ..invalidate(stockHistoryProvider);

    return null;
  }
}
