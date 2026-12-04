import '../../domain/entities/common/paginated_list_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../domain/entities/stock_history/stock_history_entry_entity.dart';
import '../../domain/entities/stock_history/stock_history_filters.dart';
import '../../domain/entities/stock_history/stock_history_item_entity.dart';
import '../../domain/entities/stock_history/stock_history_result_entity.dart';

/// In-memory stand-in for the stock history API, until the endpoints exist.
///
/// WHY a stateful fixture and not constants: saving, editing and locking must
/// show up on the other screens (a saved day turns "Updated", a locked day
/// refuses edits), so the whole flow can be tried without a backend.
class StockHistoryMockDataSource {
  StockHistoryMockDataSource({DateTime? now, this.latency})
    : _today = _dayOf(now ?? DateTime.now()) {
    _seed();
  }

  /// How long each call waits, so the shimmers are visible. Null for tests.
  final Duration? latency;

  static const _currentUser = 'Shahin Bashar';
  static const _otherUser = 'AMIR-BS1968';
  static const _startBalance = 90;
  static const _historyDays = 45;

  final DateTime _today;

  static const _items = <_MockItem>[
    _MockItem(8, 'ST-008', 'Laundry Detergent'),
    _MockItem(6, 'ST-006', 'Paper Towels'),
    _MockItem(10, 'ST-010', 'Hand towels'),
    _MockItem(9, 'ST-009', 'Toilet Tissue'),
    _MockItem(3, 'ST-003', 'Hand Wash'),
  ];

  static const _facilities = <_MockFacility>[
    _MockFacility(
      1,
      'Mirpur-10 Public Toilet',
      'Mirpur-10 Roundabout, Dhaka 1216',
    ),
    _MockFacility(2, 'Gulshan-2 Toilet', 'Gulshan Circle-2, Dhaka 1212'),
    _MockFacility(
      3,
      'Farmgate Overbridge Toilet',
      'Farmgate, Tejgaon, Dhaka 1215',
    ),
    _MockFacility(4, 'Vijay Sarani Metro Toilet', 'Bijoy Sarani, Dhaka 1215'),
  ];

  /// Days since each facility was last updated.
  static const _lastUpdatedAgo = {1: 0, 2: 2, 3: 3, 4: 5};

  /// facilityId -> day -> record.
  final Map<int, Map<DateTime, _MockRecord>> _records = {};

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _wait() async {
    final latency = this.latency;
    if (latency != null) await Future<void>.delayed(latency);
  }

  void _seed() {
    for (final facility in _facilities) {
      final records = <DateTime, _MockRecord>{};
      final lastAgo = _lastUpdatedAgo[facility.id]!;
      final balance = {for (final item in _items) item.id: _startBalance};

      for (var ago = _historyDays; ago >= lastAgo; ago--) {
        final day = _today.subtract(Duration(days: ago));
        // WHY: one missing day mid-history gives the "Missing" filter and the
        // "Add entry" row something to show on the busiest facility.
        if (facility.id == 1 && ago == 1) continue;
        final consumed = <int, int>{};
        final opening = <int, int>{};
        for (final item in _items) {
          final seed = (facility.id * 7 + item.id * 3 + ago * 5) % 4;
          final used = seed == 3 ? 0 : seed;
          opening[item.id] = balance[item.id]!;
          consumed[item.id] = used;
          balance[item.id] = balance[item.id]! - used;
        }
        records[day] = _MockRecord(
          by: ago.isEven ? _currentUser : _otherUser,
          updatedAt: day.add(Duration(hours: 21, minutes: 30 + ago % 30)),
          opening: opening,
          consumed: consumed,
          // Older days are locked; the last few stay open for edits.
          locked: ago > 7,
        );
      }
      _records[facility.id] = records;
    }
  }

  // ── Item ledger ───────────────────────────────────────────────────────

