import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../domain/entities/login_entity.dart';
import '../../../domain/entities/menu_configuration_entity.dart';
import '../application_state/menu_configuration_provider/menu_configuration_provider.dart';
import '../application_state/saved_account_sync_provider/saved_account_sync_provider.dart';
import '../application_state/push_lifecycle_provider/push_lifecycle_provider.dart';
import '../../features/notification/riverpod/app_notifications_provider.dart';
import '../gen/assets.gen.dart';
import '../router/app_navigation.dart';
import '../router/routes.dart';
import '../router/shell_tab_config.dart';
import '../theme/theme.dart';
import 'permission_gate.dart';

class NavigationShell extends ConsumerStatefulWidget {
  const NavigationShell({super.key, required this.statefulNavigationShell});

  final StatefulNavigationShell statefulNavigationShell;

  @override
  ConsumerState<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends ConsumerState<NavigationShell>
    with WidgetsBindingObserver {
  StatefulNavigationShell get statefulNavigationShell =>
      widget.statefulNavigationShell;

  // WHY cached: `ref` is unusable in dispose(), and the notifier is keepAlive,
  // so this reference stays valid for the stop() call below.
  late final PushLifecycle _pushLifecycle;

  // WHY cached: the tab history outlives rebuilds and is also read by the
  // screens' own back buttons (see AppNavigation).
  late final ShellHistory _history;

  // The first tab in the bar; the system back button ends here before it
  // closes the app. Set on every build from the permitted tabs.
  int _homeBranch = 0;

  // WHY here: the shell mounts once per authenticated session (fresh login or
  // restored at cold start) and outlives tab switches, so it is the one place
  // that covers "after login" without touching the login flow. The backend
  // sends no push when a layout changes, hence the refresh on every resume.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _history = ref.read(shellHistoryProvider)
      ..onBranchShown(statefulNavigationShell.currentIndex);
    ref.read(menuConfigProvider.notifier).refresh();
    ref.read(savedAccountSyncProvider.notifier).start();

    _pushLifecycle = ref.read(pushLifecycleProvider.notifier);
    final launchedFromPush = _pushLifecycle.start(
      onOpenNotifications: _openNotifications,
      onDoorRelayFailed: _onDoorRelayFailed,
    );
    if (launchedFromPush) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openNotifications());
    }
  }

  void _openNotifications() {
    if (!mounted) return;
    ref.read(appNotificationsProvider.notifier).refresh();
    context.pushNamed(Routes.notifications);
  }

  void _onDoorRelayFailed() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Door relay failed. Your access has been refunded.',
        ),
        backgroundColor: Colors.red.shade700,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Go to Door Control',
          textColor: Colors.white,
          onPressed: () {
            context.pushNamed(Routes.tabDoorControl);
          },
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(NavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _history.onBranchShown(statefulNavigationShell.currentIndex);
  }

  // System back on a tab with nothing above it: the tab we came from, then the
  // first tab, and only then leave the app.
  void _onSystemBack() {
    final previous = _history.takePrevious();
    if (previous != null) {
      statefulNavigationShell.goBranch(previous);

      return;
    }
    if (statefulNavigationShell.currentIndex != _homeBranch) {
      _history.suppressNext();
      statefulNavigationShell.goBranch(_homeBranch);

      return;
    }
    SystemNavigator.pop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(menuConfigProvider.notifier).refresh();
      ref.read(pushLifecycleProvider.notifier).onResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pushLifecycle.stop();
    super.dispose();
  }

  void _onTabSelected({
    required List<ResolvedShellTab> visibleTabs,
    required int index,
  }) {
    final tab = visibleTabs[index].config;
    statefulNavigationShell.goBranch(tab.branchIndex);
  }

  BottomNavigationBarItem _navItem(
    BuildContext context, {
    required SvgGenImage asset,
    required String label,
  }) {
    final muted = context.color.text.muted;
    final primary = context.color.primary;
    final spacing = context.dimensions.spacing;

    return BottomNavigationBarItem(
      label: label,
      icon: Padding(
        padding: EdgeInsets.all(spacing.s6),
        child: asset.svg(
          width: spacing.s30,
          height: spacing.s30,
          colorFilter: ColorFilter.mode(muted, BlendMode.srcIn),
        ),
      ),
      activeIcon: Padding(
        padding: EdgeInsets.all(spacing.s6),
        child: asset.svg(
          width: spacing.s30,
          height: spacing.s30,
          colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // WHY watched here, not inside the builder below: `ref.watch` is only valid
    // during this widget's own build, and the builder runs later, inside
    // PermissionSetScope's build.
    final menuConfig = ref.watch(menuConfigProvider);
    final session = ref.read(getUserSessionUseCaseProvider).call();
    final hasPartner = session?.partner != null;

    return PermissionSetScope(
      builder: (context, permissions) =>
          _buildShell(context, permissions, menuConfig, hasPartner: hasPartner ?? true),
    );
  }

  Widget _buildShell(
    BuildContext context,
    Set<UserPermission> permissions,
    MenuConfigurationEntity? menuConfig,
    {bool hasPartner = true}
  ) {
    final visibleTabs = permittedShellTabs(permissions, menuConfig: menuConfig, hasPartner: hasPartner);
    if (visibleTabs.isNotEmpty) {
      _homeBranch = visibleTabs.first.config.branchIndex;
    }

    // WHY: a branch the server did not put in the bar (a drawer row that opened
    // a tab page) is reached from the Menu tab, so that tab stays highlighted.
    final menuIndex = visibleTabs.indexWhere(
      (tab) => tab.config.itemKey == null,
    );
    final branchIndex = visibleTabs.indexWhere(
      (tab) => tab.config.branchIndex == statefulNavigationShell.currentIndex,
    );
    final selectedIndex = branchIndex >= 0 ? branchIndex : menuIndex;

    // WHY: the Tracking screen is a full-screen map, so it hides the bar and
    // brings its own back button (to the Menu tab).
    final isFullScreenBranch =
        statefulNavigationShell.currentIndex ==
        shellTabConfigs
            .firstWhere((tab) => tab.route == Routes.tracking)
            .branchIndex;

    // WHY PopScope: go_router offers the back press to every navigator above
    // the shell first, so this only fires when no page is left to pop.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onSystemBack();
      },
      child: Scaffold(
        body: statefulNavigationShell,
        bottomNavigationBar: visibleTabs.length < 2 || isFullScreenBranch
            ? null
            : BottomNavigationBar(
                selectedItemColor: context.color.primary,
                unselectedItemColor: context.color.text.muted,
                unselectedLabelStyle: context.textStyle.labelMedium12,
                selectedLabelStyle: context.textStyle.labelMedium12,
                currentIndex: selectedIndex < 0 ? 0 : selectedIndex,
                onTap: (index) =>
                    _onTabSelected(visibleTabs: visibleTabs, index: index),
                items: [
                  for (final tab in visibleTabs)
                    _navItem(
                      context,
                      asset: tab.config.icon,
                      label: tab.label(context),
                    ),
                ],
              ),
      ),
    );
  }
}
