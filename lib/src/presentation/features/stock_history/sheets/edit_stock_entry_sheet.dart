import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/stock_history/daily_stock_day_detail_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_sheet_frame.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/item_stepper_input.dart';
import '../riverpod/stock_entry_actions_provider.dart';
import '../utils/stock_history_format.dart';
import '../widgets/daily_stock_day_summary.dart';

/// Opens the edit sheet for a saved day. Resolves true when it was saved.
Future<bool> showEditStockEntrySheet(
  BuildContext context,
  DailyStockDayDetailEntity detail,
) async {
  final saved = await showAppSheet<bool>(
    context,
    (_) => EditStockEntrySheet(detail: detail),
  );

  return saved ?? false;
}

/// Change what each item consumed on a saved day, with a reason.
class EditStockEntrySheet extends ConsumerStatefulWidget {
  const EditStockEntrySheet({super.key, required this.detail});

  final DailyStockDayDetailEntity detail;

  @override
  ConsumerState<EditStockEntrySheet> createState() =>
      _EditStockEntrySheetState();
}

class _EditStockEntrySheetState extends ConsumerState<EditStockEntrySheet> {
  final _reason = TextEditingController();
  late final Map<int, int> _consumed = {
    for (final line in widget.detail.lines) line.itemId: line.consumed,
  };
  bool _submitted = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  int get _total => _consumed.values.fold(0, (a, b) => a + b);

  bool get _canSave =>
      _reason.text.trim().isNotEmpty && _total != widget.detail.totalConsumed;

  Future<void> _save() async {
    setState(() => _submitted = true);
    final failure = await ref
        .read(stockEntryActionsProvider.notifier)
        .edit(
          facilityId: widget.detail.facilityId,
          date: widget.detail.date,
          consumedByItem: _consumed,
          reason: _reason.text.trim(),
        );
    if (!mounted) return;
    if (failure != null) {
      setState(() => _submitted = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.localized(context))));

      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;
    final detail = widget.detail;
    final unit = detail.lines.firstOrNull?.unit ?? '';

    return AppSheetFrame(
      title: context.locale.stockEditSheetTitle,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _submitted
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(context.locale.cancel),
            ),
          ),
          Gap(spacing.s12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _canSave && !_submitted ? _save : null,
              child: _submitted
                  ? SizedBox(
                      width: spacing.s20,
                      height: spacing.s20,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.locale.saveChanges),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StockPersonAvatar(name: detail.updatedBy),
              Gap(spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.updatedBy,
                      style: textStyle.titleMedium.copyWith(
                        color: color.text.primary,
                      ),
                    ),
                    Text(
                      '${detail.facilityName} · ${context.stockDate(detail.date)}',
                      style: textStyle.bodySmall.copyWith(
                        color: color.text.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(spacing.s12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: color.borderSubtle),
              borderRadius: BorderRadius.circular(radius.r12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, line) in detail.lines.indexed)
                  _EditRow(
                    line: line,
                    consumed: _consumed[line.itemId]!,
                    showDivider: i > 0,
                    onChanged: (v) =>
                        setState(() => _consumed[line.itemId] = v),
                  ),
              ],
            ),
          ),
          Gap(spacing.s12),
          Container(
            padding: EdgeInsets.all(spacing.s12),
            decoration: BoxDecoration(
              color: color.subtle,
              borderRadius: BorderRadius.circular(radius.r10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.locale.stockItemsTotalConsumed(detail.lines.length),
                    style: textStyle.bodyMedium.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ),
                Text(
                  context.locale.stockQtyWithUnit(
                    context.stockQty(_total),
                    unit,
                  ),
                  style: textStyle.titleSmall.copyWith(color: color.primary),
                ),
                if (_total != detail.totalConsumed) ...[
                  Gap(spacing.s4),
                  Text(
                    context.locale.stockQtyWas(
                      context.stockQty(detail.totalConsumed),
                    ),
                    style: textStyle.bodySmall.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Gap(spacing.s16),
          Text(
            context.locale.stockReasonLabel,
            style: textStyle.bodySmall.copyWith(color: color.text.secondary),
          ),
          Gap(spacing.s4),
          AppTextField.text(
            controller: _reason,
            hint: context.locale.stockReasonHint,
            enabled: !_submitted,
            onChanged: (_) => setState(() {}),
          ),
          Gap(spacing.s8),
        ],
      ),
    );
  }
}

/// One item of the edit sheet: its note ("Was 2 · New balance 10") and the
/// stepper. A row that differs from the saved entry is tinted and outlined.
class _EditRow extends StatelessWidget {
  const _EditRow({
    required this.line,
    required this.consumed,
    required this.showDivider,
    required this.onChanged,
  });

  final StockEntryLineEntity line;
  final int consumed;
  final bool showDivider;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final textStyle = context.textStyle;
    final edited = consumed != line.consumed;
    final balance = context.stockQty(line.opening - consumed);

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.s12,
        vertical: spacing.s6,
      ),
      decoration: BoxDecoration(
        color: edited ? color.primary.withValues(alpha: 0.08) : color.onPrimary,
        border: showDivider
            ? Border(top: BorderSide(color: color.borderSubtle))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: textStyle.titleSmall.copyWith(
                    color: color.text.primary,
                  ),
                ),
                Text(
                  edited
                      ? context.locale.stockNoteWasNewBalance(
                          context.stockQty(line.consumed),
                          balance,
                        )
                      : context.locale.stockNoteNewBalance(balance),
                  style: textStyle.bodySmall.copyWith(
                    color: edited ? color.primary : color.text.secondary,
                  ),
                ),
              ],
            ),
          ),
          Gap(spacing.s8),
          ItemStepperInput(
            quantity: consumed,
            editable: true,
            min: 0,
            max: line.opening,
            semanticLabel: '${context.locale.stockConsumed}: ${line.name}',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
