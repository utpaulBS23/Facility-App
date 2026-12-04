import 'dart:convert';

import 'package:facility_management_app/src/data/extension/stock_history_mapper.dart';
import 'package:facility_management_app/src/data/models/stock_history/stock_day_detail_model.dart';
import 'package:facility_management_app/src/data/models/stock_history/stock_day_facility_model.dart';
import 'package:facility_management_app/src/data/models/stock_history/stock_day_model.dart';
import 'package:facility_management_app/src/data/models/stock_history/stock_history_model.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/daily_stock_day_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/daily_stock_facility_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/stock_history_entry_entity.dart';
import 'package:facility_management_app/src/domain/entities/stock_history/stock_history_payloads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Samples are the shapes in daily-stock-frontend-api.md.
Map<String, dynamic> _json(String raw) =>
    jsonDecode(raw) as Map<String, dynamic>;

void main() {
  setUpAll(initializeDateFormatting);

  test(
    'facilities: freshness from days_ago, never updated needs an update',
    () {
      final model = StockDayFacilityListResponseModel.fromJson(
        _json('''
{"success": true, "today": "2026-12-03", "data": [
  {"facility_id": 1, "facility_name": "A", "address": "x", "last_updated_date": "2026-12-02",
   "last_updated_at": "2026-12-02T14:00:00+00:00", "last_updated_by": "Rina", "days_ago": 1, "consumed": 17},
  {"facility_id": 2, "facility_name": "B", "address": "y", "last_updated_date": "2026-11-30",
   "last_updated_at": "2026-11-30T14:00:00+00:00", "last_updated_by": "Kabir", "days_ago": 3, "consumed": 4},
  {"facility_id": 3, "facility_name": "C", "address": "z", "last_updated_date": "2026-09-02",
   "last_updated_at": "2026-09-02T14:00:00+00:00", "last_updated_by": "Mina", "days_ago": 92, "consumed": 26},
  {"facility_id": 4, "facility_name": "D", "address": "w", "last_updated_date": null,
   "last_updated_at": null, "last_updated_by": null, "days_ago": null, "consumed": null}
], "meta": {"current_page": 1, "last_page": 1, "per_page": 20, "total": 4}}'''),
      );

      final overview = model.toEntity();
      final f = overview.facilities;

      expect(overview.today, DateTime(2026, 12, 3));
      expect(f[0].freshness, DailyStockFreshness.updated);
      expect(f[0].lastConsumed, 17);
      expect(f[1].freshness, DailyStockFreshness.pending);
      expect(f[2].freshness, DailyStockFreshness.overdue);
      expect(f[2].overdueDays, 89);
      expect(f[3].needsUpdate, isTrue);
      expect(f[3].lastBy, '');
      expect(f[3].lastUpdated, isNull);
      expect(f[3].lastConsumed, isNull);
      expect(f[0].lastUpdated, DateTime(2026, 12, 2));
      expect(overview.overdueCount, 2);
      expect(overview.updatedThisWeekCount, 2);
    },
  );

  test('days: missing has no total, summary feeds the tab counts', () {
    final model = StockDayListResponseModel.fromJson(
      _json(
        '''
{"success": true, "facility": {"id": 68, "name": "Brainstation", "name_bn": null},
 "data": [
  {"date": "2026-12-03", "day": "3", "weekday": "Thu", "status": "missing", "total_used": null,
   "items_count": 0, "updated_by": null, "updated_by_name": null, "updated_at": null,
   "is_edited": false, "is_locked": false},
  {"date": "2026-09-02", "day": "2", "weekday": "Wed", "status": "updated", "total_used": 26,
   "items_count": 3, "updated_by": 118, "updated_by_name": "Shahin", "updated_at": "2026-09-02T14:00:00+00:00",
   "is_edited": false, "is_locked": false}
 ],
 "meta": {"current_page": 1, "last_page": 7, "per_page": 20, "total": 127},
 "summary": {"all": 127, "updated": 17, "missing": 110, "entry_dates": ["2026-09-02"]}}''',
      ),
    );

    final result = model.toEntity();

    expect(result.facilityName, 'Brainstation');
    expect(result.updatedCount, 17);
    expect(result.missingCount, 110);
    expect(result.days.hasMore, isTrue);
    expect(result.days.items[0].status, DailyStockDayStatus.missing);
    expect(result.days.items[0].consumed, isNull);
    expect(result.days.items[1].by, 'Shahin');
    expect(result.days.items[1].consumed, 26);
    expect(model.summary!.entryDates, ['2026-09-02']);
  });

  test('day detail: the detail lists entered items, the form lists all', () {
    final model = StockDayDetailResponseModel.fromJson(
      _json('''
{"success": true, "data": {
  "facility_id": 68, "facility_name": "Brainstation", "date": "2026-09-02", "status": "updated",
  "total_used": 23, "items_entered": 2, "updated_by": 118, "updated_by_name": "Shahin",
  "updated_at": "2026-09-02T14:00:00+00:00", "is_edited": false, "is_locked": true,
  "locked_by_name": "Shakib", "locked_at": "2026-09-03T08:00:00+00:00", "can_edit": false,
  "items": [
   {"stock_item_id": 5, "item_code": "ST-005", "item_name": "Tissue", "unit": "roll", "balance_before": 35,
    "is_first_entry": false, "entered": true, "new_qty": 20, "used": 15},
   {"stock_item_id": 14, "item_code": "ST-014", "item_name": "Sanitizer", "unit": "piece", "balance_before": 18,
    "is_first_entry": false, "entered": true, "new_qty": 10, "used": 8},
   {"stock_item_id": 6, "item_code": "ST-006", "item_name": "Hand Wash", "unit": "bottle", "balance_before": 0,
    "is_first_entry": true, "entered": false, "new_qty": null, "used": null}
  ]}}'''),
    ).data;

    final detail = model.toEntity();
    expect(detail.isLocked, isTrue);
    expect(detail.lines.map((l) => l.itemId), [5, 14]);
    expect(detail.lines[0].opening, 35);
    expect(detail.lines[0].consumed, 15);
    expect(detail.totalConsumed, 23);

    final form = model.toFormEntity({DateTime(2026, 9, 2)});
    expect(form.lines.length, 3);
    expect(form.lines[2].consumed, 0);
    expect(form.filledDays, {DateTime(2026, 9, 2)});
  });

  test('history: badges follow first / late / edited, meta sits in data', () {
    final model = StockHistoryResponseModel.fromJson(
      _json('''
{"success": true, "data": {
  "item": {"id": 14, "item_code": "ST-014", "name": "Sanitizer", "name_bn": null, "unit": "piece"},
  "facility": {"id": 68, "name": "Brainstation", "name_bn": null},
  "current_qty": 7, "total_consumed": 33, "counts_logged": 7,
  "count_dates": ["2026-08-14", "2026-09-02"],
  "entries": [
   {"id": 82, "count_date": "2026-09-10", "reported_at": "2026-09-10T08:17:01+00:00",
    "reported_by_name": "Shakib", "prev_qty": 8, "current_qty": 7, "consumed": 1,
    "is_first_count": false, "is_edited": true, "changed_from": 8, "edit_reason": "Recount",
    "is_late_entry": true},
   {"id": 30, "count_date": "2026-07-30", "reported_at": "2026-07-30T08:00:00+00:00",
    "reported_by_name": "Shahin", "prev_qty": 0, "current_qty": 20, "consumed": 0,
    "is_first_count": true, "is_edited": false, "is_late_entry": false}
  ],
  "meta": {"current_page": 1, "last_page": 2, "per_page": 20, "total": 7}}}'''),
    );

    final result = model.toEntity();

    expect(result.item.name, 'Sanitizer');
    expect(result.item.facilityName, 'Brainstation');
    expect(result.item.currentQty, 7);
    expect(result.entries.hasMore, isTrue);
    expect(result.entries.items[0].tag, StockHistoryEntryTag.lateEntry);
    expect(result.entries.items[0].note, 'Recount');
    expect(result.entries.items[0].previousQty, 8);
    expect(result.entries.items[1].tag, StockHistoryEntryTag.firstCount);
    expect(result.entries.items[1].previousQty, isNull);
    expect(result.countsByDay.keys, contains(DateTime(2026, 9, 2)));
  });

  test('save body: reason only when given, exactly consumed per line', () {
    final add = SaveStockDayRequestEntity(
      facilityId: 68,
      date: DateTime(2026, 9, 10),
      consumedByItem: const {14: 3, 12: 1},
    ).toBody();
    expect(add, {
      'facility_id': 68,
      'items': [
        {'stock_item_id': 14, 'consumed': 3},
        {'stock_item_id': 12, 'consumed': 1},
      ],
    });

    final edit = SaveStockDayRequestEntity(
      facilityId: 68,
      date: DateTime(2026, 9, 10),
      consumedByItem: const {14: 3},
      reason: '  Recount  ',
    ).toBody();
    expect(edit['reason'], 'Recount');
  });
}
