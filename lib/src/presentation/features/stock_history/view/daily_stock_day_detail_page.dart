import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../../core/router/app_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/permission_gate.dart';
import '../riverpod/daily_stock_day_detail_provider.dart';
import '../riverpod/stock_entry_actions_provider.dart';
import '../sheets/edit_stock_entry_sheet.dart';
import '../utils/stock_history_format.dart';
import '../widgets/daily_stock_day_summary.dart';
import '../widgets/daily_stock_shimmer.dart';

/// One saved day of a facility: who updated it, every item's numbers, and the
/// actions to edit or lock it.
class DailyStockDayDetailPage extends ConsumerWidget {
  const DailyStockDayDetailPage({
    super.key,
    required this.facilityId,
    required this.date,
  });

  final int facilityId;
  final DateTime date;

  Future<void> _edit(
    BuildContext context,
    DailyStockDayDetailEntity detail,
  ) async {
    final saved = await showEditStockEntrySheet(context, detail);
    if (!saved || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.locale.stockEntryUpdated)));
  }

  Future<void> _lock(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.locale.stockLockDayTitle),
        content: Text(dialogContext.locale.stockLockDayMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.locale.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.locale.stockLockDay),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final failure = await ref
        .read(stockEntryActionsProvider.notifier)
        .lock(facilityId: facilityId, date: date);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure?.localized(context) ?? context.locale.stockDayLocked,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(
      dailyStockDayDetailProvider(facilityId: facilityId, date: date),
    );
    final isBusy = ref.watch(stockEntryActionsProvider).isLoading;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(
        title: context.stockDate(date),
        subtitle: detailAsync.valueOrNull?.facilityName,
      ),
      body: detailAsync.when(
        loading: () => const DailyStockDayDetailShimmer(),
        error: (error, _) => AppErrorWidget(
          message: error.localizedMessage(context),
          onRetry: () => ref.invalidate(
            dailyStockDayDetailProvider(facilityId: facilityId, date: date),
          ),
        ),
        data: (detail) => _Content(
          detail: detail,
          isBusy: isBusy,
          onEdit: () => _edit(context, detail),
          onLock: () => _lock(context, ref),
          onOpenItem: (line) => context.openPage(
            Routes.stockHistory,
            extra: (facilityId, line.itemId),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.detail,
    required this.isBusy,
    required this.onEdit,
    required this.onLock,
    required this.onOpenItem,
  });

  final DailyStockDayDetailEntity detail;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onLock;
  final ValueChanged<StockEntryLineEntity> onOpenItem;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return ListView(
      padding: EdgeInsets.all(spacing.s16),
      children: [
        DailyStockDaySummary(detail: detail),
        Gap(spacing.s16),
        PermissionSetScope(
          builder: (context, held) => DailyStockLinesTable(
            lines: detail.lines,
            onLineTap: held.contains(UserPermission.facilityStockTargetView)
                ? onOpenItem
                : null,
          ),
        ),
        Gap(spacing.s16),
        Container(
          padding: EdgeInsets.all(spacing.s12),
          decoration: BoxDecoration(
            color: color.subtle,
            borderRadius: BorderRadius.circular(radius.r10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                detail.isLocked
                    ? Icons.lock_outline_rounded
                    : Icons.info_outline_rounded,
                size: spacing.s16,
                color: color.icon,
              ),
              Gap(spacing.s8),
              Expanded(
                child: Text(
                  detail.isLocked
                      ? context.locale.stockLockedHint
                      : context.locale.stockEditHint,
                  style: context.textStyle.bodySmall.copyWith(
                    color: color.text.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!detail.isLocked)
          PermissionSetScope(
            builder: (context, held) {
              final canEdit = held.contains(
                UserPermission.shiftStockCountCreate,
              );
              final canLock = held.contains(UserPermission.shiftStockCountLock);
              if (!canEdit && !canLock) return const SizedBox.shrink();

              return Padding(
                padding: EdgeInsets.only(top: spacing.s12),
                child: Row(
                  children: [
                    if (canEdit)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isBusy ? null : onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(context.locale.stockEditEntry),
                        ),
                      ),
                    if (canEdit && canLock) Gap(spacing.s12),
                    if (canLock)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy ? null : onLock,
                          icon: const Icon(Icons.lock_outline_rounded),
                          label: Text(context.locale.stockLockDay),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
