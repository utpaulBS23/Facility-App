import '../../../core/utils/localized_text.dart';

enum FacilityStockStatus {
  ok,
  low,
  out,
  unknown;

  static FacilityStockStatus fromWireString(String? raw) {
    return switch (raw?.toLowerCase()) {
      'ok' => FacilityStockStatus.ok,
      'low' => FacilityStockStatus.low,
      'out' => FacilityStockStatus.out,
      _ => FacilityStockStatus.unknown,
    };
  }

  String toWireString() {
    return switch (this) {
      FacilityStockStatus.ok => 'ok',
      FacilityStockStatus.low => 'low',
      FacilityStockStatus.out => 'out',
      FacilityStockStatus.unknown => 'unknown',
    };
  }
}

class FacilityStockBalanceEntity {
  const FacilityStockBalanceEntity({
    required this.facilityId,
    required this.facilityName,
    this.facilityNameBn = '',
    required this.stockItemId,
    required this.itemCode,
    required this.itemName,
    this.itemNameBn = '',
    required this.unit,
    required this.currentQty,
    this.thresholdQty,
    required this.status,
    this.lastCountedAt,
    this.thresholdUpdatedBy,
    this.thresholdUpdatedAt,
  });

  final int facilityId;
  final String facilityName;
  final String facilityNameBn;
  final int stockItemId;
  final String itemCode;
  final String itemName;
  final String itemNameBn;
  final String unit;
  final double currentQty;
  final double? thresholdQty;
  final FacilityStockStatus status;
  final String? lastCountedAt;
  final String? thresholdUpdatedBy;
  final String? thresholdUpdatedAt;

  String localizedFacilityName(String languageCode) =>
      localizedText(languageCode, facilityName, facilityNameBn);

  String localizedItemName(String languageCode) =>
      localizedText(languageCode, itemName, itemNameBn);
}

class FacilityStockBalanceSummaryEntity {
  const FacilityStockBalanceSummaryEntity({
    required this.outCount,
    required this.lowCount,
    required this.okCount,
  });

  const FacilityStockBalanceSummaryEntity.zero()
      : outCount = 0,
        lowCount = 0,
        okCount = 0;

  final int outCount;
  final int lowCount;
  final int okCount;
}

class FacilityStockBalanceResultEntity {
  const FacilityStockBalanceResultEntity({
    required this.items,
    required this.summary,
    this.currentPage = 1,
    this.hasMore = false,
  });

  final List<FacilityStockBalanceEntity> items;
  final FacilityStockBalanceSummaryEntity summary;
  final int currentPage;
  final bool hasMore;
}
