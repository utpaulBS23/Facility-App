import '../../core/utils/api_date.dart';
import '../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../domain/entities/stock_history/stock_history_entry_entity.dart';
import '../../domain/entities/stock_history/stock_history_item_entity.dart';
import '../../domain/entities/stock_history/stock_history_payloads.dart';
import '../../domain/entities/stock_history/stock_history_result_entity.dart';
import '../models/stock_history/stock_day_detail_model.dart';
import '../models/stock_history/stock_day_facility_model.dart';
import '../models/stock_history/stock_day_model.dart';
import '../models/stock_history/stock_history_model.dart';
import 'date_time_parser.dart';
import 'paginated_list_mapper.dart';

/// Quantities arrive as numbers that may carry decimals; the entities count
/// whole units for now.
int _qty(double? value) => (value ?? 0).round();

DateTime _day(String? raw, DateTime fallback) {
  if (raw == null || raw.isEmpty) return fallback;
  try {
    return ApiDate.parseDate(raw);
  } on FormatException {
    return fallback;
  }
}

/// A calendar date with the time cut off, for "today" arithmetic.
DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

extension StockDayFacilityListResponseToEntity
    on StockDayFacilityListResponseModel {
  DailyStockOverviewEntity toEntity() {
    final today = _day(this.today, _dateOnly(DateTime.now()));
    final facilities = data.map((f) => f.toEntity(today)).toList();

    return DailyStockOverviewEntity(
      today: today,
      overdueCount: facilities.where((f) => f.needsUpdate).length,
      updatedThisWeekCount: data
          .where((f) => f.daysAgo != null && f.daysAgo! <= 6)
          .length,
      facilities: facilities,
    );
  }
}

extension StockDayFacilityModelToEntity on StockDayFacilityModel {
  /// The API reports no due / overdue status, only how long ago the last
  /// entry was; the freshness bands are the app's own.
  DailyStockFacilityEntity toEntity(DateTime today) {
    final ago = daysAgo;
    final freshness = ago == null || ago > 3
        ? DailyStockFreshness.overdue
        : ago == 3
        ? DailyStockFreshness.pending
        : DailyStockFreshness.updated;

    return DailyStockFacilityEntity(
      id: facilityId,
      name: facilityName ?? '',
      address: address ?? '',
      freshness: freshness,
      // WHY nullable: a facility that never had an entry reports nulls, which
      // must not read as "updated today, consumed 0".
      lastUpdated: lastUpdatedDate == null
          ? null
          : _day(lastUpdatedDate, today),
      lastConsumed: consumed == null ? null : _qty(consumed),
      lastBy: lastUpdatedBy ?? '',
      overdueDays: freshness == DailyStockFreshness.overdue && ago != null
          ? ago - 3
          : 0,
    );
  }
}

extension StockDayModelToEntity on StockDayModel {
  DailyStockDayEntity toEntity() {
    final missing = status == 'missing';

    return DailyStockDayEntity(
      date: _day(date, DateTime.now()),
      status: missing
          ? DailyStockDayStatus.missing
          : DailyStockDayStatus.updated,
      by: updatedByName,
      updatedAt: parseLocalIso(updatedAt),
      consumed: missing ? null : _qty(totalUsed),
      isLocked: isLocked ?? false,
    );
  }
}

extension StockDayListResponseToEntity on StockDayListResponseModel {
  DailyStockDaysResultEntity toEntity() {
    final days = data.map((d) => d.toEntity()).toList();

    return DailyStockDaysResultEntity(
      facilityId: facility?.id ?? 0,
      facilityName: facility?.name ?? '',
      updatedCount: summary?.updated ?? 0,
      missingCount: summary?.missing ?? 0,
      days: meta.toPaginated(days),
    );
  }
}

extension StockDayItemModelToEntity on StockDayItemModel {
  StockEntryLineEntity toEntity() {
    final opening = _qty(balanceBefore);

    return StockEntryLineEntity(
      itemId: stockItemId,
      code: itemCode ?? '',
      name: itemName ?? '',
      unit: unit ?? '',
      opening: opening,
      // WHY: an item nobody entered has no new quantity; it stays at its
      // opening balance.
      present: entered == true ? _qty(newQty) : opening,
    );
  }
}

extension StockDayDetailModelToEntity on StockDayDetailModel {
  /// Only the items entered that day, as the detail screen lists them.
  DailyStockDayDetailEntity toEntity() {
    return DailyStockDayDetailEntity(
      facilityId: facilityId,
      facilityName: facilityName ?? '',
      date: _day(date, DateTime.now()),
      updatedBy: updatedByName ?? '',
      updatedAt: parseLocalIso(updatedAt) ?? DateTime.now(),
      isLocked: isLocked ?? false,
      lines: items
          .where((i) => i.entered == true)
          .map((i) => i.toEntity())
          .toList(),
    );
  }

  /// Every item the facility holds stock for, entered or not.
  StockEntryFormEntity toFormEntity(Set<DateTime> filledDays) {
    return StockEntryFormEntity(
      facilityId: facilityId,
      facilityName: facilityName ?? '',
      date: _day(date, DateTime.now()),
      lines: items.map((i) => i.toEntity()).toList(),
      filledDays: filledDays,
    );
  }
}

extension StockHistoryEntryModelToEntity on StockHistoryEntryModel {
  StockHistoryEntryEntity toEntity() {
    final tag = isFirstCount == true
        ? StockHistoryEntryTag.firstCount
        : isLateEntry == true
        ? StockHistoryEntryTag.lateEntry
        : isEdited == true
        ? StockHistoryEntryTag.edited
        : StockHistoryEntryTag.none;

    return StockHistoryEntryEntity(
      id: id,
      countedAt: parseLocalIso(reportedAt) ?? _day(countDate, DateTime.now()),
      by: reportedByName ?? '',
      previousQty: isFirstCount == true ? null : _qty(prevQty),
      newQty: _qty(currentQty),
      tag: tag,
      note: editReason,
    );
  }
}

extension StockHistoryResponseToEntity on StockHistoryResponseModel {
  StockHistoryResultEntity toEntity() {
    final d = data;
    final item = d.item;

    final entries = d.entries.map((e) => e.toEntity()).toList();
    // WHY 1 per date: the API lists the days that have a count, not how many
    // counts each day has.
    final countsByDay = {
      for (final raw in d.countDates) _day(raw, DateTime.now()): 1,
    };

    return StockHistoryResultEntity(
      item: StockHistoryItemEntity(
        id: item.id,
        code: item.itemCode ?? '',
        name: item.name ?? '',
        facilityName: d.facility?.name ?? '',
        unit: item.unit ?? '',
        currentQty: _qty(d.currentQty),
        totalConsumed: _qty(d.totalConsumed),
      ),
      entries: d.meta.toPaginated<StockHistoryEntryEntity>(entries),
      countsByDay: countsByDay,
      countsLogged: d.countsLogged ?? d.entries.length,
    );
  }
}

extension SaveStockDayRequestToBody on SaveStockDayRequestEntity {
  Map<String, dynamic> toBody() {
    return {
      'facility_id': facilityId,
      if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
      'items': [
        for (final entry in consumedByItem.entries)
          {'stock_item_id': entry.key, 'consumed': entry.value},
      ],
    };
  }
}

extension StockDayRequestToBody on StockDayRequestEntity {
  Map<String, dynamic> toBody() => {'facility_id': facilityId};
}
