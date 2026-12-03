import 'paginated_list_mapper.dart';
import '../../domain/entities/stock/facility_stock_balance_entity.dart';
import '../models/stock/facility_stock_balance_model.dart';

extension FacilityStockBalanceModelMapperExtension
    on FacilityStockBalanceModel {
  FacilityStockBalanceEntity toEntity() {
    return FacilityStockBalanceEntity(
      facilityId: facilityId,
      facilityName: facilityName,
      facilityNameBn: facilityNameBn ?? '',
      stockItemId: stockItemId,
      itemCode: itemCode,
      itemName: itemName,
      itemNameBn: itemNameBn ?? '',
      unit: unit,
      currentQty: currentQty,
      thresholdQty: thresholdQty,
      status: FacilityStockStatus.fromWireString(status),
      lastCountedAt: lastCountedAt,
      thresholdUpdatedBy: thresholdUpdatedBy,
      thresholdUpdatedAt: thresholdUpdatedAt,
    );
  }
}

extension FacilityStockBalanceSummaryModelMapperExtension
    on FacilityStockBalanceSummaryModel {
  FacilityStockBalanceSummaryEntity toEntity() {
    return FacilityStockBalanceSummaryEntity(
      outCount: outCount ?? 0,
      lowCount: lowCount ?? 0,
      okCount: okCount ?? 0,
    );
  }
}

extension FacilityStockBalanceListResponseModelMapperExtension
    on FacilityStockBalanceListResponseModel {
  List<FacilityStockBalanceEntity> toEntityList() {
    return data.map((model) => model.toEntity()).toList();
  }

  FacilityStockBalanceResultEntity toEntity() {
    final page = meta?.toPaginated(toEntityList());

    return FacilityStockBalanceResultEntity(
      items: toEntityList(),
      currentPage: page?.currentPage ?? 1,
      hasMore: page?.hasMore ?? false,
      summary:
          summary?.toEntity() ?? const FacilityStockBalanceSummaryEntity.zero(),
    );
  }
}
