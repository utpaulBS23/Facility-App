import 'package:facility_management_app/src/data/datasources/stock_history_mock_datasource.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/daily_stock_day_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/stock_history_filters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StockHistoryMockDataSource source;
  late DateTime today;

  setUp(() {
    source = StockHistoryMockDataSource();
    final now = DateTime.now();
    today = DateTime(now.year, now.month, now.day);
  });

  test('saving a missing day turns it into an updated day', () async {
    final yesterday = today.subtract(const Duration(days: 1));
    final before = await source.getDailyStockDays(
      facilityId: 1,
      filter: DailyStockDayFilter.missing,
      page: 1,
    );
    expect(before.missingCount, 1);

    final form = await source.getStockEntryForm(facilityId: 1, date: yesterday);
    await source.saveStockEntry(
      facilityId: 1,
      date: yesterday,
      consumedByItem: {for (final l in form.lines) l.itemId: 1},
    );

    final after = await source.getDailyStockDays(
      facilityId: 1,
      filter: DailyStockDayFilter.missing,
      page: 1,
    );
    expect(after.missingCount, 0);

    final detail = await source.getDailyStockDayDetail(
      facilityId: 1,
      date: yesterday,
    );
    expect(detail.totalConsumed, form.lines.length);
    expect(detail.isLocked, isFalse);
  });

  test('a locked day refuses edits; an open day accepts them', () async {
    final old = today.subtract(const Duration(days: 20));
    final locked = await source.editStockEntry(
      facilityId: 1,
      date: old,
      consumedByItem: const {},
    );
    expect(locked, isFalse);

    final open = await source.editStockEntry(
      facilityId: 1,
      date: today,
      consumedByItem: const {8: 2},
    );
    expect(open, isTrue);
    expect(await source.lockStockDay(facilityId: 1, date: today), isTrue);
    expect(
      await source.editStockEntry(
        facilityId: 1,
        date: today,
        consumedByItem: const {8: 1},
      ),
      isFalse,
    );
  });

  test('the ledger pages and keeps counts for the whole item', () async {
    final first = await source.getItemHistory(
      itemId: 8,
      filter: const StockHistoryFilter(itemId: 8, perPage: 10),
    );
    expect(first.entries.items, hasLength(10));
    expect(first.entries.hasMore, isTrue);

    final second = await source.getItemHistory(
      itemId: 8,
      filter: const StockHistoryFilter(itemId: 8, perPage: 10, page: 2),
    );
    expect(second.entries.items.first.id, isNot(first.entries.items.first.id));
    // The calendar dots do not depend on the scope.
    expect(second.countsByDay.length, first.countsByDay.length);

    final week = await source.getItemHistory(
      itemId: 8,
      filter: const StockHistoryFilter(
        itemId: 8,
        range: StockHistoryRange.last7Days,
      ),
    );
    expect(week.entries.items.length, lessThanOrEqualTo(7));
    expect(week.entries.hasMore, isFalse);
  });

  test('a facility that stopped updating is overdue after 3 days', () async {
    final overview = await source.getDailyStockOverview();
    final vijay = overview.facilities.firstWhere((f) => f.id == 4);

    expect(vijay.needsUpdate, isTrue);
    expect(vijay.overdueDays, 2);
    expect(overview.overdueCount, 1);
  });
}
