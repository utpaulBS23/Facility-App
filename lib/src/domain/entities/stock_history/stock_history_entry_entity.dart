/// Marker shown on a count row when it is not a plain count.
enum StockHistoryEntryTag { none, firstCount, edited, lateEntry }

/// One stock count in an item's history.
class StockHistoryEntryEntity {
  const StockHistoryEntryEntity({
    required this.id,
    required this.countedAt,
    required this.by,
    required this.previousQty,
    required this.newQty,
    this.tag = StockHistoryEntryTag.none,
    this.note,
  });

  final int id;

  /// Day and time the count was saved.
  final DateTime countedAt;
  final String by;

  /// Null for the first count of an item (nothing to compare against).
  final int? previousQty;
  final int newQty;
  final StockHistoryEntryTag tag;
  final String? note;

  /// The calendar day the count belongs to, without the time.
  DateTime get day => DateTime(countedAt.year, countedAt.month, countedAt.day);
}
