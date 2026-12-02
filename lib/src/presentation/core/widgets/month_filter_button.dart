import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/app_localization.dart';
import '../theme/theme.dart';
import 'app_segmented_switch.dart';

/// Opens the month picker dialog; [onSelected] gets the first day of the
/// chosen month.
Future<void> showMonthPickerDialog(
  BuildContext context, {
  required DateTime month,
  required DateTime lastDate,
  required ValueChanged<DateTime> onSelected,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      content: SizedBox(
        width: double.maxFinite,
        child: MonthGridPicker(
          selected: month,
          lastDate: lastDate,
          onSelected: (picked) {
            onSelected(picked);
            Navigator.of(context).pop();
          },
        ),
      ),
    ),
  );
}

/// Month filter trigger + picker dialog, shared by any list page that scopes
/// its data to a calendar month (My Attendance, Additional Income, ...).
class MonthFilterButton extends StatelessWidget {
  const MonthFilterButton({
    super.key,
    required this.month,
    required this.lastDate,
    required this.onSelected,
  });

  /// The first day of the currently selected month.
  final DateTime month;

  /// The latest month selectable (usually `DateTime.now()`).
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;

  Future<void> _pickMonth(BuildContext context) async {
    await showMonthPickerDialog(
      context,
      month: month,
      lastDate: lastDate,
      onSelected: onSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _pickMonth(context),
      icon: const Icon(Icons.calendar_month_outlined, size: 18),
      label: Text(DateFormat('MMM yyyy').format(month)),
    );
  }
}

/// A year header with a 3-column grid of its twelve months. [onSelected] gets
/// the first day of the tapped month; months after [lastDate] are disabled.
///
/// WHY public: the month dialog, the month-or-day panel and the filter sheets'
/// month sections all draw this same grid.
class MonthGridPicker extends StatefulWidget {
  const MonthGridPicker({
    super.key,
    required this.selected,
    required this.lastDate,
    required this.onSelected,
  });

  /// The month shown as selected (any day in it).
  final DateTime selected;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;

  @override
  State<MonthGridPicker> createState() => _MonthGridPickerState();
}

class _MonthGridPickerState extends State<MonthGridPicker> {
  late int _year = widget.selected.year;

  String _monthLabel(BuildContext context, int month) => DateFormat(
    'MMM',
    Localizations.localeOf(context).languageCode,
  ).format(DateTime(2000, month));

  bool _isDisabled(int month) => DateTime(
    _year,
    month,
  ).isAfter(DateTime(widget.lastDate.year, widget.lastDate.month));

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _year--),
            ),
            Text(_year.toString(), style: context.textStyle.titleMedium),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _year >= widget.lastDate.year
                  ? null
                  : () => setState(() => _year++),
            ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: spacing.s8,
            crossAxisSpacing: spacing.s8,
            childAspectRatio: 2,
          ),
          itemCount: 12,
          itemBuilder: (context, i) {
            final month = i + 1;
            final isSelected =
                _year == widget.selected.year && month == widget.selected.month;
            return TextButton(
              onPressed: _isDisabled(month)
                  ? null
                  : () => widget.onSelected(DateTime(_year, month)),
              style: TextButton.styleFrom(
                backgroundColor: isSelected ? context.color.primary : null,
                foregroundColor: isSelected ? context.color.onPrimary : null,
              ),
              child: Text(_monthLabel(context, month)),
            );
          },
        ),
      ],
    );
  }
}

enum _PickerMode { month, day }

/// The month-or-day picker body — a Month/Date switch over a month grid or a
/// calendar. The host decides what a pick does; the filter sheet records it in
/// its draft and stays open.
class MonthOrDatePickerPanel extends StatefulWidget {
  const MonthOrDatePickerPanel({
    super.key,
    required this.initialMonth,
    required this.initialDate,
    required this.lastDate,
    required this.onMonthSelected,
    required this.onDateSelected,
  });

  final DateTime initialMonth;
  final DateTime? initialDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onMonthSelected;
  final ValueChanged<DateTime> onDateSelected;

  @override
  State<MonthOrDatePickerPanel> createState() => _MonthOrDatePickerPanelState();
}

class _MonthOrDatePickerPanelState extends State<MonthOrDatePickerPanel> {
  late _PickerMode _mode = widget.initialDate != null
      ? _PickerMode.day
      : _PickerMode.month;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSegmentedSwitch<_PickerMode>(
          segments: [
            (
              value: _PickerMode.month,
              label: context.locale.month,
              icon: Icons.calendar_month_outlined,
            ),
            (
              value: _PickerMode.day,
              label: context.locale.date,
              icon: Icons.event_outlined,
            ),
          ],
          selected: _mode,
          onChanged: (mode) => setState(() => _mode = mode),
        ),
        SizedBox(height: context.dimensions.spacing.s16),
        if (_mode == _PickerMode.month)
          // WHY the picked day's month wins: the trigger shows that day, so
          // its month is the one that reads as selected.
          MonthGridPicker(
            selected: widget.initialDate ?? widget.initialMonth,
            lastDate: widget.lastDate,
            onSelected: widget.onMonthSelected,
          )
        else
          _dayGrid(context),
      ],
    );
  }

  Widget _dayGrid(BuildContext context) {
    // WHY explicit scheme: the selected-day circle must read primary with
    // onPrimary text, whatever the base scheme derives.
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: context.color.primary,
          onPrimary: context.color.onPrimary,
        ),
      ),
      // WHY keyed on the picked day: the sheet keeps this panel alive across
      // a month pick, and the calendar would otherwise keep showing the old
      // day as selected.
      child: CalendarDatePicker(
        key: ValueKey(widget.initialDate),
        initialDate: widget.initialDate ?? widget.lastDate,
        firstDate: DateTime(2020),
        lastDate: widget.lastDate,
        onDateChanged: widget.onDateSelected,
      ),
    );
  }
}
