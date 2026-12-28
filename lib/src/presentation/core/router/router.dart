import 'package:facility_management_app/src/presentation/features/app_update/view/app_update_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../core/extensions/riverpod_extensions.dart';
import '../../../core/logger/log.dart';
import '../../../domain/entities/app_permission.dart';
import '../../../domain/entities/attendance_entity.dart';
import '../../../domain/entities/facility_entity.dart';
import '../../../domain/entities/manual_attendance_entity.dart';
import '../../../domain/entities/shift_entity.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../domain/entities/task_occurrence_entity.dart';
import '../../../domain/entities/visit_entity.dart';
import '../../../domain/entities/leave/leave_request_entity.dart';
import '../application_state/menu_configuration_provider/menu_configuration_provider.dart';
import '../utils/menu_config_resolver.dart';
import '../../features/attendance/view/attendance_page.dart';
import '../../features/authentication/forgot_password/view/create_new_password_page.dart';
import '../../features/authentication/forgot_password/view/otp_verification_page.dart';
import '../../features/authentication/forgot_password/view/reset_password_page.dart';
import '../../features/authentication/forgot_password/view/reset_password_success_page.dart';
import '../../features/authentication/login/view/login_page.dart';
// import '../../features/app_update/view/app_update_checker.dart';
import '../widgets/session_expired_dialog.dart';
import '../../features/additional_income/view/additional_income_page.dart';
import '../../features/additional_income/view/add_additional_income_page.dart';
import '../../features/check_in_out/view/selfie_camera_page.dart';
import '../../features/check_in_out/view/shift_check_in_page.dart';
import '../../features/dashboard/view/dashboard_page.dart';
import '../../features/door_lock/view/door_lock_page.dart';
import '../../features/door_access/view/door_control_page.dart';
import '../../features/door_access/view/door_control_tab_page.dart';
import '../../features/door_access/view/door_unlock_result_page.dart';
import '../../features/door_access/riverpod/door_lock_action_provider.dart';
import '../../features/claim_expense/view/claim_expense_page.dart';
import '../../features/claim_expense/view/travel_expenses_page.dart';
import '../../features/cash_collection/view/add_manual_income_page.dart';
import '../../features/cash_collection/view/manual_income_page.dart';
import '../../features/facility_expense/view/add_facility_expense_page.dart';
import '../../features/claim_expense/view/travel_expense_details_page.dart';
import '../../features/facility_expense/view/facility_expense_page.dart';
import '../../features/toilet_location/view/toilet_details_page.dart';
import '../../features/toilet_location/view/toilet_earning_report_page.dart';
import '../../features/toilet_location/view/toilet_location_page.dart';
import '../../features/facility_map/view/facility_map_page.dart';
import '../../features/gateway_management/view/gateway_management_page.dart';
import '../../features/leave/view/apply_leave_page.dart';
import '../../features/leave/view/leave_details_page.dart';
import '../../features/leave/view/leave_requests_page.dart';
import '../../features/leave/view/leave_submitted_page.dart';
import '../../features/leave/view/select_attendant_page.dart';
import '../../features/menu/view/menu_page.dart';
import '../../features/menu/widgets/menu_item_config.dart';
import '../../features/my_attendance/view/my_attendance_page.dart';
import '../../features/my_attendance/view/supervisor_attendance_details_page.dart';
import '../../features/my_visits/view/my_visits_page.dart';
import '../../features/notification/view/notification_settings_page.dart';
import '../../features/notification/view/notifications_page.dart';
import '../../features/occurrence/view/occurrence_checklist_page.dart';
import '../../features/occurrence/view/occurrence_page.dart';
import '../../features/profile/view/my_profile_page.dart';
import '../../features/profile/view/profile_page.dart';
import '../../features/report/view/consumption_report_page.dart';
import '../../features/report/view/profit_report_page.dart';
import '../../features/stock/view/stock_averaging_details_page.dart';
import '../../features/stock/view/stock_averaging_page.dart';
import '../../features/stock/view/stock_page.dart';
import '../../features/stock_history/view/daily_stock_day_detail_page.dart';
import '../../features/stock_history/view/daily_stock_days_page.dart';
import '../../features/stock_history/view/daily_stock_facilities_page.dart';
import '../../features/stock_history/view/stock_entry_page.dart';
import '../../features/stock_history/view/stock_history_page.dart';
import '../../features/supply_request/view/supply_request_page.dart';
import '../../features/tasks/view/assign_task_staff_page.dart';
import '../../features/tasks/view/task_detail_page.dart';
import '../../features/tasks/view/task_page.dart';
import '../../features/inspection_checklist/view/inspection_checklist_page.dart';
import '../../features/issues/view/create_issue_page.dart';
import '../../features/issues/view/issue_detail_page.dart';
import '../../features/my_visits/view/visit_detail_page.dart';
import '../../features/roster/view/roster_assign_staff_page.dart';
import '../../features/roster/view/roster_list_page.dart';
import '../../features/roster/view/roster_shifts_page.dart';
import '../../features/shift/models/assign_staff_args.dart';
import '../../features/shift/view/assign_staff_page.dart';
import '../../features/shift/view/shift_tab.dart';
import '../../features/shift/update_stock/view/update_stock_page.dart';
import '../../features/shift/widgets/no_shift_today_widget.dart';
import '../../features/shift/widgets/shift_not_yet_accessible_widget.dart';
import '../../features/shift/widgets/shift_window_closed_widget.dart';
import '../../features/splash/view/splash_page.dart';
import '../../features/supervisor_tracking/view/supervisor_tracking_page.dart';
import '../../../domain/entities/supply/delivery_entity.dart';
import '../../../domain/entities/supply/supply_request_entity.dart';
import '../../features/supply/view/confirm_delivery_page.dart';
import '../../features/supply/view/delivery_complaint_page.dart';
import '../../features/supply/view/request_details_page.dart';
import '../../features/supply/view/new_request_page.dart';
import '../../features/supply/view/supply_requests_page.dart';
import '../../features/training/view/training_session_details_page.dart';
import '../../features/training/view/training_sessions_page.dart';

