import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/base.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/stock_history/daily_stock_facility_entity.dart';

part 'daily_stock_overview_provider.g.dart';

/// The supervisor's facilities and how current each one's stock is.
@riverpod
Future<DailyStockOverviewEntity> dailyStockOverview(Ref ref) async {
  final result = await ref.read(getDailyStockOverviewUseCaseProvider).call();

  return switch (result) {
    Success(:final data?) => data,
    Error(:final error) => throw error,
    _ => throw Failure.emptyResponse('get daily stock overview'),
  };
}
