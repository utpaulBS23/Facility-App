import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../domain/entities/stock_history/stock_history_filters.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_calendar_grid.dart';
import '../../../core/widgets/app_sheet_frame.dart';
import '../../../core/widgets/category_filter_chips.dart';
import '../utils/stock_history_format.dart';

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Opens the date range sheet. Resolves to the scope to apply, or null when
/// dismissed. [countsByDay] marks the calendar days that have a count; the
/// button shows how many days the range covers.
Future<StockHistoryFilter?> showDateRangeSheet(
  BuildContext context, {
  required StockHistoryFilter initial,
  required Map<DateTime, int> countsByDay,
}) async {
  final result = await showAppSheet<({StockHistoryFilter value})>(
    context,
    (_) => DateRangeSheet(initial: initial, countsByDay: countsByDay),
  );

  return result?.value;
}

/// From / To fields, presets and a calendar to pick a range of days.
class DateRangeSheet extends StatefulWidget {
  const DateRangeSheet({
    super.key,
    required this.initial,
    required this.countsByDay,
  });

  final StockHistoryFilter initial;
  final Map<DateTime, int> countsByDay;

  @override
  State<DateRangeSheet> createState() => _DateRangeSheetState();
}

class _DateRangeSheetState extends State<DateRangeSheet> {
  late final DateTime _today = _dayOf(DateTime.now());
  late StockHistoryRange _range = widget.initial.range;
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;

  @override
  void initState() {
    super.initState();
    // Presets show the days they cover, so the fields are never blank.
    if (_range != StockHistoryRange.custom) _applyPreset(_range);
  }

  void _applyPreset(StockHistoryRange range) {
    _range = range;
    switch (range) {
      case StockHistoryRange.all:
        _from = null;
        _to = null;
      case StockHistoryRange.last7Days:
        _from = _today.subtract(const Duration(days: 6));
        _to = _today;
      case StockHistoryRange.thisMonth:
        _from = DateTime(_today.year, _today.month);
        _to = _today;
      case StockHistoryRange.custom:
        break;
    }
  }

  void _onDayTap(DateTime day) {
    setState(() {
      _range = StockHistoryRange.custom;
      final from = _from;
      // First tap, or a tap after a finished range, starts a new range.
      if (from == null || _to != null && _to != from) {
        _from = day;
        _to = day;
      } else if (day.isBefore(from)) {
        _to = from;
        _from = day;
      } else {
        _to = day;
      }
    });
  }

  /// How many calendar days the picked range covers, both ends included.
  int get _selectedDays {
    final from = _from;
    final to = _to ?? from;
    if (from == null || to == null) return 0;

    // WHY UTC: a local-time difference is off by an hour across a DST change.
    return DateTime.utc(
          to.year,
          to.month,
          to.day,
        ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
        1;
  }

  void _clear() => setState(() => _applyPreset(StockHistoryRange.all));

  void _submit() {
    final filter = _range == StockHistoryRange.custom
        ? widget.initial.withRange(_range, from: _from, to: _to ?? _from)
        : widget.initial.withRange(_range);
    Navigator.of(context).pop((value: filter));
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final from = _from;
    final to = _to;

    return AppSheetFrame(
      title: context.locale.selectDateRange,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _clear,
              child: Text(context.locale.stockClear),
            ),
          ),
          Gap(spacing.s12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _submit,
              child: Text(
                _from == null
                    ? context.locale.stockShowAll
                    : context.locale.stockShowDays(_selectedDays),
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: context.locale.stockFromDate,
                  value: from == null ? '—' : context.stockFieldDate(from),
                ),
              ),
              Gap(spacing.s12),
              Expanded(
                child: _DateField(
                  label: context.locale.stockToDate,
                  value: (to ?? from) == null
                      ? '—'
                      : context.stockFieldDate((to ?? from)!),
                ),
              ),
            ],
          ),
          Gap(spacing.s12),
          CategoryFilterChips<StockHistoryRange>(
            categories: StockHistoryRange.values,
            selectedCategory: _range,
            onSelected: (range) => setState(() => _applyPreset(range)),
            labelBuilder: (context, range) => switch (range) {
              StockHistoryRange.all => context.locale.rangeAllTime,
              StockHistoryRange.last7Days => context.locale.rangeLast7Days,
              StockHistoryRange.thisMonth => context.locale.rangeThisMonth,
              StockHistoryRange.custom => context.locale.rangeCustom,
            },
          ),
          Gap(spacing.s12),
          Container(
            padding: EdgeInsets.all(spacing.s8),
            decoration: BoxDecoration(
              border: Border.all(color: color.borderSubtle),
              borderRadius: BorderRadius.circular(radius.r12),
            ),
            child: AppCalendarGrid(
              initialMonth: from ?? _today,
              markedDays: widget.countsByDay.keys.toSet(),
              selectedStart: from,
              selectedEnd: to,
              lastDate: _today,
              onDayTap: _onDayTap,
            ),
          ),
          Gap(spacing.s8),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Gap(spacing.s8),
              Text(
                context.locale.stockDaysWithCount,
                style: context.textStyle.bodySmall.copyWith(
                  color: color.text.secondary,
                ),
              ),
            ],
          ),
          Gap(spacing.s8),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textStyle.bodySmall.copyWith(
            color: color.text.secondary,
          ),
        ),
        Gap(spacing.s4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(spacing.s12),
          decoration: BoxDecoration(
            color: color.subtle,
            borderRadius: BorderRadius.circular(radius.r10),
          ),
          child: Row(
            children: [
              Icon(Icons.event_outlined, size: spacing.s16, color: color.icon),
              Gap(spacing.s8),
              Expanded(
                child: Text(
                  value,
                  style: context.textStyle.bodyMedium.copyWith(
                    color: color.text.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
