/// The stock item whose count history is being read (Stock History header).
class StockHistoryItemEntity {
  const StockHistoryItemEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.facilityName,
    required this.unit,
    required this.currentQty,
    required this.totalConsumed,
  });

  final int id;
  final String code;
  final String name;
  final String facilityName;

  /// Unit the balances are counted in, e.g. "piece".
  final String unit;
  final int currentQty;
  final int totalConsumed;
}
