import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../core/base/failure.dart';
import '../../../../core/base/result.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/task_occurrence_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/filter_icon_button.dart';
import '../../../core/widgets/filter_sheet.dart';
import '../../../core/widgets/horizontal_date_picker.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/staff_tile.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/task_occurrence_reassign_provider.dart';
import '../riverpod/task_occurrences_provider.dart';
import '../../../../core/utils/api_date.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/occurrence_reassign_sheet.dart';
part '../widgets/occurrence_stats_header.dart';
part '../widgets/occurrence_slot_card.dart';
part '../widgets/occurrence_status_chip.dart';
part '../widgets/occurrence_status_filter_sheet.dart';

enum _OccurrenceStatusFilter { all, pending, onTime, late, missed }

List<TaskOccurrenceEntity> _filterOccurrences(
  List<TaskOccurrenceEntity> occurrences,
  _OccurrenceStatusFilter filter,
) {
  return switch (filter) {
    _OccurrenceStatusFilter.all => occurrences,
    _OccurrenceStatusFilter.pending =>
      occurrences
          .where((o) => o.status == TaskOccurrenceStatus.pending)
          .toList(),
    _OccurrenceStatusFilter.onTime =>
      occurrences
          .where((o) => o.status == TaskOccurrenceStatus.onTime)
          .toList(),
    _OccurrenceStatusFilter.late =>
      occurrences.where((o) => o.status == TaskOccurrenceStatus.late).toList(),
    _OccurrenceStatusFilter.missed =>
      occurrences
          .where((o) => o.status == TaskOccurrenceStatus.missed)
          .toList(),
  };
}

String _occurrenceStatusFilterLabel(
  BuildContext context,
  _OccurrenceStatusFilter filter,
) => switch (filter) {
  _OccurrenceStatusFilter.all => context.locale.all,
  _OccurrenceStatusFilter.pending => context.locale.occurrenceStatsPending,
  _OccurrenceStatusFilter.onTime => context.locale.occurrenceStatsOnTime,
  _OccurrenceStatusFilter.late => context.locale.occurrenceStatsLate,
  _OccurrenceStatusFilter.missed => context.locale.occurrenceStatsMissed,
};

/// The facility and status the board is scoped to.
typedef _OccurrenceFilter = ({
  int? facilityId,
  _OccurrenceStatusFilter status,
});

class OccurrencePage extends ConsumerStatefulWidget {
  const OccurrencePage({super.key});

  @override
  ConsumerState<OccurrencePage> createState() => _OccurrencePageState();
}

class _OccurrencePageState extends ConsumerState<OccurrencePage> {
  late DateTime _selectedDate;
  int? _selectedFacilityId;
  _OccurrenceStatusFilter _selectedFilter = _OccurrenceStatusFilter.all;
  bool _pullRefreshing = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedFacilityId = _defaultFacilityId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch(_selectedDate));
  }

  int? get _defaultFacilityId {
    final facilities = ref.read(userSessionProvider)?.accessibleFacilities;
    if (facilities == null || facilities.isEmpty) return null;
    for (final facility in facilities) {
      if (facility.isPrimary) return facility.id;
    }
    return facilities.first.id;
  }

  void _fetch(DateTime date) {
    final facilityId = _selectedFacilityId;
    if (facilityId == null) return;
    ref
        .read(taskOccurrencesProvider.notifier)
        .fetch(
          facilityId: facilityId,
          date: ApiDate.date(date),
        );
  }

  void _onDateChanged(DateTime date) {
    setState(() => _selectedDate = date);
    _fetch(date);
  }

  /// WHY [_pullRefreshing]: the board dims itself and shows a spinner while a
  /// refetch is in flight; the pull indicator already says that, so the
  /// overlay is suppressed for a pull.
  Future<void> _onRefresh() async {
    final facilityId = _selectedFacilityId;
    if (facilityId == null) return;
    setState(() => _pullRefreshing = true);
    try {
      await ref
          .read(taskOccurrencesProvider.notifier)
          .fetch(facilityId: facilityId, date: ApiDate.date(_selectedDate));
    } finally {
      if (mounted) setState(() => _pullRefreshing = false);
    }
  }

  void _openChecklist(BuildContext context, TaskOccurrenceEntity occurrence) {
    context.pushNamed(Routes.occurrenceChecklist, extra: occurrence);
  }

  _OccurrenceFilter get _currentFilter =>
      (facilityId: _selectedFacilityId, status: _selectedFilter);

  // WHY the primary facility: what the page opens on, so Reset and the
  // active-filter dot measure against it.
  _OccurrenceFilter get _defaultFilter => (
    facilityId: _defaultFacilityId,
    status: _OccurrenceStatusFilter.all,
  );

  Future<void> _openFilters(List<AccessibleFacilityEntity> facilities) async {
    final result = await showFilterSheet<_OccurrenceFilter>(
      context,
      initial: _currentFilter,
      defaults: _defaultFilter,
      sectionsBuilder: (context, draft, onChanged) => [
        FilterSection(
          title: context.locale.facilityName,
          // WHY no "All" row: the board loads one facility at a time.
          child: FilterOptionList<int?>(
            options: [
              for (final facility in facilities)
                (
                  value: facility.id,
                  label: facility.localizedName(context.languageCode),
                ),
            ],
            selected: draft.facilityId,
            onSelected: (id) =>
                onChanged((facilityId: id, status: draft.status)),
          ),
        ),
        FilterSection(
          title: context.locale.status,
          child: FilterOptionList<_OccurrenceStatusFilter>(
            options: [
              for (final status in _OccurrenceStatusFilter.values)
                (
                  value: status,
                  label: _occurrenceStatusFilterLabel(context, status),
                ),
            ],
            selected: draft.status,
            onSelected: (status) =>
                onChanged((facilityId: draft.facilityId, status: status)),
          ),
        ),
      ],
    );
    if (result == null) return;

    final facilityChanged = result.facilityId != _selectedFacilityId;
    setState(() {
      _selectedFacilityId = result.facilityId;
      _selectedFilter = result.status;
    });
    if (facilityChanged) _fetch(_selectedDate);
  }

  Future<void> _pickStatusFilter(BuildContext context) async {
    final filter = await showModalBottomSheet<_OccurrenceStatusFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _OccurrenceStatusFilterSheet(selectedFilter: _selectedFilter),
    );
    if (filter != null) setState(() => _selectedFilter = filter);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final facilities =
        ref.watch(userSessionProvider)?.accessibleFacilities ??
        const <AccessibleFacilityEntity>[];

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.task,
        fallbackTitle: context.locale.task,
        isTabByDefault: true,
        actions: [
          // WHY two shapes: with one facility the status is the only filter,
          // and a lone filter keeps its own picker; two go in the filter
          // sheet.
          if (facilities.length > 1)
            FilterIconButton(
              hasActiveFilter: _currentFilter != _defaultFilter,
              onPressed: () => _openFilters(facilities),
            )
          else
            FilterIconButton(
              hasActiveFilter: _selectedFilter != _OccurrenceStatusFilter.all,
              onPressed: () => _pickStatusFilter(context),
            ),
          Gap(spacing.s8),
        ],
      ),
      body: facilities.isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.s24),
                child: Text(
                  Failure.noAccessibleFacility.localized(context),
                  style: context.textStyle.bodyMedium.copyWith(
                    color: context.color.text.secondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _OccurrenceBoard(
              selectedDate: _selectedDate,
              selectedFilter: _selectedFilter,
              onDateChanged: _onDateChanged,
              onRetry: () => _fetch(_selectedDate),
              onRefresh: _onRefresh,
              isPullRefreshing: _pullRefreshing,
              onChecklist: (occurrence) => _openChecklist(context, occurrence),
            ),
    );
  }
}

