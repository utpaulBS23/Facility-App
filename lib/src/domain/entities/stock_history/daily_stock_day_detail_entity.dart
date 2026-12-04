/// One item of a day's stock entry: what it started at and ended at.
class StockEntryLineEntity {
  const StockEntryLineEntity({
    required this.itemId,
    required this.code,
    required this.name,
    required this.unit,
    required this.opening,
    required this.present,
  });

  final int itemId;
  final String code;
  final String name;
  final String unit;

  /// Balance before the day's consumption.
  final int opening;

  /// Balance after it.
  final int present;

  int get consumed => opening - present;

  StockEntryLineEntity withConsumed(int consumed) {
    return StockEntryLineEntity(
      itemId: itemId,
      code: code,
      name: name,
      unit: unit,
      opening: opening,
      present: opening - consumed,
    );
  }
}

class DailyStockDayDetailEntity {
  const DailyStockDayDetailEntity({
    required this.facilityId,
    required this.facilityName,
    required this.date,
    required this.updatedBy,
    required this.updatedAt,
    required this.isLocked,
    required this.lines,
  });

  final int facilityId;
  final String facilityName;
  final DateTime date;
  final String updatedBy;
  final DateTime updatedAt;

  /// A locked day can no longer be edited.
  final bool isLocked;
  final List<StockEntryLineEntity> lines;

  int get totalConsumed => lines.fold(0, (sum, l) => sum + l.consumed);
}
