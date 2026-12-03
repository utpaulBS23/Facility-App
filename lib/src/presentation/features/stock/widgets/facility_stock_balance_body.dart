import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock/facility_stock_balance_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../core/router/app_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../riverpod/facility_stock_balance_provider.dart';
import 'facility_balance_card.dart';
import 'stock_stat_tile.dart';

class FacilityStockBalanceBody extends ConsumerWidget {
  const FacilityStockBalanceBody({super.key, required this.facilityId});

  final int? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    // WHY the same skeleton while the facility id is still unknown: the page
    // is about to load the balance for it.
    // WHY shrinkWrap: the page wraps this body in a SingleChildScrollView, so
    // the height is unbounded.
    final shimmer = ListPageShimmer(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      header: const SummaryCardShimmer(count: 3),
      itemBuilder: (_) => const TwoLineItemShimmer(),
    );

    if (facilityId == null) return shimmer;

    final balanceAsync = ref.watch(
      facilityStockBalanceProvider(facilityId: facilityId),
    );

    return balanceAsync.when(
      loading: () => shimmer,
      error: (err, _) => AppErrorWidget(
        message: err.toString(),
        onRetry: () => ref.invalidate(
          facilityStockBalanceProvider(facilityId: facilityId),
        ),
      ),
      data: (result) {
        final items = result.items;
        final summary = result.summary;

        int statusPriority(FacilityStockStatus status) {
          return switch (status) {
            FacilityStockStatus.out => 0,
            FacilityStockStatus.low => 1,
            FacilityStockStatus.ok => 2,
            FacilityStockStatus.unknown => 3,
          };
        }

        final sortedItems = List<FacilityStockBalanceEntity>.from(items)
          ..sort(
            (a, b) =>
                statusPriority(a.status).compareTo(statusPriority(b.status)),
          );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // WHY one bordered card: the leave and supply summaries are drawn
            // this way (outer card, tinted tiles inside).
            Container(
              padding: EdgeInsets.all(spacing.s8),
              decoration: BoxDecoration(
                color: color.onPrimary,
                border: Border.all(color: color.borderSubtle),
                borderRadius: BorderRadius.circular(
                  context.dimensions.radius.r12,
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StockStatTile(
                        value: context.numbers.integer(summary.outCount),
                        label: context.locale.outOfStock,
                        backgroundColor: color.errorAlt,
                        textColor: color.error,
                      ),
                    ),
                    Gap(spacing.s6),
                    Expanded(
                      child: StockStatTile(
                        value: context.numbers.integer(summary.lowCount),
                        label: context.locale.lowStock,
                        backgroundColor: color.warningAlt,
                        textColor: color.warning,
                      ),
                    ),
                    Gap(spacing.s6),
                    Expanded(
                      child: StockStatTile(
                        value: context.numbers.integer(summary.okCount),
                        label: context.locale.healthy,
                        backgroundColor: color.successAlt,
                        textColor: color.success,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Gap(spacing.s16),
            if (sortedItems.isEmpty)
              Center(
                child: Text(
                  context.locale.noStockCountRecorded,
                  style: context.textStyle.bodyMedium.copyWith(
                    color: color.text.secondary,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedItems.length,
                separatorBuilder: (context, index) => Gap(spacing.s12),
                itemBuilder: (context, index) {
                  final item = sortedItems[index];

                  return PermissionSetScope(
                    builder: (context, held) => FacilityBalanceCard(
                      item: item,
                      onTap:
                          held.contains(UserPermission.facilityStockTargetView)
                          ? () => context.openPage(
                              Routes.stockHistory,
                              extra: (item.facilityId, item.stockItemId),
                            )
                          : null,
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
