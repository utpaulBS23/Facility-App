import '../common/paginated_list_entity.dart';
import 'stock_history_entry_entity.dart';
import 'stock_history_item_entity.dart';

/// One page of an item's history, with the header it belongs to.
class StockHistoryResultEntity {
  const StockHistoryResultEntity({
    required this.item,
    required this.entries,
    required this.countsByDay,
  });

  final StockHistoryItemEntity item;
  final PaginatedListEntity<StockHistoryEntryEntity> entries;

  /// Every day the item has a count, with how many — drives the calendar dots
  /// and the "Show N counts" button. Not limited to the current range.
  final Map<DateTime, int> countsByDay;

  StockHistoryResultEntity withNextPage(StockHistoryResultEntity next) {
    return StockHistoryResultEntity(
      item: item,
      entries: entries.appended(next.entries),
      countsByDay: countsByDay,
    );
  }
}
