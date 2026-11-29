import 'package:flutter/material.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock/facility_stock_balance_entity.dart';
import '../../../core/theme/theme.dart';

extension FacilityStockStatusLocalization on FacilityStockStatus {
  String localizedName(BuildContext context) {
    return switch (this) {
      FacilityStockStatus.ok => context.locale.healthy,
      FacilityStockStatus.low => context.locale.low,
      FacilityStockStatus.out => context.locale.outOfStock,
      FacilityStockStatus.unknown => context.locale.notAvailable,
    };
  }

  Color statusColor(BuildContext context) {
    return switch (this) {
      FacilityStockStatus.ok => context.color.success,
      FacilityStockStatus.low => context.color.warning,
      FacilityStockStatus.out => context.color.error,
      FacilityStockStatus.unknown => context.color.text.secondary,
    };
  }
}