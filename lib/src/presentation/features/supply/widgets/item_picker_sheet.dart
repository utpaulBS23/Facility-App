import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/load_more.dart';
import '../../../core/widgets/selection_option_tile.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/supply_item_picker_provider.dart';

/// Pick one of a facility's items that need restocking. Loads 20 at a time
/// and the next page when the list scrolls near its end.
///
/// Pops a `({FacilityStockBalanceEntity value})` record, like
/// `SelectionPickerSheet`.
class ItemPickerSheet extends ConsumerWidget {
  const ItemPickerSheet({
    super.key,
    required this.facilityId,
    required this.selectedItemId,
  });

  final int facilityId;
  final int? selectedItemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final provider = supplyItemPickerProvider(facilityId);
    final async = ref.watch(provider);
    final page = async.valueOrNull;

    final Widget body;
    if (async.hasError && page == null) {
      body = AppErrorWidget(
        message: async.error!.localizedMessage(context),
        onRetry: () => ref.invalidate(provider),
      );
    } else if (page == null) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (page.items.isEmpty) {
      body = Padding(
        padding: EdgeInsets.all(spacing.s24),
        child: Center(
          child: Text(
            context.locale.supplyNoItemsToRequest,
            style: context.textStyle.bodyMedium.copyWith(
              color: context.color.text.secondary,
            ),
          ),
        ),
      );
    } else {
      body = LoadMoreListener(
        onLoadMore: () => ref.read(provider.notifier).loadMore(),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            spacing.s16,
            0,
            spacing.s16,
            spacing.s16,
          ),
          itemCount: page.items.length + (page.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => Gap(spacing.s8),
          itemBuilder: (context, index) {
            if (index == page.items.length) return const LoadMoreFooter();
            final item = page.items[index];

            return SelectionOptionTile(
              label: item.localizedItemName(context.languageCode),
              selected: item.stockItemId == selectedItemId,
              onTap: () => Navigator.of(context).pop((value: item)),
            );
          },
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      decoration: BoxDecoration(
        color: context.color.scaffoldBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius.r12)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Gap(spacing.s12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.color.borderSubtle,
                  borderRadius: BorderRadius.circular(radius.r4),
                ),
              ),
              Gap(spacing.s16),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.s16),
                child: LabelLargeText(context.locale.selectItem),
              ),
              Gap(spacing.s8),
              Flexible(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