  Future<StockHistoryResultEntity> getItemHistory({
    required int itemId,
    required StockHistoryFilter filter,
  }) async {
    await _wait();
    final item = _items.firstWhere(
      (i) => i.id == itemId,
      orElse: () => _items.first,
    );
    final facility = _facilities.first;
    final days = _records[facility.id]!.keys.toList()..sort();

    final all = <StockHistoryEntryEntity>[];
    var entryId = 1;
    for (var i = 0; i < days.length; i++) {
      final record = _records[facility.id]![days[i]]!;
      final opening = record.opening[item.id]!;
      final present = opening - record.consumed[item.id]!;
      final isFirst = i == 0;
      final isLate = !isFirst && i % 9 == 4;
      final isEdited = !isFirst && !isLate && (i % 7 == 3 || record.edited);
      all.add(
        StockHistoryEntryEntity(
          id: entryId++,
          countedAt: record.updatedAt,
          by: record.by,
          previousQty: isFirst ? null : opening,
          newQty: present,
          tag: isFirst
              ? StockHistoryEntryTag.firstCount
              : isLate
              ? StockHistoryEntryTag.lateEntry
              : isEdited
              ? StockHistoryEntryTag.edited
              : StockHistoryEntryTag.none,
          note: isLate
              ? 'Entered after the day ended'
              : isEdited
              ? 'Changed from ${present + 1} to $present'
              : null,
        ),
      );
    }
    all.sort((a, b) => b.countedAt.compareTo(a.countedAt));

    final counts = <DateTime, int>{};
    for (final e in all) {
      counts.update(e.day, (c) => c + 1, ifAbsent: () => 1);
    }

    final scoped = all.where((e) => _inRange(e.day, filter)).toList();
    final start = (filter.page - 1) * filter.perPage;
    final slice = scoped.skip(start).take(filter.perPage).toList();

    final newest = all.first;
    final consumedTotal = days.fold<int>(
      0,
      (sum, d) => sum + _records[facility.id]![d]!.consumed[item.id]!,
    );

    return StockHistoryResultEntity(
      item: StockHistoryItemEntity(
        id: item.id,
        code: item.code,
        name: item.name,
        facilityName: facility.name,
        unit: 'piece',
        currentQty: newest.newQty,
        totalConsumed: consumedTotal,
      ),
      entries: PaginatedListEntity(
        items: slice,
        currentPage: filter.page,
        pageSize: filter.perPage,
        totalRecords: scoped.length,
        hasMore: start + slice.length < scoped.length,
      ),
      countsByDay: counts,
      countsLogged: counts.values.fold(0, (a, b) => a + b),
    );
  }

  bool _inRange(DateTime day, StockHistoryFilter filter) {
    switch (filter.range) {
      case StockHistoryRange.all:
        return true;
      case StockHistoryRange.last7Days:
        return !day.isBefore(_today.subtract(const Duration(days: 6)));
      case StockHistoryRange.thisMonth:
        return day.year == _today.year && day.month == _today.month;
      case StockHistoryRange.custom:
        final from = filter.from;
        final to = filter.to ?? from;
        if (from == null) return true;
        return !day.isBefore(_dayOf(from)) && !day.isAfter(_dayOf(to!));
    }
  }

  // ── Supervisor ────────────────────────────────────────────────────────

  Future<DailyStockOverviewEntity> getDailyStockOverview() async {
    await _wait();
    final facilities = <DailyStockFacilityEntity>[];
    var overdue = 0;
    var updatedThisWeek = 0;

    for (final facility in _facilities) {
      final records = _records[facility.id]!;
      final lastDay = (records.keys.toList()..sort()).last;
      final last = records[lastDay]!;
      final ago = _today.difference(lastDay).inDays;
      final freshness = ago <= 2
          ? DailyStockFreshness.updated
          : ago == 3
          ? DailyStockFreshness.pending
          : DailyStockFreshness.overdue;
      if (freshness == DailyStockFreshness.overdue) overdue++;
      if (ago <= 6) updatedThisWeek++;
      facilities.add(
        DailyStockFacilityEntity(
          id: facility.id,
          name: facility.name,
          address: facility.address,
          freshness: freshness,
          lastUpdated: lastDay,
          lastConsumed: last.totalConsumed,
          lastBy: last.by,
          overdueDays: freshness == DailyStockFreshness.overdue ? ago - 3 : 0,
        ),
      );
    }

    return DailyStockOverviewEntity(
      today: _today,
      overdueCount: overdue,
      updatedThisWeekCount: updatedThisWeek,
      facilities: facilities,
    );
  }

  Future<DailyStockDaysResultEntity> getDailyStockDays({
    required int facilityId,
    required DailyStockDayFilter filter,
    required int page,
    int perPage = 14,
  }) async {
    await _wait();
    final facility = _facilityOf(facilityId);
    final records = _records[facility.id]!;

    // Every day from today back to the oldest record. Days with no record
    // are "missing" (the ones before the last update are real gaps).
    final oldest = (records.keys.toList()..sort()).first;
    final all = <DailyStockDayEntity>[];
    for (
      var d = _today;
      !d.isBefore(oldest);
      d = d.subtract(const Duration(days: 1))
    ) {
      final record = records[d];
      if (record == null) {
        // Days after the last update are not gaps yet, except today's slot
        // for facilities that are behind — they all show as missing.
        all.add(
          DailyStockDayEntity(date: d, status: DailyStockDayStatus.missing),
        );
        continue;
      }
      all.add(
        DailyStockDayEntity(
          date: d,
          status: DailyStockDayStatus.updated,
          by: record.by,
          updatedAt: record.updatedAt,
          consumed: record.totalConsumed,
          isLocked: record.locked,
        ),
      );
    }

    final updated = all.where((d) => !d.isMissing).length;
    final missing = all.length - updated;
    final scoped = all.where((d) {
      return switch (filter) {
        DailyStockDayFilter.all => true,
        DailyStockDayFilter.updated => !d.isMissing,
        DailyStockDayFilter.missing => d.isMissing,
      };
    }).toList();
    final start = (page - 1) * perPage;
    final slice = scoped.skip(start).take(perPage).toList();

    return DailyStockDaysResultEntity(
      facilityId: facility.id,
      facilityName: facility.name,
      updatedCount: updated,
      missingCount: missing,
      days: PaginatedListEntity(
        items: slice,
        currentPage: page,
        pageSize: perPage,
        totalRecords: scoped.length,
        hasMore: start + slice.length < scoped.length,
      ),
    );
  }

