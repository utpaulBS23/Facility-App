import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/partner_staff_entity.dart';
import '../../../../domain/entities/report/incentive_fine_calc_entity.dart';
import '../../../../domain/entities/report/incentive_fine_facility_entity.dart';
import '../../../../domain/entities/report/incentive_fine_report_entity.dart';
import '../../../../domain/entities/report/profit_report_period.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/category_filter_chips.dart';
import '../../../core/widgets/filter_icon_button.dart';
import '../../../core/widgets/filter_sheet.dart';
import '../../../core/widgets/month_filter_button.dart';
import '../../../core/widgets/picker_sheet_states.dart';
import '../../../core/widgets/staff_tile.dart';
import '../riverpod/incentive_fine_report_provider.dart';
import '../riverpod/supervisor_options_provider.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/facility_breakdown_card.dart';
part '../widgets/incentive_result_card.dart';
part '../widgets/profit_report_collapsible_card.dart';
part '../widgets/profit_report_content.dart';
part '../widgets/profit_summary_card.dart';

/// A month and the supervisor whose report is shown.
typedef _ProfitFilter = ({DateTime month, PartnerStaffEntity? supervisor});

class ProfitReportPage extends ConsumerStatefulWidget {
  const ProfitReportPage({super.key});

  @override
  ConsumerState<ProfitReportPage> createState() => _ProfitReportPageState();
}

class _ProfitReportPageState extends ConsumerState<ProfitReportPage> {
  late String _selectedMonth;
  ProfitReportPeriod _selectedPeriod = ProfitReportPeriod.monthly;
  PartnerStaffEntity? _selectedSupervisor;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  void _fetch() {
    final supervisor = _selectedSupervisor;
    if (supervisor == null) return;
    ref
        .read(incentiveFineReportProvider.notifier)
        .fetch(
          supervisorId: supervisor.id,
          referenceMonth: _selectedMonth,
          periodType: _selectedPeriod,
        );
  }

  void _onSupervisorsLoaded(List<PartnerStaffEntity> supervisors) {
    if (_selectedSupervisor != null || supervisors.isEmpty) return;
    setState(() => _selectedSupervisor = supervisors.first);
    _fetch();
  }

  DateTime get _monthDate => DateTime(
    int.parse(_selectedMonth.split('-')[0]),
    int.parse(_selectedMonth.split('-')[1]),
  );

  // WHY the first supervisor: the report needs one, so the page opens on the
  // first in the list; Reset goes back to it.
  _ProfitFilter get _defaultFilter {
    final now = DateTime.now();
    return (
      month: DateTime(now.year, now.month),
      supervisor: ref.read(supervisorOptionsProvider).valueOrNull?.firstOrNull,
    );
  }

  bool get _hasActiveFilter {
    final defaults = _defaultFilter;
    return _monthDate != defaults.month ||
        _selectedSupervisor?.id != defaults.supervisor?.id;
  }

  Future<void> _openFilters() async {
    final supervisors =
        ref.read(supervisorOptionsProvider).valueOrNull ??
        const <PartnerStaffEntity>[];

    final result = await showFilterSheet<_ProfitFilter>(
      context,
      initial: (month: _monthDate, supervisor: _selectedSupervisor),
      defaults: _defaultFilter,
      sectionsBuilder: (context, draft, onChanged) => [
        FilterSection(
          title: context.locale.supervisor,
          child: supervisors.isEmpty
              ? PickerSheetError(message: context.locale.noSupervisorsFound)
              : Column(
                  children: [
                    for (final supervisor in supervisors) ...[
                      StaffTile(
                        staff: supervisor,
                        isSelected: supervisor.id == draft.supervisor?.id,
                        onAssign: () => onChanged((
                          month: draft.month,
                          supervisor: supervisor,
                        )),
                      ),
                      Gap(context.dimensions.spacing.s12),
                    ],
                  ],
                ),
        ),
        FilterSection(
          title: context.locale.month,
          child: MonthGridPicker(
            selected: draft.month,
            lastDate: DateTime.now(),
            onSelected: (month) => onChanged((
              month: DateTime(month.year, month.month),
              supervisor: draft.supervisor,
            )),
          ),
        ),
      ],
    );
    if (result == null) return;

    setState(() {
      _selectedMonth =
          '${result.month.year}-${result.month.month.toString().padLeft(2, '0')}';
      _selectedSupervisor = result.supervisor;
    });
    _fetch();
  }

  void _onPeriodChanged(ProfitReportPeriod period) {
    if (_selectedPeriod == period) return;
    setState(() => _selectedPeriod = period);
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final reportAsync = ref.watch(incentiveFineReportProvider);
    // WHY watched, not read: keeps the supervisor list loaded for the sheet.
    ref.watch(supervisorOptionsProvider);

    ref.listen(supervisorOptionsProvider, (previous, next) {
      next.whenData(_onSupervisorsLoaded);
    });

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.profitReport,
        fallbackTitle: context.locale.profitReport,
        actions: [
          FilterIconButton(
            hasActiveFilter: _hasActiveFilter,
            onPressed: _openFilters,
          ),
          Gap(spacing.s8),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(spacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CategoryFilterChips<ProfitReportPeriod>(
                categories: ProfitReportPeriod.values,
                selectedCategory: _selectedPeriod,
                onSelected: _onPeriodChanged,
                labelBuilder: (context, period) => switch (period) {
                  ProfitReportPeriod.monthly => context.locale.monthly,
                  ProfitReportPeriod.quarterly => context.locale.quarterly,
                  ProfitReportPeriod.annual => context.locale.annual,
                },
              ),
            ),
            Gap(spacing.s16),
            Expanded(
              child: switch (reportAsync) {
                AsyncData(:final value) => _ProfitReportContent(
                  report: value,
                ),
                AsyncError(:final error) => AppErrorWidget(
                  message: error.localizedMessage(context),
                  onRetry: _fetch,
                ),
                _ => ListPageShimmer(
                  padding: EdgeInsets.zero,
                  header: const StatTilesShimmer(count: 2),
                  count: 4,
                  itemBuilder: (_) => const TwoLineItemShimmer(),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
