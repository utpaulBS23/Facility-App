import 'package:dart_mappable/dart_mappable.dart';

import '../common/pagination_meta_model.dart';

part 'stock_day_facility_model.mapper.dart';

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayFacilityModel with StockDayFacilityModelMappable {
  const StockDayFacilityModel({
    required this.facilityId,
    this.facilityName,
    this.facilityNameBn,
    this.address,
    this.addressBn,
    this.lastUpdatedDate,
    this.lastUpdatedAt,
    this.lastUpdatedBy,
    this.daysAgo,
    this.consumed,
  });

  final int facilityId;
  final String? facilityName;
  final String? facilityNameBn;
  final String? address;
  final String? addressBn;

  /// All five are null for a facility that never had an entry.
  final String? lastUpdatedDate;
  final String? lastUpdatedAt;
  final String? lastUpdatedBy;
  final int? daysAgo;
  final double? consumed;

  static const fromJson = StockDayFacilityModelMapper.fromJson;
}

@MappableClass(
  caseStyle: CaseStyle.snakeCase,
  generateMethods: GenerateMethods.decode,
)
class StockDayFacilityListResponseModel
    with StockDayFacilityListResponseModelMappable {
  const StockDayFacilityListResponseModel({
    this.success,
    this.message,
    this.today,
    this.data = const [],
    this.meta,
  });

  final bool? success;
  final String? message;

  /// The server's calendar date (Asia/Dhaka).
  final String? today;
  final List<StockDayFacilityModel> data;
  final PaginationMetaModel? meta;

  static const fromJson = StockDayFacilityListResponseModelMapper.fromJson;
}
