import '../common/paginated_list_entity.dart';

enum DailyStockDayStatus { updated, missing }

/// Which days the days list shows.
enum DailyStockDayFilter { all, updated, missing }

class DailyStockDayEntity {
  const DailyStockDayEntity({
    required this.date,
    required this.status,
    this.by,
    this.updatedAt,
    this.consumed,
    this.isLocked = false,
  });

  final DateTime date;
  final DailyStockDayStatus status;
  final String? by;
  final DateTime? updatedAt;
  final int? consumed;

  /// A locked day can no longer be edited.
  final bool isLocked;

  bool get isMissing => status == DailyStockDayStatus.missing;
}

/// One page of a facility's days, with the counts the filter chips show.
class DailyStockDaysResultEntity {
  const DailyStockDaysResultEntity({
    required this.facilityId,
    required this.facilityName,
    required this.updatedCount,
    required this.missingCount,
    required this.days,
  });

  final int facilityId;
  final String facilityName;
  final int updatedCount;
  final int missingCount;
  final PaginatedListEntity<DailyStockDayEntity> days;

  int get allCount => updatedCount + missingCount;

  DailyStockDaysResultEntity withNextPage(DailyStockDaysResultEntity next) {
    return DailyStockDaysResultEntity(
      facilityId: facilityId,
      facilityName: facilityName,
      updatedCount: updatedCount,
      missingCount: missingCount,
      days: days.appended(next.days),
    );
  }
}
