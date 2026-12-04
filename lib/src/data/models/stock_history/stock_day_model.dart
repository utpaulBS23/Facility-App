import 'package:dart_mappable/dart_mappable.dart';

import '../common/pagination_meta_model.dart';

part 'stock_day_model.mapper.dart';

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayModel with StockDayModelMappable {
  const StockDayModel({
    required this.date,
    this.status,
    this.totalUsed,
    this.itemsCount,
    this.updatedBy,
    this.updatedByName,
    this.updatedAt,
    this.isEdited,
    this.isLocked,
  });

  final String date;
  final String? status;
  final double? totalUsed;
  final int? itemsCount;
  final int? updatedBy;
  final String? updatedByName;
  final String? updatedAt;
  final bool? isEdited;
  final bool? isLocked;

  static const fromJson = StockDayModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayFacilityRefModel with StockDayFacilityRefModelMappable {
  const StockDayFacilityRefModel({required this.id, this.name, this.nameBn});

  final int id;
  final String? name;
  final String? nameBn;

  static const fromJson = StockDayFacilityRefModelMapper.fromJson;
}

/// Whole-range counts for the tabs, and the dates that already have an entry.
@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDaysSummaryModel with StockDaysSummaryModelMappable {
  const StockDaysSummaryModel({
    this.all,
    this.updated,
    this.missing,
    this.entryDates = const [],
  });

  final int? all;
  final int? updated;
  final int? missing;
  final List<String> entryDates;

  static const fromJson = StockDaysSummaryModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayListResponseModel with StockDayListResponseModelMappable {
  const StockDayListResponseModel({
    this.success,
    this.message,
    this.facility,
    this.data = const [],
    this.meta,
    this.summary,
  });

  final bool? success;
  final String? message;
  final StockDayFacilityRefModel? facility;
  final List<StockDayModel> data;
  final PaginationMetaModel? meta;
  final StockDaysSummaryModel? summary;

  static const fromJson = StockDayListResponseModelMapper.fromJson;
}
