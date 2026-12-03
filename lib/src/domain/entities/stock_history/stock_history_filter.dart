/// How the history is scoped in time. [custom] uses [StockHistoryFilter]'s
/// `from` / `to`.
enum StockHistoryRange { all, last7Days, thisMonth, custom }

class StockHistoryFilter {
  const StockHistoryFilter({
    this.range = StockHistoryRange.all,
    this.from,
    this.to,
    this.page = 1,
    this.perPage = 20,
  });

  final StockHistoryRange range;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int perPage;

  /// A range filter always has both ends, or none.
  bool get isCustom => range == StockHistoryRange.custom;

  StockHistoryFilter copyWith({
    StockHistoryRange? range,
    DateTime? from,
    DateTime? to,
    int? page,
    int? perPage,
  }) {
    return StockHistoryFilter(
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
      range: range,
      from: from,
      to: to,
      perPage: perPage,
    );
  }
}
