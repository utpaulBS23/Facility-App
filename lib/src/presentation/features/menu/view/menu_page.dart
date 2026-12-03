import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/base/base.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/facility_entity.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/menu_item_key.dart';
import '../../../../core/utils/localized_text.dart';
import '../../../core/application_state/localization_provider/localization_provider.dart';
import '../../../core/application_state/logout_provider/logout_provider.dart';
import '../../../core/application_state/menu_configuration_provider/menu_configuration_provider.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/app_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/menu_config_resolver.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/logout_confirm_dialog.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/menu_provider.dart';
import '../widgets/menu_item_config.dart';

part '../widgets/menu_header_section.dart';
part '../widgets/menu_item_tile.dart';
part '../widgets/menu_language_toggle.dart';
part '../widgets/menu_logout_tile.dart';

// TEMP: see the stock history rows in [_MenuPageState.build].
const _tempDailyStockConfig = MenuItemConfig(
  itemKey: MenuItemKey.stockBalance,
  route: Routes.dailyStock,
);

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> {
  // TEMP: item 8 until the ledger opens from a Stock Balance row. The
  // facility is the user's primary one (or the first they can access).
  void _openStockHistory() {
    final facilities =
        ref.read(userSessionProvider)?.accessibleFacilities ?? const [];
    if (facilities.isEmpty) return;
    final facility = facilities.firstWhere(
      (f) => f.isPrimary,
      orElse: () => facilities.first,
    );
    context.openPage(Routes.stockHistory, extra: (facility.id, 8));
  }

  void _onLogoutTap() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => LogoutConfirmDialog(
        onConfirm: () => ref.read(menuNotifierProvider.notifier).logout(),
      ),
    );
  }

  // WHY: staff have no facility picker yet — the door control screen is
  // scoped to whichever facility this account can see first. Revisit once a
  // real facility-assignment/gateway-directory concept exists.
  void _onDoorControlTap() {
    final facilities = ref.read(userSessionProvider)?.accessibleFacilities;
    if (facilities == null || facilities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.locale.noFacilityAssigned)),
      );
      return;
    }
    final primary = facilities.cast<AccessibleFacilityEntity?>().firstWhere(
      (f) => f?.isPrimary ?? false,
      orElse: () => null,
    );
    final selected = primary ?? facilities.first;
    context.pushNamed(
      Routes.doorControl,
      extra: FacilityEntity(
        id: selected.id,
        name: selected.name,
        nameBn: selected.nameBn,
        address: '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(logoutProvider, (previous, next) {
      next.when(
        data: (isSuccess) {
          if (isSuccess == true && mounted) {
            context.goNamed(Routes.login);
          }
        },
        error: (error, _) {
          if (mounted && error is Failure) {
            AppSnackBar.showError(context, error.localizedMessage(context));
          }
        },
        loading: () {},
      );
    });

    final spacing = context.dimensions.spacing;
    final color = context.color;
    final menuState = ref.watch(menuNotifierProvider);
    final isLoggingOut = ref.watch(logoutProvider).isLoading;
    final menuConfig = ref.watch(menuConfigProvider);

    return Stack(
      children: [
        ColoredBox(
          color: color.onPrimary,
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MenuHeaderSection(
                  name: localizedText(
                    context.languageCode,
                    menuState.name,
                    menuState.nameBn,
                  ),
                  email: menuState.email,
                  partnerName: localizedTextOrNull(
                    context.languageCode,
                    menuState.partnerName,
                    menuState.partnerNameBn,
                  ),
                  avatarUrl: menuState.avatarUrl,
                  appVersion: menuState.appVersion,
                  buildNumber: menuState.buildNumber,
                ),
                Gap(spacing.s16),
                Expanded(
                  child: PermissionSetScope(
                    builder: (context, permissions) {
                      final languageCode = Localizations.localeOf(
                        context,
                      ).languageCode;
                      final configByKey = {
                        for (final config in menuItemConfigs)
                          if (config.itemKey != null) config.itemKey!: config,
                      };
                      // WHY server list drives the rows: the drawer is exactly
                      // what the backend sent. Keys this build has no screen
                      // for are skipped.
                      final rows = <Widget>[
                        for (final item in permittedMenuItems(
                          menuConfig?.drawer,
                          permissions,
                        ))
                          if (MenuItemKey.fromKey(item.itemKey) case final key?)
                            if (configByKey[key] case final config?)
                              _MenuItemTile(
                                config: config,
                                title: item.localizedLabel(languageCode),
                                subtitle: item.localizedSublabel(languageCode),
                                onTap: key == MenuItemKey.doorLock
                                    ? _onDoorControlTap
                                    : null,
                              ),
                      ];

                      // WHY SingleChildScrollView, not a bare Column: the
                      // menu list has grown past what fits on smaller
                      // screens (My Attendance, Claim Expense, etc.) —
                      // without scrolling, the trailing items (notification,
                      // logout) overflow off-screen.
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.dimensions.padding.p16,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ...rows,
                              // TEMP: hardcoded entry points for the stock
                              // history module while it runs on mock data.
                              // Remove once the server menu lists it.
                              PermissionGate(
                                permissions: const [
                                  UserPermission.shiftStockCountView,
                                ],
                                child: _MenuItemTile(
                                  config: _tempDailyStockConfig,
                                  title: context.locale.dailyStock,
                                ),
                              ),
                              PermissionGate(
                                permissions: const [
                                  UserPermission.facilityStockTargetView,
                                ],
                                child: _MenuItemTile(
                                  config: _tempDailyStockConfig,
                                  title: context.locale.stockHistory,
                                  onTap: _openStockHistory,
                                ),
                              ),
                              // WHY: notificationView permission not yet
                              // granted by backend — show unconditionally
                              // until it is. It's always the last config
                              // row, so it's the only one with no divider.
                              _MenuItemTile(
                                config: notificationMenuItemConfig,
                                title: context.locale.notification,
                                subtitle: context.locale.notificationSubtitle,
                                showDivider: false,
                              ),
                              Gap(spacing.s8),
                              _LogoutTile(onTap: _onLogoutTap),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Gap(spacing.s8),
              ],
            ),
          ),
        ),
        if (isLoggingOut) const LoadingOverlay(),
      ],
    );
  }
}
