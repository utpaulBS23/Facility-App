import 'package:dart_mappable/dart_mappable.dart';

import '../common/pagination_meta_model.dart';
import 'stock_day_model.dart';

part 'stock_history_model.mapper.dart';

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockHistoryItemModel with StockHistoryItemModelMappable {
  const StockHistoryItemModel({
    required this.id,
    this.itemCode,
    this.name,
    this.nameBn,
    this.unit,
  });

  final int id;
  final String? itemCode;
  final String? name;
  final String? nameBn;
  final String? unit;

  static const fromJson = StockHistoryItemModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockHistoryEntryModel with StockHistoryEntryModelMappable {
  const StockHistoryEntryModel({
    required this.id,
    this.shiftDate,
    this.countDate,
    this.slot,
    this.reportedAt,
    this.reportedBy,
    this.reportedByName,
    this.reportedByNameBn,
    this.prevQty,
    this.currentQty,
    this.consumed,
    this.restocked,
    this.photoUrl,
    this.isFirstCount,
    this.isEdited,
    this.changedFrom,
    this.editReason,
    this.editedByName,
    this.isLateEntry,
  });

  final int id;
  final String? shiftDate;
  final String? countDate;
  final String? slot;
  final String? reportedAt;
  final int? reportedBy;
  final String? reportedByName;
  final String? reportedByNameBn;
  final double? prevQty;
  final double? currentQty;
  final double? consumed;
  final double? restocked;
  final String? photoUrl;
  final bool? isFirstCount;
  final bool? isEdited;
  final double? changedFrom;
  final String? editReason;
  final String? editedByName;
  final bool? isLateEntry;

  static const fromJson = StockHistoryEntryModelMapper.fromJson;
}

/// Unlike the other lists, this endpoint nests `meta` inside `data`.
@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockHistoryDataModel with StockHistoryDataModelMappable {
  const StockHistoryDataModel({
    required this.item,
    this.facility,
    this.currentQty,
    this.totalConsumed,
    this.countsLogged,
    this.countDates = const [],
    this.entries = const [],
    this.meta,
  });

  final StockHistoryItemModel item;
  final StockDayFacilityRefModel? facility;
  final double? currentQty;
  final double? totalConsumed;
  final int? countsLogged;
  final List<String> countDates;
  final List<StockHistoryEntryModel> entries;
  final PaginationMetaModel? meta;

  static const fromJson = StockHistoryDataModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockHistoryResponseModel with StockHistoryResponseModelMappable {
  const StockHistoryResponseModel({
    this.success,
    this.message,
    required this.data,
  });

  final bool? success;
  final String? message;
  final StockHistoryDataModel data;

  static const fromJson = StockHistoryResponseModelMapper.fromJson;
}
