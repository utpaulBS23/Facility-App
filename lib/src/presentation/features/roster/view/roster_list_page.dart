import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/api_date.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/shift_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/app_dropdown_button_form_field.dart';
import '../../../core/widgets/facility_picker_sheet.dart';
import '../../../core/widgets/form_dialog_shell.dart';
import '../../../core/widgets/load_more.dart';
import '../../../core/widgets/permission_gate.dart';
import '../riverpod/create_roster_provider.dart';
import '../riverpod/publish_roster_provider.dart';
import '../riverpod/roster_list_provider.dart';
import '../riverpod/shift_global_config_provider.dart';

part '../widgets/create_roster_dialog.dart';
part '../widgets/create_roster_dialog_active_days_field.dart';
part '../widgets/create_roster_dialog_facility_field.dart';
part '../widgets/create_roster_dialog_field_label.dart';
part '../widgets/create_roster_dialog_info_box.dart';
part '../widgets/create_roster_dialog_week_start_field.dart';
part '../widgets/day_chip_selector.dart';
part '../widgets/roster_card.dart';
part '../widgets/roster_card_active_days_row.dart';
part '../widgets/roster_card_labeled_text.dart';
part '../widgets/roster_card_pill.dart';
part '../widgets/roster_list_body.dart';

class RosterListPage extends ConsumerStatefulWidget {
  const RosterListPage({super.key});

  @override
  ConsumerState<RosterListPage> createState() => _RosterListPageState();
}

class _RosterListPageState extends ConsumerState<RosterListPage> {
  int? _selectedFacilityId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  Future<void> _loadInitialData() async {
    _selectInitialFacility();
    await ref.read(shiftGlobalConfigProvider.notifier).fetch();
  }

  // WHY: accessible_facilities comes from the login response, cached on the
  // keepAlive session repository — no network call needed here.
  void _selectInitialFacility() {
    final facilities = ref.read(userSessionProvider)?.accessibleFacilities;
    if (facilities == null || facilities.isEmpty || !mounted) return;
    for (final facility in facilities) {
      if (facility.isPrimary) {
        _onFacilitySelected(facility.id);
        return;
      }
    }
    _onFacilitySelected(facilities.first.id);
  }

  void _onFacilitySelected(int facilityId) {
    setState(() => _selectedFacilityId = facilityId);
    ref.read(rosterListProvider.notifier).fetch(facilityId: facilityId);
  }

  Future<void> _pickFacility(List<AccessibleFacilityEntity> facilities) async {
    final result = await showModalBottomSheet<({int? facilityId})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FacilityPickerSheet(
        facilities: facilities,
        selectedFacilityId: _selectedFacilityId,
      ),
    );
    if (result?.facilityId != null) _onFacilitySelected(result!.facilityId!);
  }

  void _onRosterTap(RosterEntity roster) {
    context.pushNamed(Routes.rosterShifts, extra: roster);
  }

  Future<void> _onCreateRoster() async {
    final facilityId = _selectedFacilityId;
    final weekStartDay = await _resolveWeekStartDay();
    if (!mounted || weekStartDay == null) return;

    final created = await showDialog<bool>(
      context: context,
      builder: (_) => CreateRosterDialog(
        initialFacilityId: facilityId,
        weekStartDay: weekStartDay,
      ),
    );
    if (created != true || !mounted) return;

    final createdFacilityId = ref
        .read(createRosterProvider)
        .valueOrNull
        ?.facilityId;
    final refreshFacilityId = createdFacilityId ?? facilityId;
    if (refreshFacilityId != null) {
      _onFacilitySelected(refreshFacilityId);
    }
  }

  Future<int?> _resolveWeekStartDay() async {
    final configState = ref.read(shiftGlobalConfigProvider);
    final weekStartDay = configState.valueOrNull?.weekStartDay;
    if (weekStartDay != null) return weekStartDay;

    if (configState.isLoading) {
      _showSnackBar(context.locale.loading);
      return null;
    }

    await ref.read(shiftGlobalConfigProvider.notifier).fetch();
    if (!mounted) return null;

    final refreshedState = ref.read(shiftGlobalConfigProvider);
    final refreshedWeekStartDay = refreshedState.valueOrNull?.weekStartDay;
    if (refreshedWeekStartDay != null) return refreshedWeekStartDay;

    if (refreshedState case AsyncError(:final error)) {
      _showSnackBar(error.localizedMessage(context));
    }

    return null;
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final facilities =
        ref.watch(userSessionProvider)?.accessibleFacilities ??
        const <AccessibleFacilityEntity>[];
    final selectedFacilityName = facilities
        .cast<AccessibleFacilityEntity?>()
        .firstWhere((f) => f?.id == _selectedFacilityId, orElse: () => null)
        ?.localizedName(context.languageCode);
    final rosterState = ref.watch(rosterListProvider);
    final shiftGlobalConfigState = ref.watch(shiftGlobalConfigProvider);

    ref.listen(publishRosterProvider, (previous, next) {
      if (next is AsyncData && next.value != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.locale.rosterPublishedSuccessfully)),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!.localizedMessage(context))),
        );
      }
    });

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(
        title: context.locale.rosters,
        actions: [
          if (facilities.length > 1)
            TextButton.icon(
              onPressed: () => _pickFacility(facilities),
              icon: const Icon(Icons.apartment_outlined, size: 18),
              label: Text(
                selectedFacilityName ?? context.locale.facilityName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
      floatingActionButton: PermissionGate(
        permissions: [UserPermission.rosterCreate],
        child: FloatingActionButton(
          onPressed: _onCreateRoster,
          tooltip: shiftGlobalConfigState.isLoading
              ? context.locale.loading
              : null,
          child: const Icon(Icons.add_rounded),
        ),
      ),
      body: _RosterListBody(
        rosterState: rosterState,
        onRosterTap: _onRosterTap,
      ),
    );
  }
}
