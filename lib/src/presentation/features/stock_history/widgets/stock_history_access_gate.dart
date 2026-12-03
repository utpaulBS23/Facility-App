import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/base/failure.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/detail_app_bar.dart';

/// Lets only supervisors into the stock history module.
///
/// WHY one gate for every screen: the module is not split by role. Whoever may
/// open it sees all of it, so each route wraps its page here instead of each
/// page repeating a check. "Supervisor" is the app's own definition
/// ([ShiftEntitlement.supervisor]); client-side only, the server still decides.
class StockHistoryAccessGate extends ConsumerWidget {
  const StockHistoryAccessGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSupervisor =
        ref.watch(userSessionProvider)?.shiftEntitlement ==
        ShiftEntitlement.supervisor;
    if (isSupervisor) return child;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(title: context.locale.stockHistory),
      body: AppErrorWidget(
        message: Failure.permissionDenied.localized(context),
      ),
    );
  }
}