class _OccurrenceBoard extends ConsumerWidget {
  const _OccurrenceBoard({
    required this.selectedDate,
    required this.selectedFilter,
    required this.onDateChanged,
    required this.onRetry,
    required this.onRefresh,
    required this.isPullRefreshing,
    required this.onChecklist,
  });

  final DateTime selectedDate;
  final _OccurrenceStatusFilter selectedFilter;
  final void Function(DateTime) onDateChanged;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final bool isPullRefreshing;
  final void Function(TaskOccurrenceEntity) onChecklist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final state = ref.watch(taskOccurrencesProvider);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        HorizontalDatePicker.week(onDateSelected: onDateChanged),
        state.when(
          loading: () => const SizedBox.shrink(),
          error: (e, s) => const SizedBox.shrink(),
          data: (entity) => _OccurrenceStatsHeader(stats: entity.stats),
        ),
        Expanded(
          child: state.when(
            loading: () => const SizedBox.shrink(),
            error: (err, _) => Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(
                    err.localizedMessage(context),
                    style: context.textStyle.bodyMedium.copyWith(
                      color: context.color.text.secondary,
                    ),
                    textAlign: .center,
                  ),
                  Gap(spacing.s16),
                  TextButton(
                    onPressed: onRetry,
                    child: Text(context.locale.retry),
                  ),
                ],
              ),
            ),
            data: (entity) {
              final occurrences = _filterOccurrences(
                entity.occurrences,
                selectedFilter,
              );
              if (occurrences.isEmpty) {
                // WHY scrollable: pull to refresh needs a scroll view even
                // when the board is empty.
                return RefreshIndicator(
                  onRefresh: onRefresh,
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(spacing.s24),
                            child: Text(
                              context.locale.occurrenceEmptyBoard,
                              style: context.textStyle.bodyMedium.copyWith(
                                color: context.color.text.secondary,
                              ),
                              textAlign: .center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              return Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: onRefresh,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(spacing.s16),
                      itemCount: occurrences.length,
                      separatorBuilder: (context, i) => Gap(spacing.s12),
                      itemBuilder: (_, i) => _OccurrenceSlotCard(
                        occurrence: occurrences[i],
                        onChecklist: () => onChecklist(occurrences[i]),
                        isRefreshing: state.isLoading && state.hasValue,
                      ),
                    ),
                  ),
                  if (state.isLoading && state.hasValue && !isPullRefreshing)
                    Positioned.fill(
                      child: IgnorePointer(
                        ignoring: true,
                        child: Container(
                          color: context.color.scaffoldBackground.withValues(alpha: 0.3),
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator.adaptive(),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
