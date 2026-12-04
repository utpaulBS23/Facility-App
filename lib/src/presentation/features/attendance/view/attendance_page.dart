import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/attendance_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/my_attendance_entity.dart';
import '../../../../core/utils/api_date.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/gen/assets.gen.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/duration_formatter.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/filter_icon_button.dart';
import '../../../core/widgets/filter_sheet.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/month_filter_button.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/picker_sheet_states.dart';
import '../../../core/widgets/app_time_field.dart';
import '../../my_attendance/widgets/my_attendance_item.dart';
import '../riverpod/attendance_provider.dart';
import '../riverpod/supervisor_attendance_provider.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/attendance_approve_reject_bar.dart';
part '../widgets/attendance_body.dart';
part '../widgets/attendance_filter_sheet.dart';
part '../widgets/attendance_detail_check_card.dart';
part '../widgets/attendance_detail_info_card.dart';
part '../widgets/attendance_detail_main_card.dart';
part '../widgets/attendance_detail_selfie_card.dart';
part '../widgets/attendance_detail_supervisor_card.dart';
part '../widgets/attendance_detail_tiles.dart';
part '../widgets/attendance_details_body.dart';
part '../widgets/attendance_list_item.dart';
part '../widgets/attendance_stats_card.dart';
part '../widgets/attendance_supervisors_body.dart';
part '../widgets/attendance_status_tag.dart';
part 'attendance_details_page.dart';

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage>
    with WidgetsBindingObserver {
  late String _selectedMonth;
  // WHY nullable, separate from _selectedMonth: picking a specific day
  // overrides the month range for that query; picking a month (in the filter
  // sheet) clears it back to whole-month mode — only one is active at a time.
  DateTime? _selectedDate;
  int? _selectedFacilityId;
  int? _selectedUserId;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = DateTime.now();
    _selectedMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    // WHY today by default: the page opens on who is in right now, not on a
    // whole month. Picking a month clears it.
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedFacilityId = _defaultFacilityId;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  // WHY month derives from the picked date, not _selectedMonth: the API
  // clamps from_day/to_day inside month — a day outside the currently
  // selected month would otherwise be clamped away to an empty result (see
  // Attendance Monthly Overview API reference §"Query parameters").
  String get _month {
    if (_selectedDate != null) {
      return '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}';
    }
    return _selectedMonth;
  }

  String? get _fromDay {
    if (_selectedDate == null) return null;
    final date = _selectedDate!;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String? get _toDay => _fromDay;

  // WHY a separate range for supervisors: that endpoint has no `month`
  // param, only a day range. A picked day is a one-day range; a month runs
  // to its last day, capped at today since nothing exists in the future.
  ({String from, String to}) get _supervisorRange {
    final date = _selectedDate;
    if (date != null) {
      final day = ApiDate.date(date);
      return (from: day, to: day);
    }
    final parts = _selectedMonth.split('-');
    final start = DateTime(int.parse(parts[0]), int.parse(parts[1]));
    final monthEnd = DateTime(start.year, start.month + 1, 0);
    final now = DateTime.now();
    return (
      from: ApiDate.date(start),
      to: ApiDate.date(monthEnd.isAfter(now) ? now : monthEnd),
    );
  }

  // WHY: a picked day counts only when it is today; otherwise the selected
  // month counts, so the current month still includes today.
  bool get _includesToday {
    final now = DateTime.now();
    final date = _selectedDate;
    if (date != null) {
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }
    return _selectedMonth ==
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      if (ref.read(selectedAttendanceTabProvider) ==
          AttendanceTab.supervisors) {
        final range = _supervisorRange;
        ref
            .read(
              supervisorAttendanceProvider(
                fromDay: range.from,
                toDay: range.to,
                facilityId: _selectedFacilityId,
              ).notifier,
            )
            .loadMore();
        return;
      }
      ref
          .read(
            monthlyAttendanceOverviewProvider(
              _month,
              facilityId: _selectedFacilityId,
              userId: _selectedUserId,
              fromDay: _fromDay,
              toDay: _toDay,
            ).notifier,
          )
          .loadMore(
            month: _month,
            facilityId: _selectedFacilityId,
            userId: _selectedUserId,
            fromDay: _fromDay,
            toDay: _toDay,
          );
    }
  }

  // WHY: the app can sit backgrounded for a while — check-ins/outs done
  // elsewhere in that time (or on another device) would otherwise show stale
  // until the user manually changes the month filter.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onRefresh();
  }

  Future<void> _onRefresh() async {
    ref.invalidate(monthlyAttendanceOverviewProvider);
    try {
      await ref.read(
        monthlyAttendanceOverviewProvider(
          _month,
          facilityId: _selectedFacilityId,
          userId: _selectedUserId,
          fromDay: _fromDay,
          toDay: _toDay,
        ).future,
      );
    } catch (_) {
      // WHY swallowed: a failed background refresh (expired session, no
      // network) shouldn't crash the app — a 401 is already handled globally
      // by the token interceptor (logout/redirect); other failures just
      // leave the list showing its last-known state, same as before this
      // refresh was attempted.
    }
  }

  int? get _defaultFacilityId {
    final facilities = ref.read(userSessionProvider)?.accessibleFacilities;
    if (facilities == null || facilities.isEmpty) return null;
    for (final facility in facilities) {
      if (facility.isPrimary) return facility.id;
    }
    return facilities.first.id;
  }

  void _onItemTap(AttendanceItemEntity item) {
    context.pushNamed(Routes.attendanceDetails, extra: item);
  }

  void _onSupervisorTap(MyAttendanceItemEntity item) {
    context.pushNamed(
      Routes.supervisorAttendanceDetails,
      extra: (userId: item.userId, date: item.date),
    );
  }

  void _onApplyLeave() {
    context.pushNamed(Routes.applyLeave);
  }

  _AttendanceFilters get _currentFilters {
    final parts = _selectedMonth.split('-');
    return _AttendanceFilters(
      tab: ref.read(selectedAttendanceTabProvider),
      month: DateTime(int.parse(parts[0]), int.parse(parts[1])),
      date: _selectedDate,
      facilityId: _selectedFacilityId,
      userId: _selectedUserId,
    );
  }

  // WHY today and the primary facility: what the page opens on, so Reset and
  // the active-filter dot both measure against it.
  _AttendanceFilters get _defaultFilters {
    final now = DateTime.now();
    return _AttendanceFilters(
      tab: AttendanceTab.attendants,
      month: DateTime(now.year, now.month),
      date: DateTime(now.year, now.month, now.day),
      facilityId: _defaultFacilityId,
      userId: null,
    );
  }

  Future<void> _openFilters() async {
    final session = ref.read(userSessionProvider);
    final facilities =
        session?.accessibleFacilities ?? const <AccessibleFacilityEntity>[];
    final canSeeSupervisors =
        session?.canAny(const [UserPermission.supervisorAttendanceView]) ??
        false;
    final canPickAttendant =
        session?.canAny(const [
          UserPermission.supervisorAttendanceView,
          UserPermission.attendanceApprove,
        ]) ??
        false;

    final result = await showFilterSheet<_AttendanceFilters>(
      context,
      initial: _currentFilters,
      defaults: _defaultFilters,
      sectionsBuilder: (context, draft, onChanged) =>
          _attendanceFilterSections(
            context,
            draft: draft,
            onChanged: onChanged,
            facilities: facilities,
            canSeeSupervisors: canSeeSupervisors,
            canPickAttendant: canPickAttendant,
          ),
    );
    if (result == null) return;

    final month =
        '${result.month.year}-${result.month.month.toString().padLeft(2, '0')}';
    setState(() {
      _selectedMonth = month;
      _selectedDate = result.date;
      _selectedFacilityId = result.facilityId;
      _selectedUserId = result.userId;
    });
    ref.read(selectedAttendanceTabProvider.notifier).selectTab(result.tab);
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(selectedAttendanceTabProvider);
    final isSupervisors = tab == AttendanceTab.supervisors;
    ref.listen(selectedAttendanceTabProvider, (previous, next) {
      // WHY: the attendant picked on one tab means nothing on the other.
      if (previous != next) setState(() => _selectedUserId = null);
    });
    // WHY only the active tab's provider is watched: the other one would
    // fetch in the background for nothing.
    final state = isSupervisors
        ? null
        : ref.watch(
            monthlyAttendanceOverviewProvider(
              _month,
              facilityId: _selectedFacilityId,
              userId: _selectedUserId,
              fromDay: _fromDay,
              toDay: _toDay,
            ),
          );
    final range = _supervisorRange;
    final supervisorsProvider = supervisorAttendanceProvider(
      fromDay: range.from,
      toDay: range.to,
      facilityId: _selectedFacilityId,
    );
    final supervisorsState = isSupervisors
        ? ref.watch(supervisorsProvider)
        : null;
    final spacing = context.dimensions.spacing;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.attendance,
        fallbackTitle: context.locale.attendance,
        isTabByDefault: true,
        actions: [
          // WHY one icon: the date, facility, attendant and tab icons crowded
          // the title; they live in the filter sheet now.
          FilterIconButton(
            hasActiveFilter: _currentFilters != _defaultFilters,
            onPressed: _openFilters,
          ),
          Gap(spacing.s8),
        ],
      ),
      body: isSupervisors
          ? supervisorsState!.when(
              data: (overview) => _AttendanceSupervisorsBody(
                overview: overview,
                singleDay: range.from == range.to,
                scrollController: _scrollController,
                onItemTap: _onSupervisorTap,
                onRefresh: () async => ref.invalidate(supervisorsProvider),
              ),
              loading: () => ListPageShimmer(
                header: const SummaryCardShimmer(),
                itemBuilder: (_) => const AttendanceItemShimmer(),
              ),
              error: (err, _) =>
                  Center(child: Text(err.localizedMessage(context))),
            )
          : state!.when(
              data: (summary) => PermissionGate(
                permissions: [UserPermission.leaveRequest],
                builder: (context, isGranted) => _AttendanceBody(
                  summary: summary,
                  showNotCheckedIn: _includesToday,
                  onItemTap: _onItemTap,
                  onApplyLeave: _onApplyLeave,
                  showApplyLeave: isGranted,
                  onRefresh: _onRefresh,
                  scrollController: _scrollController,
                ),
              ),
              loading: () => ListPageShimmer(
                header: const SummaryCardShimmer(),
                itemBuilder: (_) => const AttendantItemShimmer(),
              ),
              error: (err, _) =>
                  Center(child: Text(err.localizedMessage(context))),
            ),
    );
  }
}

