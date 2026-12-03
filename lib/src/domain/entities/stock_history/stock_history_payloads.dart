/// Names one facility's stock day: what the day detail, the entry form and
/// the lock action all act on.
class StockDayRequestEntity {
  const StockDayRequestEntity({
    required this.facilityId,
    required this.date,
    this.partnerId,
  });

  final int facilityId;
  final DateTime date;
  final int? partnerId;

  StockDayRequestEntity copyWith({int? partnerId}) {
    return StockDayRequestEntity(
      facilityId: facilityId,
      date: date,
      partnerId: partnerId ?? this.partnerId,
    );
  }
}

/// Adds a day's stock entry, or changes the saved one when [reason] is given.
class SaveStockDayRequestEntity {
  const SaveStockDayRequestEntity({
    required this.facilityId,
    required this.date,
    required this.consumedByItem,
    this.reason,
    this.partnerId,
  });

  final int facilityId;
  final DateTime date;

  /// Item id -> quantity used that day.
  final Map<int, int> consumedByItem;

  /// Required by the server when the day already has an entry.
  final String? reason;
  final int? partnerId;

  SaveStockDayRequestEntity copyWith({int? partnerId}) {
    return SaveStockDayRequestEntity(
      facilityId: facilityId,
      date: date,
      consumedByItem: consumedByItem,
      reason: reason,
      partnerId: partnerId ?? this.partnerId,
    );
  }
}
