part of '../view/request_details_page.dart';

class _PendingActionButtons extends ConsumerWidget {
  const _PendingActionButtons({
    required this.onReject,
    required this.onApprove,
    required this.onDelete,
    required this.isApproveAction,
    required this.canDelete,
    this.canApproveReject = true,
  });

  final VoidCallback onReject;
  final VoidCallback onApprove;
  final VoidCallback onDelete;
  final bool isApproveAction;
  final bool canDelete;
  final bool canApproveReject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final actionState = ref.watch(supplyRequestActionProvider);
    final isBusy = actionState.isLoading;
    final isApproving = isBusy && isApproveAction;
    final isRejecting = isBusy && !isApproveAction;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        border: Border(top: BorderSide(color: color.borderSubtle)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canDelete) ...[
              SizedBox(
                width: double.infinity,
                height: spacing.s44,
                child: OutlinedButton(
                  onPressed: isBusy ? null : onDelete,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color.error),
                    foregroundColor: color.error,
                  ),
                  child: Text(context.locale.delete),
                ),
              ),
              Gap(spacing.s12),
            ],
            if (canApproveReject) ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: spacing.s44,
                      child: OutlinedButton(
                        onPressed: isBusy ? null : onReject,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: color.primary),
                          foregroundColor: color.primary,
                        ),
                        child: isRejecting
                            ? SizedBox(
                                width: spacing.s20,
                                height: spacing.s20,
                                child: CircularProgressIndicator(
                                  strokeWidth: spacing.s2,
                                  color: color.primary,
                                ),
                              )
                            : Text(context.locale.reject),
                      ),
                    ),
                  ),
                  Gap(spacing.s12),
                  Expanded(
                    child: SizedBox(
                      height: spacing.s44,
                      child: FilledButton(
                        onPressed: isBusy ? null : onApprove,
                        child: isApproving
                            ? SizedBox(
                                width: spacing.s20,
                                height: spacing.s20,
                                child: CircularProgressIndicator(
                                  strokeWidth: spacing.s2,
                                  color: color.onPrimary,
                                ),
                              )
                            : Text(context.locale.approve),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
