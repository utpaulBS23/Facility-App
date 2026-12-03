import 'package:dart_mappable/dart_mappable.dart';

part 'stock_day_detail_model.mapper.dart';

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayItemModel with StockDayItemModelMappable {
  const StockDayItemModel({
    required this.stockItemId,
    this.itemCode,
    this.itemName,
    this.itemNameBn,
    this.unit,
    this.balanceBefore,
    this.isFirstEntry,
    this.entered,
    this.newQty,
    this.used,
    this.shiftStockCountId,
    this.isAdjusted,
    this.submissionsCount,
  });

  final int stockItemId;
  final String? itemCode;
  final String? itemName;
  final String? itemNameBn;
  final String? unit;
  final double? balanceBefore;
  final bool? isFirstEntry;

  /// False for an item nobody entered that day; its numbers are null.
  final bool? entered;
  final double? newQty;
  final double? used;
  final int? shiftStockCountId;
  final bool? isAdjusted;
  final int? submissionsCount;

  static const fromJson = StockDayItemModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayDetailModel with StockDayDetailModelMappable {
  const StockDayDetailModel({
    required this.facilityId,
    required this.date,
    this.facilityName,
    this.facilityNameBn,
    this.status,
    this.totalUsed,
    this.itemsEntered,
    this.updatedBy,
    this.updatedByName,
    this.updatedAt,
    this.isEdited,
    this.isLocked,
    this.lockedByName,
    this.lockedAt,
    this.canEdit,
    this.items = const [],
  });

  final int facilityId;
  final String date;
  final String? facilityName;
  final String? facilityNameBn;
  final String? status;
  final double? totalUsed;
  final int? itemsEntered;
  final int? updatedBy;
  final String? updatedByName;
  final String? updatedAt;
  final bool? isEdited;
  final bool? isLocked;
  final String? lockedByName;
  final String? lockedAt;
  final bool? canEdit;
  final List<StockDayItemModel> items;

  static const fromJson = StockDayDetailModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayDetailResponseModel with StockDayDetailResponseModelMappable {
  const StockDayDetailResponseModel({
    this.success,
    this.message,
    required this.data,
  });

  final bool? success;
  final String? message;
  final StockDayDetailModel data;

  static const fromJson = StockDayDetailResponseModelMapper.fromJson;
}