  Future<DailyStockDayDetailEntity> getDailyStockDayDetail({
    required int facilityId,
    required DateTime date,
  }) async {
    await _wait();
    final facility = _facilityOf(facilityId);
    final day = _dayOf(date);
    final record = _records[facility.id]![day];
    if (record == null) throw Exception('No entry for $day');

    return DailyStockDayDetailEntity(
      facilityId: facility.id,
      facilityName: facility.name,
      date: day,
      updatedBy: record.by,
      updatedAt: record.updatedAt,
      isLocked: record.locked,
      lines: _linesOf(record),
    );
  }

  // ── Entry ─────────────────────────────────────────────────────────────

  Future<StockEntryFormEntity> getStockEntryForm({
    required int facilityId,
    required DateTime date,
  }) async {
    await _wait();
    final facility = _facilityOf(facilityId);
    final day = _dayOf(date);
    final records = _records[facility.id]!;
    final existing = records[day];

    final lines = existing != null
        ? _linesOf(existing)
        : [
            for (final item in _items)
              StockEntryLineEntity(
                itemId: item.id,
                code: item.code,
                name: item.name,
                unit: 'piece',
                opening: _openingFor(facility.id, item.id, day),
                present: _openingFor(facility.id, item.id, day),
              ),
          ];

    return StockEntryFormEntity(
      facilityId: facility.id,
      facilityName: facility.name,
      date: day,
      lines: lines,
      filledDays: records.keys.toSet(),
    );
  }

  int _openingFor(int facilityId, int itemId, DateTime day) {
    final records = _records[facilityId]!;
    final before = records.keys.where((d) => d.isBefore(day)).toList()..sort();
    if (before.isEmpty) return _startBalance;
    final record = records[before.last]!;

    return record.opening[itemId]! - record.consumed[itemId]!;
  }

  Future<void> saveStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  }) async {
    await _wait();
    final day = _dayOf(date);
    final records = _records[_facilityOf(facilityId).id]!;
    if (records.containsKey(day)) throw Exception('Day already has an entry');

    records[day] = _MockRecord(
      by: _currentUser,
      updatedAt: DateTime.now(),
      opening: {
        for (final item in _items)
          item.id: _openingFor(facilityId, item.id, day),
      },
      consumed: {
        for (final item in _items) item.id: consumedByItem[item.id] ?? 0,
      },
      locked: false,
    );
  }

  /// Returns false when the day is locked.
  Future<bool> editStockEntry({
    required int facilityId,
    required DateTime date,
    required Map<int, int> consumedByItem,
  }) async {
    await _wait();
    final record = _records[_facilityOf(facilityId).id]![_dayOf(date)];
    if (record == null || record.locked) return false;

    for (final item in _items) {
      record.consumed[item.id] =
          consumedByItem[item.id] ?? record.consumed[item.id]!;
    }
    record.edited = true;
    record.updatedAt = DateTime.now();

    return true;
  }

  Future<bool> lockStockDay({
    required int facilityId,
    required DateTime date,
  }) async {
    await _wait();
    final record = _records[_facilityOf(facilityId).id]![_dayOf(date)];
    if (record == null) return false;
    record.locked = true;

    return true;
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  _MockFacility _facilityOf(int id) => _facilities.firstWhere(
    (f) => f.id == id,
    orElse: () => _facilities.first,
  );

  List<StockEntryLineEntity> _linesOf(_MockRecord record) => [
    for (final item in _items)
      StockEntryLineEntity(
        itemId: item.id,
        code: item.code,
        name: item.name,
        unit: 'piece',
        opening: record.opening[item.id]!,
        present: record.opening[item.id]! - record.consumed[item.id]!,
      ),
  ];
}

class _MockItem {
  const _MockItem(this.id, this.code, this.name);

  final int id;
  final String code;
  final String name;
}

class _MockFacility {
  const _MockFacility(this.id, this.name, this.address);

  final int id;
  final String name;
  final String address;
}

class _MockRecord {
  _MockRecord({
    required this.by,
    required this.updatedAt,
    required this.opening,
    required this.consumed,
    required this.locked,
  });

  final String by;
  DateTime updatedAt;
  final Map<int, int> opening;
  final Map<int, int> consumed;
  bool locked;
  bool edited = false;

  int get totalConsumed => consumed.values.fold(0, (a, b) => a + b);
}
