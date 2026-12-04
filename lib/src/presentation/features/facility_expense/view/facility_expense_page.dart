import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/facility_expense/facility_expense_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/filter_icon_button.dart';
import '../../../core/widgets/month_facility_filter.dart';
import '../../../core/widgets/month_filter_button.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/facility_expenses_list_provider.dart';
import '../widgets/shimmer/shimmer_box.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/expense_body.dart';
part '../widgets/expense_list_card.dart';
part '../widgets/expense_list_section.dart';
part '../widgets/expense_stats_row.dart';
part '../widgets/shimmer/expense_list_shimmer.dart';
part '../widgets/shimmer/expense_stats_row_shimmer.dart';

class FacilityExpensePage extends ConsumerStatefulWidget {
  const FacilityExpensePage({super.key});

  @override
  ConsumerState<FacilityExpensePage> createState() =>
      _FacilityExpensePageState();
}

class _FacilityExpensePageState extends ConsumerState<FacilityExpensePage> {
  int? _facilityId;
  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) => _selectDefaultFacility());
  }

  void _selectDefaultFacility() {
    final selected = ref
        .read(userSessionProvider)
        ?.accessibleFacilities
        .primaryOrFirst;
    if (selected == null || !mounted) return;
    setState(() => _facilityId = selected.id);
    _fetch();
  }

  DateTime get _monthDate => DateTime(
    int.parse(_selectedMonth.split('-')[0]),
    int.parse(_selectedMonth.split('-')[1]),
  );

  int? get _defaultFacilityId =>
      ref.read(userSessionProvider)?.accessibleFacilities.primaryOrFirst?.id;

  MonthFacilityFilter get _currentFilter =>
      (month: _monthDate, facilityId: _facilityId);

  MonthFacilityFilter get _defaultFilter {
    final now = DateTime.now();
    return (
      month: DateTime(now.year, now.month),
      facilityId: _defaultFacilityId,
    );
  }

  Future<void> _openFilters(List<AccessibleFacilityEntity> facilities) async {
    final result = await showMonthFacilityFilterSheet(
      context,
      current: _currentFilter,
      defaults: _defaultFilter,
      facilities: facilities,
    );
    if (result == null) return;
    setState(() {
      _selectedMonth =
          '${result.month.year}-${result.month.month.toString().padLeft(2, '0')}';
      _facilityId = result.facilityId;
    });
    _fetch();
  }

  void _onMonthChanged(String month) {
    setState(() => _selectedMonth = month);
    _fetch();
  }

  void _fetch() {
    ref
        .read(facilityExpensesListProvider.notifier)
        .fetch(facilityId: _facilityId, month: _selectedMonth);
  }

  void _onAddExpense() => context.pushNamed(Routes.addFacilityExpense);

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final facilities =
        ref.watch(userSessionProvider)?.accessibleFacilities ??
        const <AccessibleFacilityEntity>[];
    final listAsync = ref.watch(facilityExpensesListProvider);

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.expenseEntry,
        fallbackTitle: context.locale.expenseTracking,
        actions: [
          // WHY two shapes: with one facility the month is the only filter,
          // and a lone filter keeps its own control; two or more go in the
          // filter sheet.
          if (facilities.length > 1)
            FilterIconButton(
              hasActiveFilter: _currentFilter != _defaultFilter,
              onPressed: () => _openFilters(facilities),
            )
          else
            MonthFilterButton(
              month: _monthDate,
              lastDate: DateTime.now(),
              onSelected: (date) => _onMonthChanged(
                '${date.year}-${date.month.toString().padLeft(2, '0')}',
              ),
            ),
          Gap(spacing.s8),
        ],
      ),
      floatingActionButton: PermissionGate(
        permissions: const [UserPermission.facilityExpenseCreate],
        child: FloatingActionButton(
          onPressed: _onAddExpense,
          backgroundColor: context.color.primary,
          foregroundColor: context.color.onPrimary,
          child: const Icon(Icons.add),
        ),
      ),
      body: _FacilityExpenseBody(listAsync: listAsync, onRetry: _fetch),
    );
  }
}
