import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'routes.dart';

/// Tab branches the user has visited, most recent last.
///
/// WHY: switching tabs (`goNamed` on a tab route, the bottom bar, a dashboard
/// link) leaves nothing to pop, so the system back button would close the app.
/// The shell records each switch here and walks it back instead.
class ShellHistory {
  static const _maxLength = 8;

  final List<int> _stack = [];
  int? _current;
  bool _suppressNext = false;

  /// Called by the shell with the branch that is showing now.
  void onBranchShown(int branch) {
    final previous = _current;
    _current = branch;
    if (previous == null || previous == branch) return;
    // The branch we just came back to is the current one, never a "previous".
    _stack.remove(branch);
    if (_suppressNext) {
      _suppressNext = false;
      return;
    }
    _stack
      ..remove(previous)
      ..add(previous);
    if (_stack.length > _maxLength) _stack.removeAt(0);
  }

  /// The branch to go back to, or null when there is none. The next branch
  /// change is not recorded, so going back does not loop.
  int? takePrevious() {
    if (_stack.isEmpty) return null;
    _suppressNext = true;

    return _stack.removeLast();
  }

  /// Marks the next branch change as a "back", without recording it.
  void suppressNext() => _suppressNext = true;
}

final shellHistoryProvider = Provider<ShellHistory>((ref) => ShellHistory());

/// The one place pages are opened and left from: the dashboard, the menu and
/// the bottom bar all go through here, so they behave the same way.
extension AppNavigation on BuildContext {
  /// Opens a bottom-bar page (tab branch). The tab we leave stays in the
  /// history, so back returns to it.
  void openTab(String route) => goNamed(route);

  /// Opens a page on top of the current one; back pops it.
  Future<T?> openPage<T extends Object?>(
    String route, {
    Map<String, String> pathParameters = const {},
    Map<String, dynamic> queryParameters = const {},
    Object? extra,
  }) => pushNamed<T>(
    route,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    extra: extra,
  );

  /// Back for a screen's own back button: pop when there is something above,
  /// otherwise the previously visited tab, otherwise the Menu tab.
  void goBackOrToPreviousTab() {
    if (canPop()) {
      pop();

      return;
    }
    final previous = ProviderScope.containerOf(
      this,
    ).read(shellHistoryProvider).takePrevious();
    final shell = StatefulNavigationShell.maybeOf(this);
    if (previous != null && shell != null) {
      shell.goBranch(previous);

      return;
    }
    goNamed(Routes.menu);
  }
}
