import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../../../domain/entities/stock_history/stock_history_payloads.dart';

part 'daily_stock_day_detail_provider.g.dart';

/// One saved day of a facility: who updated it, and every item's numbers.
@riverpod
Future<DailyStockDayDetailEntity> dailyStockDayDetail(
  Ref ref, {
  required int facilityId,
  required DateTime date,
}) async {
  final result = await ref
      .read(getDailyStockDayDetailUseCaseProvider)
      .call(StockDayRequestEntity(facilityId: facilityId, date: date));

  return switch (result) {
    Success(:final data?) => data,
    Error(:final error) => throw error,
    _ => throw Failure.emptyResponse('get daily stock day detail'),
  };
}
