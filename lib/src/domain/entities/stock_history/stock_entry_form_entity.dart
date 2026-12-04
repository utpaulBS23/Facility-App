import 'daily_stock_day_detail_entity.dart';

/// What the entry form needs: the items to count for a day, and which days
/// already have an entry (the calendar marks them).
class StockEntryFormEntity {
  const StockEntryFormEntity({
    required this.facilityId,
    required this.facilityName,
    required this.date,
    required this.lines,
    required this.filledDays,
  });

  final int facilityId;
  final String facilityName;
  final DateTime date;

  /// Items with their opening balance for [date]; `present` equals `opening`
  /// until something is consumed.
  final List<StockEntryLineEntity> lines;
  final Set<DateTime> filledDays;
}
