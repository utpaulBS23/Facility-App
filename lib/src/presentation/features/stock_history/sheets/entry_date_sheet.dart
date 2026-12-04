import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_calendar_grid.dart';
import '../../../core/widgets/app_sheet_frame.dart';
import '../../../core/widgets/category_filter_chips.dart';

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Opens the entry date sheet. Resolves to the picked day, or null when
/// dismissed. Days in [filledDays] already have an entry and cannot be picked.
Future<DateTime?> showEntryDateSheet(
  BuildContext context, {
  required DateTime selected,
  required Set<DateTime> filledDays,
}) async {
  final result = await showAppSheet<({DateTime value})>(
    context,
    (_) => EntryDateSheet(selected: selected, filledDays: filledDays),
  );

  return result?.value;
}

/// Today / Yesterday shortcuts over a calendar that marks the days that
/// already have an entry.
class EntryDateSheet extends StatefulWidget {
  const EntryDateSheet({
    super.key,
    required this.selected,
    required this.filledDays,
  });

  final DateTime selected;
  final Set<DateTime> filledDays;

  @override
  State<EntryDateSheet> createState() => _EntryDateSheetState();
}

class _EntryDateSheetState extends State<EntryDateSheet> {
  late final DateTime _today = _dayOf(DateTime.now());
  late DateTime _picked = _dayOf(widget.selected);

  late final Set<DateTime> _filled = widget.filledDays.map(_dayOf).toSet();

  DateTime get _yesterday => _today.subtract(const Duration(days: 1));

  /// 0 for today, 1 for yesterday, -1 for any other day.
  int get _shortcut => _picked == _today
      ? 0
      : _picked == _yesterday
      ? 1
      : -1;

  void _pick(DateTime day) {
    if (_filled.contains(day)) return;
    setState(() => _picked = day);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return AppSheetFrame(
      title: context.locale.stockSelectEntryDate,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.locale.cancel),
            ),
          ),
          Gap(spacing.s12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop((value: _picked)),
              child: Text(context.locale.stockSelectDate),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CategoryFilterChips<int>(
            categories: const [0, 1],
            selectedCategory: _shortcut,
            onSelected: (i) => _pick(i == 0 ? _today : _yesterday),
            labelBuilder: (context, i) =>
                i == 0 ? context.locale.today : context.locale.yesterday,
          ),
          Gap(spacing.s12),
          Container(
            padding: EdgeInsets.all(spacing.s8),
            decoration: BoxDecoration(
              border: Border.all(color: color.borderSubtle),
              borderRadius: BorderRadius.circular(radius.r12),
            ),
            child: AppCalendarGrid(
              initialMonth: _picked,
              markedDays: _filled,
              disabledDays: _filled,
              selectedStart: _picked,
              lastDate: _today,
              onDayTap: _pick,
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
                context.locale.stockDayHasEntry,
                style: context.textStyle.bodySmall.copyWith(
                  color: color.text.secondary,
                ),
              ),
            ],
          ),
          Gap(spacing.s4),
          Text(
            context.locale.stockFutureNote,
            style: context.textStyle.bodySmall.copyWith(
              color: color.text.secondary,
            ),
          ),
          Gap(spacing.s8),
        ],
      ),
    );
  }
}
