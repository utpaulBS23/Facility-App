part of '../view/attendance_page.dart';

/// Everything the Attendance filter sheet edits, as one immutable value — the
/// sheet works on a copy and the page only applies it on Apply.
class _AttendanceFilters {
  const _AttendanceFilters({
    required this.tab,
    required this.month,
    required this.date,
    required this.facilityId,
    required this.userId,
  });

  final AttendanceTab tab;

  /// First day of the selected month; only meaningful while [date] is null.
  final DateTime month;

  /// A single picked day, which wins over [month].
  final DateTime? date;
  final int? facilityId;
  final int? userId;

  bool get isSupervisors => tab == AttendanceTab.supervisors;

  // WHY the setters reset what they invalidate: the attendant list is scoped
  // to the facility and has no meaning on the Supervisors tab, and a day and
  // a month are alternatives.
  _AttendanceFilters withTab(AttendanceTab value) => _AttendanceFilters(
    tab: value,
    month: month,
    date: date,
    facilityId: facilityId,
    userId: null,
  );

  _AttendanceFilters withMonth(DateTime value) => _AttendanceFilters(
    tab: tab,
    month: DateTime(value.year, value.month),
    date: null,
    facilityId: facilityId,
    userId: userId,
  );

  _AttendanceFilters withDate(DateTime value) => _AttendanceFilters(
    tab: tab,
    month: DateTime(value.year, value.month),
    date: value,
    facilityId: facilityId,
    userId: userId,
  );

  _AttendanceFilters withFacility(int? value) => _AttendanceFilters(
    tab: tab,
    month: month,
    date: date,
    facilityId: value,
    userId: null,
  );

  _AttendanceFilters withUser(int? value) => _AttendanceFilters(
    tab: tab,
    month: month,
    date: date,
    facilityId: facilityId,
    userId: value,
  );

  @override
  bool operator ==(Object other) =>
      other is _AttendanceFilters &&
      other.tab == tab &&
      other.date == date &&
      (date != null || other.month == month) &&
      other.facilityId == facilityId &&
      other.userId == userId;

  @override
  int get hashCode =>
      Object.hash(tab, date, date == null ? month : null, facilityId, userId);
}

/// The Attendance page's filter sections, in the order they appear.
///
/// WHY a function over the draft: the Attendants section follows the draft's
/// facility, and disappears on the Supervisors tab, so the list is rebuilt
/// from the draft on every change.
List<FilterSection> _attendanceFilterSections(
  BuildContext context, {
  required _AttendanceFilters draft,
  required ValueChanged<_AttendanceFilters> onChanged,
  required List<AccessibleFacilityEntity> facilities,
  required bool canSeeSupervisors,
  required bool canPickAttendant,
}) {
  final locale = context.locale;
  final languageCode = context.languageCode;

  return [
    if (canSeeSupervisors)
      FilterSection(
        title: locale.filterType,
        child: FilterOptionList<AttendanceTab>(
          options: [
            (value: AttendanceTab.attendants, label: locale.attendants),
            (value: AttendanceTab.supervisors, label: locale.supervisors),
          ],
          selected: draft.tab,
          onSelected: (value) => onChanged(draft.withTab(value)),
        ),
      ),
    if (facilities.length > 1)
      FilterSection(
        title: locale.facilityName,
        child: FilterOptionList<int?>(
          options: [
            (value: null, label: locale.all),
            for (final facility in facilities)
              (
                value: facility.id,
                label: facility.localizedName(languageCode),
              ),
          ],
          selected: draft.facilityId,
          onSelected: (value) => onChanged(draft.withFacility(value)),
        ),
      ),
    FilterSection(
      title: locale.date,
      child: MonthOrDatePickerPanel(
        initialMonth: draft.month,
        initialDate: draft.date,
        lastDate: DateTime.now(),
        onMonthSelected: (month) => onChanged(draft.withMonth(month)),
        onDateSelected: (date) => onChanged(draft.withDate(date)),
      ),
    ),
    // WHY hidden on Supervisors: that endpoint has no person filter.
    if (!draft.isSupervisors && canPickAttendant)
      FilterSection(
        title: locale.attendant,
        child: _AttendantOptions(
          facilityId: draft.facilityId,
          selectedUserId: draft.userId,
          onSelected: (id) => onChanged(draft.withUser(id)),
        ),
      ),
  ];
}

/// The attendant choices for the facility in the draft — the list the old
/// attendant sheet showed, now inline in the filter sheet.
class _AttendantOptions extends ConsumerWidget {
  const _AttendantOptions({
    required this.facilityId,
    required this.selectedUserId,
    required this.onSelected,
  });

  final int? facilityId;
  final int? selectedUserId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(
      attendanceStaffOptionsProvider(facilityId: facilityId),
    );

    return staffAsync.when(
      loading: () => const PickerSheetLoading(),
      error: (err, _) => PickerSheetError(message: err.toString()),
      data: (staff) => FilterOptionList<int?>(
        options: [
          (value: null, label: context.locale.all),
          for (final member in staff)
            (
              value: member.id,
              label: member.localizedName(context.languageCode),
            ),
        ],
        selected: selectedUserId,
        onSelected: onSelected,
      ),
    );
  }
}