import '../widgets/app_startup/startup_widget.dart';
import '../widgets/navigation_shell.dart';
import 'router_state/router_state_provider.dart';
import 'routes.dart';
import 'shell_tab_config.dart';

part 'parts/apply_leave_routes.dart';
part 'parts/attendance_routes.dart';
part 'parts/toilet_location_routes.dart';
part 'parts/authentication_routes.dart';
part 'parts/gateway_routes.dart';
part 'parts/on_boarding_routes.dart';
part 'parts/menu_item_routes.dart';
part 'parts/my_visits_routes.dart';
part 'parts/occurrence_routes.dart';
part 'parts/issue_routes.dart';
part 'parts/task_routes.dart';
part 'parts/shell_routes.dart';
part 'parts/shift_check_in_routes.dart';
part 'parts/shift_routes.dart';
part 'parts/roster_routes.dart';
part 'parts/stock_routes.dart';
part 'parts/supply_routes.dart';
part 'parts/profile_routes.dart';
part 'parts/training_routes.dart';
part 'router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Root');

/// Routes reachable without a session.
///
/// WHY: a prefix test rather than a list — the password-reset flow is nested
/// under `/login`, so its child paths (`/login/reset-password/…`) must stay
/// reachable while logged out. Anything not matched here requires a session.
bool _isPublicRoute(String path) =>
    path == Routes.login ||
    path.startsWith('${Routes.login}/') ||
    path == Routes.splash ||
    path == Routes.initial;

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    debugLogDiagnostics: true,
    refreshListenable: Listenable.merge([
      ref.asListenable(routerStateProvider),
      ref.watch(sessionClearedListenableProvider),
    ]),
    initialLocation: Routes.initial,
    redirect: (context, state) {
      Log.info('Redirecting to ${state.uri}');
      if ([
        Routes.initial,
        Routes.onboarding,
        Routes.splash,
      ].contains(state.uri.path)) {
        return ref.asListenable(routerStateProvider).value;
      }

      final session = ref.read(getUserSessionUseCaseProvider).call();

      // WHY: nothing used to stop an unauthenticated deep link or a
      // programmatic push from rendering a shell tab — the redirect only ever
      // compared permissions. After a failed token refresh that meant a screen
      // that could do nothing but fire 401s. The session is torn down with the
      // token (see SessionService.onCleared), so a null session here is the
      // same statement as "no token".
      if (session == null && !_isPublicRoute(state.uri.path)) {
        return Routes.login;
      }

      // WHY: hiding a navbar item or menu row is cosmetic — deep links and
      // programmatic navigation can still target a shell branch or a
      // menu-pushed route the user lacks permission for. Redirect those to
      // the first permitted tab. Both tables share the same {route,
      // permissions} shape, so one loop covers both.
      if (session != null) {
        // WHY the server layout is consulted here too: it decides what the
        // menu offers, so a deep link to a screen the server doesn't list (or
        // has gated away) must not get through either.
        final menuConfig = ref.read(menuConfigProvider);
        final hasPartner = session.partner != null;
        for (final tab in shellTabConfigs) {
          if (tab.route == state.uri.path &&
              !isMenuItemPermitted(
                itemKey: tab.itemKey?.key,
                fallback: tab.permissions,
                held: session.permissions,
                menuConfig: menuConfig,
              )) {
            return firstPermittedShellRoute(
              session.permissions,
              menuConfig: menuConfig,
              hasPartner: hasPartner,
            );
          }
        }
        for (final item in menuItemConfigs) {
          if (item.route == state.uri.path &&
              !isMenuItemPermitted(
                itemKey: item.itemKey?.key,
                fallback: item.permissions,
                held: session.permissions,
                menuConfig: menuConfig,
              )) {
            return firstPermittedShellRoute(
              session.permissions,
              menuConfig: menuConfig,
              hasPartner: hasPartner,
            );
          }
        }

        // WHY: the loops above only match exact paths, so the sub-routes of a
        // feature (add form, details) were reachable by deep link without the
        // permission the in-page controls assume.
        final path = state.uri.path;
        final subRoutePermissions = <UserPermission>[
          if (path == Routes.addTravelExpense)
            UserPermission.travelExpenseCreate
          else if (path == Routes.stockHistory)
            UserPermission.facilityStockTargetView
          else if (path == Routes.stockEntry)
            UserPermission.shiftStockCountCreate
          else if (path.startsWith(Routes.dailyStock))
            UserPermission.shiftStockCountView
          else if (path.startsWith('/claim-expense/details/')) ...[
            UserPermission.travelExpenseView,
            UserPermission.travelExpenseReview,
          ],
        ];
        if (subRoutePermissions.isNotEmpty &&
            !session.canAny(subRoutePermissions)) {
          return firstPermittedShellRoute(
            session.permissions,
            menuConfig: menuConfig,
            hasPartner: session.partner != null,
          );
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.initial,
        name: Routes.initial,
        pageBuilder: (context, state) {
          return const NoTransitionPage(
            child: AppStartupWidget(
              loading: SplashPage(),
              loaded: SplashPage(),
            ),
          );
        },
      ),
      ..._onboardingRoutes(ref),
      ..._authenticationRoutes(ref),
      ..._applyLeaveRoutes(ref),
      ..._shiftCheckInRoutes(ref),
      ..._shiftRoutes(ref),
      ..._rosterRoutes(ref),
      ..._attendanceRoutes(ref),
      ..._myVisitsRoutes(ref),
      ..._occurrenceRoutes(ref),
      ..._menuItemRoutes(ref),
      ..._stockRoutes(ref),
      ..._toiletLocationRoutes(ref),
      ..._issueRoutes(ref),
      ..._supplyRoutes(ref),
      ..._profileRoutes(ref),
      ..._gatewayRoutes(ref),
      ..._trainingRoutes(ref),
      _shellRoutes(ref),
    ],
  );
}
