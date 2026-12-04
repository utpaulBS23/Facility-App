import 'package:flutter/material.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../domain/entities/accessible_facility_entity.dart';
import 'filter_sheet.dart';
import 'month_filter_button.dart';

/// A month and an optional facility — the two filters the expense, income and
/// cash-collection pages share. A null [facilityId] means every facility.
typedef MonthFacilityFilter = ({DateTime month, int? facilityId});

/// Opens the filter sheet for a page scoped by month and facility. Resolves to
/// the applied filter, or null when dismissed.
///
/// WHY shared: Facility expense, Manual income and Additional income carried
/// three copies of the same two pickers; they now differ only in what they do
/// with the result.
Future<MonthFacilityFilter?> showMonthFacilityFilterSheet(
  BuildContext context, {
  required MonthFacilityFilter current,
  required MonthFacilityFilter defaults,
  required List<AccessibleFacilityEntity> facilities,
}) {
  return showFilterSheet<MonthFacilityFilter>(
    context,
    initial: current,
    defaults: defaults,
    sectionsBuilder: (context, draft, onChanged) => [
      FilterSection(
        title: context.locale.facilityName,
        child: FilterOptionList<int?>(
          options: [
            (value: null, label: context.locale.all),
            for (final facility in facilities)
              (
                value: facility.id,
                label: facility.localizedName(context.languageCode),
              ),
          ],
          selected: draft.facilityId,
          onSelected: (id) =>
              onChanged((month: draft.month, facilityId: id)),
        ),
      ),
      FilterSection(
        title: context.locale.month,
        child: MonthGridPicker(
          selected: draft.month,
          lastDate: DateTime.now(),
          onSelected: (month) => onChanged((
            month: DateTime(month.year, month.month),
            facilityId: draft.facilityId,
          )),
        ),
      ),
    ],
  );
}
