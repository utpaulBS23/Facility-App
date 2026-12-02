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
    builder: (_) => _MonthPickerDialog(
      initialDate: month,
      lastDate: lastDate,
      onSelected: onSelected,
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
  late _PickerMode _mode;
  late DateTime _current;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialDate != null ? _PickerMode.day : _PickerMode.month;
    _current = DateTime(widget.initialMonth.year, widget.initialMonth.month);
  }

  String _monthLabel(BuildContext context, int month) => DateFormat(
    'MMM',
    Localizations.localeOf(context).languageCode,
  ).format(DateTime(2000, month));

  bool _isDisabled(int year, int month) {
    final date = DateTime(year, month);
    return date.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month));
  }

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
        if (_mode == _PickerMode.month) _monthGrid(context) else _dayGrid(context),
      ],
    );
  }

  Widget _monthGrid(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  setState(() => _current = DateTime(_current.year - 1)),
            ),
            Text(_current.year.toString(), style: context.textStyle.titleMedium),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _current.year >= widget.lastDate.year
                  ? null
                  : () => setState(() => _current = DateTime(_current.year + 1)),
            ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: spacing.s8,
            crossAxisSpacing: spacing.s8,
            childAspectRatio: 2,
          ),
          itemCount: 12,
          itemBuilder: (context, i) {
            final month = i + 1;
            final disabled = _isDisabled(_current.year, month);
            // WHY the picked day's month wins: the trigger shows that day,
            // so its month is the one that reads as selected.
            final selectedMonth = widget.initialDate ?? widget.initialMonth;
            final isSelected =
                _current.year == selectedMonth.year &&
                month == selectedMonth.month;
            return TextButton(
              onPressed: disabled
                  ? null
                  : () =>
                        widget.onMonthSelected(DateTime(_current.year, month)),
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

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({
    required this.initialDate,
    required this.lastDate,
    required this.onSelected,
  });

  final DateTime initialDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late DateTime _current;

  @override
  void initState() {
    super.initState();
    _current = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  String _monthLabel(BuildContext context, int month) => DateFormat(
    'MMM',
    Localizations.localeOf(context).languageCode,
  ).format(DateTime(2000, month));

  bool _isDisabled(int year, int month) {
    final date = DateTime(year, month);
    return date.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () =>
                setState(() => _current = DateTime(_current.year - 1)),
          ),
          Text(_current.year.toString(), style: context.textStyle.titleMedium),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _current.year >= widget.lastDate.year
                ? null
                : () => setState(() => _current = DateTime(_current.year + 1)),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: context.dimensions.spacing.s8,
            crossAxisSpacing: context.dimensions.spacing.s8,
            childAspectRatio: 2,
          ),
          itemCount: 12,
          itemBuilder: (context, i) {
            final month = i + 1;
            final disabled = _isDisabled(_current.year, month);
            final isSelected =
                _current.year == widget.initialDate.year &&
                month == widget.initialDate.month;
            return TextButton(
              onPressed: disabled
                  ? null
                  : () {
                      widget.onSelected(DateTime(_current.year, month));
                      Navigator.of(context).pop();
                    },
              style: TextButton.styleFrom(
                backgroundColor: isSelected ? context.color.primary : null,
                foregroundColor: isSelected ? context.color.onPrimary : null,
              ),
              child: Text(_monthLabel(context, month)),
            );
          },
        ),
      ),
    );
  }
}
