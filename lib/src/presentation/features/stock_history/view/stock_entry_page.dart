import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/stock_history/stock_entry_form_entity.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../riverpod/stock_entry_actions_provider.dart';
import '../riverpod/stock_entry_form_provider.dart';
import '../sheets/entry_date_sheet.dart';
import '../utils/stock_history_format.dart';
import '../widgets/daily_stock_shimmer.dart';
import '../widgets/stock_entry_item_card.dart';

/// Where staff record how much of each item was consumed on a day.
class StockEntryPage extends ConsumerStatefulWidget {
  const StockEntryPage({super.key, required this.facilityId, this.date});

  final int facilityId;

  /// The day to open on; today when null.
  final DateTime? date;

  @override
  ConsumerState<StockEntryPage> createState() => _StockEntryPageState();
}

class _StockEntryPageState extends ConsumerState<StockEntryPage> {
  late DateTime _date = _dayOf(widget.date ?? DateTime.now());

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickDate(StockEntryFormEntity form) async {
    final picked = await showEntryDateSheet(
      context,
      selected: _date,
      filledDays: form.filledDays,
    );
    if (picked == null || picked == _date) return;
    setState(() => _date = picked);
  }

  Future<void> _save(StockEntryFormEntity form) async {
    final draft = ref.read(
      stockEntryDraftProvider(facilityId: widget.facilityId, date: _date),
    );
    final failure = await ref
        .read(stockEntryActionsProvider.notifier)
        .save(
          facilityId: widget.facilityId,
          date: _date,
          consumedByItem: {
            for (final line in form.lines) line.itemId: draft[line.itemId] ?? 0,
          },
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure?.localized(context) ?? context.locale.stockEntrySaved,
        ),
      ),
    );
    if (failure == null) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(
      stockEntryFormProvider(facilityId: widget.facilityId, date: _date),
    );
    final draft = ref.watch(
      stockEntryDraftProvider(facilityId: widget.facilityId, date: _date),
    );
    final isSaving = ref.watch(stockEntryActionsProvider).isLoading;
    final form = formAsync.valueOrNull;
    final total = form == null
        ? 0
        : form.lines.fold<int>(0, (sum, l) => sum + (draft[l.itemId] ?? 0));

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(title: context.locale.updateStock),
      body: formAsync.when(
        loading: () => const StockEntryShimmer(),
        error: (error, _) => AppErrorWidget(
          message: error.localizedMessage(context),
          onRetry: () => ref.invalidate(stockEntryFormProvider),
        ),
        data: (form) => ListView(
          padding: EdgeInsets.all(context.dimensions.spacing.s16),
          children: [
            _FacilityDateCard(
              form: form,
              date: _date,
              onPickDate: () => _pickDate(form),
            ),
            Gap(context.dimensions.spacing.s16),
            Text(
              context.locale.stockEnterConsumedHelp,
              style: context.textStyle.bodySmall.copyWith(
                color: context.color.text.secondary,
              ),
            ),
            Gap(context.dimensions.spacing.s12),
            for (final line in form.lines) ...[
              StockEntryItemCard(
                line: line,
                consumed: draft[line.itemId] ?? 0,
                onChanged: (v) => ref
                    .read(
                      stockEntryDraftProvider(
                        facilityId: widget.facilityId,
                        date: _date,
                      ).notifier,
                    )
                    .setConsumed(line.itemId, v),
              ),
              Gap(context.dimensions.spacing.s12),
            ],
          ],
        ),
      ),
      bottomNavigationBar: form == null
          ? null
          : _SaveBar(
              itemCount: form.lines.length,
              total: total,
              unit: form.lines.firstOrNull?.unit ?? '',
              isSaving: isSaving,
              onSave: () => _save(form),
            ),
    );
  }
}

class _FacilityDateCard extends StatelessWidget {
  const _FacilityDateCard({
    required this.form,
    required this.date,
    required this.onPickDate,
  });

  final StockEntryFormEntity form;
  final DateTime date;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;
    final textStyle = context.textStyle;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: spacing.s40,
                height: spacing.s40,
                decoration: BoxDecoration(
                  color: color.brandSubtle,
                  borderRadius: BorderRadius.circular(radius.r10),
                ),
                child: Icon(Icons.wc_rounded, color: color.primary),
              ),
              Gap(spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      form.facilityName,
                      style: textStyle.titleMedium.copyWith(
                        color: color.text.primary,
                      ),
                    ),
                    Text(
                      context.locale.stockDailyEntry,
                      style: textStyle.bodySmall.copyWith(
                        color: color.text.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(spacing.s16),
          Text(
            context.locale.entryDate,
            style: textStyle.bodySmall.copyWith(color: color.text.secondary),
          ),
          Gap(spacing.s4),
          Semantics(
            button: true,
            label: context.stockDate(date),
            excludeSemantics: true,
            child: InkWell(
              onTap: onPickDate,
              borderRadius: BorderRadius.circular(radius.r10),
              child: Container(
                padding: EdgeInsets.all(spacing.s12),
                decoration: BoxDecoration(
                  color: color.subtle,
                  borderRadius: BorderRadius.circular(radius.r10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: spacing.s20,
                      color: color.primary,
                    ),
                    Gap(spacing.s8),
                    Expanded(
                      child: Text(
                        context.stockDate(date),
                        style: textStyle.titleSmall.copyWith(
                          color: color.text.primary,
                        ),
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, color: color.icon),
                  ],
                ),
              ),
            ),
          ),
          Gap(spacing.s8),
          Text(
            context.locale.stockEntryDateHint,
            style: textStyle.bodySmall.copyWith(color: color.text.secondary),
          ),
        ],
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.itemCount,
    required this.total,
    required this.unit,
    required this.isSaving,
    required this.onSave,
  });

  final int itemCount;
  final int total;
  final String unit;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        border: Border(top: BorderSide(color: color.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.locale.stockItemsTotalConsumed(itemCount),
                    style: context.textStyle.bodyMedium.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ),
                Text(
                  context.locale.stockQtyWithUnit(
                    context.stockQty(total),
                    unit,
                  ),
                  style: context.textStyle.titleMedium.copyWith(
                    color: color.primary,
                  ),
                ),
              ],
            ),
            Gap(spacing.s12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isSaving ? null : onSave,
                child: isSaving
                    ? SizedBox(
                        width: spacing.s20,
                        height: spacing.s20,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.locale.stockSaveEntry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
