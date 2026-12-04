import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/app_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/category_filter_chips.dart';
import '../../../core/widgets/facility_picker_sheet.dart';
import '../../../core/widgets/load_more.dart';
import '../riverpod/daily_stock_days_provider.dart';
import '../riverpod/daily_stock_overview_provider.dart';
import '../widgets/daily_stock_day_tile.dart';
import '../widgets/daily_stock_shimmer.dart';

/// A facility's days, newest first, with the ones still missing an entry.
class DailyStockDaysPage extends ConsumerStatefulWidget {
  const DailyStockDaysPage({super.key, required this.facilityId});

  final int facilityId;

  @override
  ConsumerState<DailyStockDaysPage> createState() => _DailyStockDaysPageState();
}

class _DailyStockDaysPageState extends ConsumerState<DailyStockDaysPage> {
  late int _facilityId = widget.facilityId;

  Future<void> _switchFacility(
    List<AccessibleFacilityEntity> facilities,
  ) async {
    final picked = await showModalBottomSheet<({int? facilityId})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FacilityPickerSheet(
        facilities: facilities,
        selectedFacilityId: _facilityId,
      ),
    );
    final id = picked?.facilityId;
    if (id == null || id == _facilityId) return;
    setState(() => _facilityId = id);
  }

  void _openDay(DailyStockDayEntity day) {
    if (day.isMissing) {
      // WHY: the Add entry pill is hidden without the permission; the whole
      // row must not be a way around it.
      final canCreate =
          ref
              .read(userSessionProvider)
              ?.can(UserPermission.shiftStockCountCreate) ??
          false;
      if (!canCreate) return;
      context.openPage(
        Routes.stockEntry,
        extra: (facilityId: _facilityId, date: day.date),
      );
    } else {
      context.openPage(
        Routes.dailyStockDayDetail,
        extra: (facilityId: _facilityId, date: day.date),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final daysAsync = ref.watch(dailyStockDaysProvider(_facilityId));
    final filter = ref.watch(
      dailyStockDayFilterControllerProvider(_facilityId),
    );
    final data = daysAsync.valueOrNull;
    final facilities = [
      for (final f
          in ref.watch(dailyStockOverviewProvider).valueOrNull?.facilities ??
              const [])
        AccessibleFacilityEntity(id: f.id, name: f.name, isPrimary: false),
    ];

    final title =
        data?.facilityName ??
        facilities.where((f) => f.id == _facilityId).firstOrNull?.name ??
        '';

    return Scaffold(
      backgroundColor: color.scaffoldBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        backgroundColor: color.onPrimary,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Semantics(
          button: true,
          label: context.locale.stockSwitchFacility,
          child: InkWell(
            onTap: facilities.length > 1
                ? () => _switchFacility(facilities)
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (facilities.length > 1) ...[
                  Icon(Icons.apartment_rounded, color: color.primary),
                  Gap(spacing.s8),
                ],
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyle.titleMedium.copyWith(
                      color: color.text.primary,
                    ),
                  ),
                ),
                if (facilities.length > 1)
                  Icon(Icons.keyboard_arrow_down_rounded, color: color.icon),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(spacing.s16),
            child: CategoryFilterChips<DailyStockDayFilter>(
              categories: DailyStockDayFilter.values,
              selectedCategory: filter,
              onSelected: (next) => ref
                  .read(
                    dailyStockDayFilterControllerProvider(_facilityId).notifier,
                  )
                  .select(next),
              labelBuilder: (context, f) => switch (f) {
                DailyStockDayFilter.all => context.locale.rangeAllCount(
                  data?.allCount ?? 0,
                ),
                DailyStockDayFilter.updated =>
                  context.locale.stockFilterUpdated(data?.updatedCount ?? 0),
                DailyStockDayFilter.missing =>
                  context.locale.stockFilterMissing(data?.missingCount ?? 0),
              },
            ),
          ),
          Expanded(
            child: daysAsync.when(
              loading: () => Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.s16),
                child: const DailyStockDaysShimmer(),
              ),
              error: (error, _) => AppErrorWidget(
                message: error.localizedMessage(context),
                onRetry: () =>
                    ref.invalidate(dailyStockDaysProvider(_facilityId)),
              ),
              data: (result) => LoadMoreListener(
                onLoadMore: () => ref
                    .read(dailyStockDaysProvider(_facilityId).notifier)
                    .loadMore(),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    spacing.s16,
                    0,
                    spacing.s16,
                    spacing.s16,
                  ),
                  children: [
                    Text(
                      context.locale.stockDailyEntries,
                      style: context.textStyle.titleSmall.copyWith(
                        color: color.text.secondary,
                      ),
                    ),
                    Gap(spacing.s12),
                    for (final day in result.days.items) ...[
                      DailyStockDayTile(day: day, onTap: () => _openDay(day)),
                      Gap(spacing.s12),
                    ],
                    if (result.days.hasMore) const LoadMoreFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
