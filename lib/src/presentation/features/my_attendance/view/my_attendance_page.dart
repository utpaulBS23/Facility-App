import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/my_attendance_entity.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/month_filter_button.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../riverpod/my_attendance_provider.dart';
import '../widgets/my_attendance_item.dart';
import '../../../../core/utils/api_date.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/my_attendance_stats_card.dart';

class MyAttendancePage extends ConsumerStatefulWidget {
  const MyAttendancePage({super.key});

  @override
  ConsumerState<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends ConsumerState<MyAttendancePage> {
  late DateTime _monthStart;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _monthStart = DateTime(now.year, now.month);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  void _fetch() {
    final now = DateTime.now();
    final isCurrentMonth =
        _monthStart.year == now.year && _monthStart.month == now.month;
    final monthEnd = DateTime(_monthStart.year, _monthStart.month + 1, 0);
    final toDay = isCurrentMonth ? now : monthEnd;

    ref
        .read(myAttendanceProvider.notifier)
        .fetch(
          fromDay: ApiDate.date(_monthStart),
          toDay: ApiDate.date(toDay),
        );
  }

  void _onMonthSelected(DateTime date) {
    setState(() => _monthStart = DateTime(date.year, date.month));
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myAttendanceProvider);
    final spacing = context.dimensions.spacing;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.myAttendance,
        fallbackTitle: context.locale.myAttendance,
        actions: [
          MonthFilterButton(
            month: _monthStart,
            lastDate: DateTime.now(),
            onSelected: _onMonthSelected,
          ),
        ],
      ),
      body: state.when(
        data: (overview) => RefreshIndicator(
          onRefresh: () async => _fetch(),
          child: overview.items.isEmpty
              ? const _MyAttendanceEmptyState()
              : ListView.separated(
                  padding: EdgeInsets.all(spacing.s16),
                  itemCount: overview.items.length + 1,
                  separatorBuilder: (_, _) => Gap(spacing.s10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _MyAttendanceStatsCard(stats: overview.stats);
                    }
                    final item = overview.items[index - 1];
                    return MyAttendanceItem(
                      item: item,
                      onTap: () => context.pushNamed(
                        Routes.supervisorAttendanceDetails,
                        extra: (userId: item.userId, date: item.date),
                      ),
                    );
                  },
                ),
        ),
        loading: () => ListPageShimmer(
          header: const SummaryCardShimmer(),
          itemBuilder: (_) => const AttendanceItemShimmer(),
        ),
        error: (err, _) => Center(child: Text(err.localizedMessage(context))),
      ),
    );
  }
}

class _MyAttendanceEmptyState extends StatelessWidget {
  const _MyAttendanceEmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Padding(
          padding: EdgeInsets.only(top: context.dimensions.spacing.s96),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 48,
                  color: context.color.icon,
                ),
                Gap(context.dimensions.spacing.s16),
                Text(
                  context.locale.noAttendanceFound,
                  style: context.textStyle.bodyMedium.copyWith(
                    color: context.color.text.secondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
