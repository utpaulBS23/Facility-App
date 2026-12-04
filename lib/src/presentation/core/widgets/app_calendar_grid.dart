import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/app_localization.dart';
import '../theme/theme.dart';

/// A month calendar that can mark days, select one day or a range, and grey
/// out days outside [firstDate]..[lastDate].
///
/// WHY not showDatePicker: the stock sheets need a dot under days that have an
/// entry and a range highlight inside one sheet, which the Material dialogs
/// cannot show.
///
/// It does not own the selection: the caller passes [selectedStart] /
/// [selectedEnd] and reacts to [onDayTap]. It does own which month is showing.
class AppCalendarGrid extends StatefulWidget {
  const AppCalendarGrid({
    super.key,
    required this.onDayTap,
    this.initialMonth,
    this.markedDays = const {},
    this.selectedStart,
    this.selectedEnd,
    this.firstDate,
    this.lastDate,
    this.disabledDays = const {},
  });

  /// The month first shown; defaults to the one holding [selectedStart], else
  /// the current month.
  final DateTime? initialMonth;
  final ValueChanged<DateTime> onDayTap;

  /// Days that get a dot (day entries, counts). Compared by date only.
  final Set<DateTime> markedDays;
  final DateTime? selectedStart;

  /// End of a range; null for a single-day selection.
  final DateTime? selectedEnd;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Days that cannot be picked (still dotted when also in [markedDays]).
  final Set<DateTime> disabledDays;

  @override
  State<AppCalendarGrid> createState() => _AppCalendarGridState();
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

class _AppCalendarGridState extends State<AppCalendarGrid> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialMonth ?? widget.selectedStart ?? DateTime.now();
    _month = DateTime(seed.year, seed.month);
  }

  bool get _canGoBack {
    final first = widget.firstDate;

    return first == null ||
        DateTime(
          _month.year,
          _month.month,
        ).isAfter(DateTime(first.year, first.month));
  }

  bool get _canGoForward {
    final last = widget.lastDate;

    return last == null ||
        DateTime(
          _month.year,
          _month.month,
        ).isBefore(DateTime(last.year, last.month));
  }

  void _shift(int months) {
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  bool _isEnabled(DateTime day) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    if (first != null && day.isBefore(_dayOf(first))) return false;
    if (last != null && day.isAfter(_dayOf(last))) return false;

    return !widget.disabledDays.any((d) => _dayOf(d) == day);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final language = context.languageCode;
    final marked = widget.markedDays.map(_dayOf).toSet();
    final start = widget.selectedStart == null
        ? null
        : _dayOf(widget.selectedStart!);
    final end = widget.selectedEnd == null ? null : _dayOf(widget.selectedEnd!);

    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    // Sunday-first: DateTime.sunday is 7, so `% 7` makes Sunday column 0.
    final leading = DateTime(_month.year, _month.month).weekday % 7;
    final cellCount = leading + daysInMonth;
    final rows = (cellCount / 7).ceil();
    // A known Sunday, to name the seven columns in the app language.
    final sunday = DateTime(2024, 1, 7);

    Widget cellAt(int dayNumber) {
      if (dayNumber < 1 || dayNumber > daysInMonth) {
        return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
      }
      final day = DateTime(_month.year, _month.month, dayNumber);

      final isRange = start != null && end != null && start != end;

      return _CalendarDay(
        day: day,
        enabled: _isEnabled(day),
        marked: marked.contains(day),
        isEdge: day == start || day == end,
        // WHY halves: the band must run edge to edge between the two ends, and
        // start only on the inner side of each end's circle.
        bandLeft: isRange && day.isAfter(start) && !day.isAfter(end),
        bandRight: isRange && !day.isBefore(start) && day.isBefore(end),
        isToday: day == _dayOf(DateTime.now()),
        onTap: () => widget.onDayTap(day),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy', language).format(_month),
                style: context.textStyle.titleMedium.copyWith(
                  color: color.text.primary,
                ),
              ),
            ),
            IconButton(
              tooltip: context.locale.previousMonth,
              onPressed: _canGoBack ? () => _shift(-1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: context.locale.nextMonth,
              onPressed: _canGoForward ? () => _shift(1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat(
                      'EEEEE',
                      language,
                    ).format(sunday.add(Duration(days: i))),
                    style: context.textStyle.bodySmall.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: spacing.s4),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(child: cellAt(row * 7 + col - leading + 1)),
            ],
          ),
      ],
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.enabled,
    required this.marked,
    required this.isEdge,
    required this.bandLeft,
    required this.bandRight,
    required this.isToday,
    required this.onTap,
  });

  /// Height of a calendar row; the circle inside is a little smaller.
  static const _cellHeight = 44.0;
  static const _circleSize = 40.0;

  final DateTime day;
  final bool enabled;
  final bool marked;

  /// The selected day, or either end of the selected range.
  final bool isEdge;

  /// Which halves of the cell carry the range band.
  final bool bandLeft;
  final bool bandRight;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final label = DateFormat('d', context.languageCode).format(day);
    final band = color.primary.withValues(alpha: 0.12);
    final textColor = !enabled
        ? color.text.disabled
        : isEdge
        ? color.onPrimary
        : color.text.primary;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: isEdge,
      label: DateFormat.yMMMMEEEEd(context.languageCode).format(day),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SizedBox(
          height: _cellHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ColoredBox(
                      color: bandLeft ? band : Colors.transparent,
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: bandRight ? band : Colors.transparent,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ),
              Container(
                width: _circleSize,
                height: _circleSize,
                decoration: BoxDecoration(
                  color: isEdge ? color.primary : null,
                  shape: BoxShape.circle,
                  border: isToday && !isEdge
                      ? Border.all(color: color.borderBrand)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: context.textStyle.bodyMedium.copyWith(
                        color: textColor,
                        fontWeight: isEdge ? FontWeight.w600 : FontWeight.w500,
                        height: 16 / 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: !marked
                            ? Colors.transparent
                            : isEdge
                            ? color.onPrimary
                            : color.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
