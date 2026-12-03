import 'daily_stock_day_entity.dart';

/// How the history is scoped in time. [custom] uses [StockHistoryFilter]'s
/// `from` / `to`.
enum StockHistoryRange { all, last7Days, thisMonth, custom }

/// Query for one item's count history at a facility.
class StockHistoryFilter {
  const StockHistoryFilter({
    required this.itemId,
    this.facilityId,
    this.partnerId,
    this.range = StockHistoryRange.all,
    this.from,
    this.to,
    this.page = 1,
    this.perPage = 20,
  });

  final int itemId;
  final int? facilityId;
  final int? partnerId;
  final StockHistoryRange range;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int perPage;

  /// A range filter always has both ends, or none.
  bool get isCustom => range == StockHistoryRange.custom;

  StockHistoryFilter copyWith({
    int? facilityId,
    int? partnerId,
    StockHistoryRange? range,
    DateTime? from,
    DateTime? to,
    int? page,
    int? perPage,
  }) {
    return StockHistoryFilter(
      itemId: itemId,
      facilityId: facilityId ?? this.facilityId,
      partnerId: partnerId ?? this.partnerId,
      range: range ?? this.range,
      from: from ?? this.from,
      to: to ?? this.to,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  /// Same scope, first page — what a changed range starts from.
  StockHistoryFilter withRange(
    StockHistoryRange range, {
    DateTime? from,
    DateTime? to,
  }) {
    return StockHistoryFilter(
      itemId: itemId,
      facilityId: facilityId,
      partnerId: partnerId,
      range: range,
      from: from,
      to: to,
      perPage: perPage,
    );
  }
}

/// Query for the supervisor's facilities with their last stock update.
class DailyStockFacilitiesFilter {
  const DailyStockFacilitiesFilter({
    this.partnerId,
    this.page = 1,
    this.perPage = 20,
  });

  final int? partnerId;
  final int page;
  final int perPage;

  DailyStockFacilitiesFilter copyWith({
    int? partnerId,
    int? page,
    int? perPage,
  }) {
    return DailyStockFacilitiesFilter(
      partnerId: partnerId ?? this.partnerId,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }
}

/// Query for a facility's days list (All / Updated / Missing).
class DailyStockDaysQueryFilter {
  const DailyStockDaysQueryFilter({
    required this.facilityId,
    this.partnerId,
    this.status = DailyStockDayFilter.all,
    this.from,
    this.to,
    this.page = 1,
    this.perPage = 20,
  });

  final int facilityId;
  final int? partnerId;
  final DailyStockDayFilter status;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int perPage;

  DailyStockDaysQueryFilter copyWith({
    int? partnerId,
    DailyStockDayFilter? status,
    DateTime? from,
    DateTime? to,
    int? page,
    int? perPage,
  }) {
    return DailyStockDaysQueryFilter(
      facilityId: facilityId,
      partnerId: partnerId ?? this.partnerId,
      status: status ?? this.status,
      from: from ?? this.from,
      to: to ?? this.to,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }
}
