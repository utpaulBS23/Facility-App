/// How current a facility's daily stock is.
enum DailyStockFreshness { updated, pending, overdue }

class DailyStockFacilityEntity {
  const DailyStockFacilityEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.freshness,
    required this.lastUpdated,
    required this.lastConsumed,
    required this.lastBy,
    this.overdueDays = 0,
  });

  final int id;
  final String name;
  final String address;
  final DailyStockFreshness freshness;
  /// Null when the facility has never had an entry.
  final DateTime? lastUpdated;
  final int? lastConsumed;
  final String lastBy;

  /// Days since the last update; only meaningful when overdue.
  final int overdueDays;

  bool get needsUpdate => freshness == DailyStockFreshness.overdue;
}

class DailyStockOverviewEntity {
  const DailyStockOverviewEntity({
    required this.today,
    required this.overdueCount,
    required this.updatedThisWeekCount,
    required this.facilities,
  });

  final DateTime today;
  final int overdueCount;
  final int updatedThisWeekCount;
  final List<DailyStockFacilityEntity> facilities;
}
