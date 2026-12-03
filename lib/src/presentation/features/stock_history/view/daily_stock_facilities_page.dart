import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_facility_entity.dart';
import '../../../core/router/app_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/stat_card.dart';
import '../riverpod/daily_stock_overview_provider.dart';
import '../utils/stock_history_format.dart';
import '../widgets/daily_stock_facility_card.dart';
import '../widgets/daily_stock_shimmer.dart';

/// The supervisor's facilities, with how current each one's stock is.
class DailyStockFacilitiesPage extends ConsumerWidget {
  const DailyStockFacilitiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(dailyStockOverviewProvider);

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(
        title: context.locale.dailyStock,
        subtitle: context.stockDate(
          overviewAsync.valueOrNull?.today ?? DateTime.now(),
        ),
      ),
      body: overviewAsync.when(
        loading: () => const DailyStockFacilitiesShimmer(),
        error: (error, _) => AppErrorWidget(
          message: error.localizedMessage(context),
          onRetry: () => ref.invalidate(dailyStockOverviewProvider),
        ),
        data: (overview) => _FacilitiesList(overview: overview),
      ),
    );
  }
}

class _FacilitiesList extends StatelessWidget {
  const _FacilitiesList({required this.overview});

  final DailyStockOverviewEntity overview;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return ListView(
      padding: EdgeInsets.all(spacing.s16),
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                value: context.stockQty(overview.overdueCount),
                label: context.locale.stockOverdue,
                emphasize: overview.overdueCount > 0,
              ),
            ),
            Gap(spacing.s12),
            Expanded(
              child: StatCard(
                value: context.stockQty(overview.updatedThisWeekCount),
                label: context.locale.stockUpdatedThisWeek,
              ),
            ),
          ],
        ),
        Gap(spacing.s16),
        Text(
          context.locale.stockYourFacilities,
          style: context.textStyle.titleSmall.copyWith(
            color: context.color.text.secondary,
          ),
        ),
        Gap(spacing.s12),
        for (final facility in overview.facilities) ...[
          DailyStockFacilityCard(
            facility: facility,
            today: overview.today,
            onTap: () =>
                context.openPage(Routes.dailyStockDays, extra: facility.id),
          ),
          Gap(spacing.s12),
        ],
      ],
    );
  }
}
