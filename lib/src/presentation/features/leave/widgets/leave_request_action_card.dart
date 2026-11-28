part of '../view/leave_requests_page.dart';

class _LeaveRequestActionCard extends ConsumerStatefulWidget {
  const _LeaveRequestActionCard({
    required this.leaveRequest,
    required this.onTap,
  });

  final LeaveRequestEntity leaveRequest;
  final VoidCallback onTap;

  @override
  ConsumerState<_LeaveRequestActionCard> createState() =>
      _LeaveRequestActionCardState();
}

class _LeaveRequestActionCardState
    extends ConsumerState<_LeaveRequestActionCard> {
  bool _isApproving = false;
  bool _isRejecting = false;

  Future<void> _showApproveDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.color.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
        ),
        title: Text(
          context.locale.confirm,
          style: context.textStyle.titleMedium.copyWith(
            color: context.color.text.primary,
          ),
        ),
        content: Text(
          context.locale.approveLeaveMessage,
          style: context.textStyle.bodyRegular.copyWith(
            color: context.color.text.secondary,
          ),
        ),
        actionsPadding: EdgeInsets.all(context.dimensions.spacing.s16),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: context.color.borderSubtle),
                    foregroundColor: context.color.text.secondary,
                  ),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    context.locale.cancel,
                    style: context.textStyle.labelLarge.copyWith(
                      color: context.color.text.secondary,
                    ),
                  ),
                ),
              ),
              Gap(context.dimensions.spacing.s8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.color.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.dimensions.radius.r6),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    context.locale.approved,
                    style: context.textStyle.labelLarge.copyWith(
                      color: context.color.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true) _onApprove();
  }

  Future<void> _showRejectDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.color.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
        ),
        title: Text(
          context.locale.confirm,
          style: context.textStyle.titleMedium.copyWith(
            color: context.color.text.primary,
          ),
        ),
        content: Text(
          context.locale.rejectLeaveMessage,
          style: context.textStyle.bodyRegular.copyWith(
            color: context.color.text.secondary,
          ),
        ),
        actionsPadding: EdgeInsets.all(context.dimensions.spacing.s16),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: context.color.borderSubtle),
                    foregroundColor: context.color.text.secondary,
                  ),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    context.locale.cancel,
                    style: context.textStyle.labelLarge.copyWith(
                      color: context.color.text.secondary,
                    ),
                  ),
                ),
              ),
              Gap(context.dimensions.spacing.s8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.color.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.dimensions.radius.r6),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    context.locale.rejection,
                    style: context.textStyle.labelLarge.copyWith(
                      color: context.color.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true) _onReject();
  }

  void _onApprove() async {
    if (_isApproving || _isRejecting) {
      return;
    }

    setState(() => _isApproving = true);
    await ref
        .read(leaveRequestsProvider.notifier)
        .approve(widget.leaveRequest.id);
    if (!mounted) return;
    _showResultSnackBar(wasApprove: true);
    setState(() => _isApproving = false);
  }

  void _onReject() async {
    if (_isApproving || _isRejecting) {
      return;
    }

    setState(() => _isRejecting = true);
    await ref
        .read(leaveRequestsProvider.notifier)
        .reject(widget.leaveRequest.id);
    if (!mounted) return;
    _showResultSnackBar(wasApprove: false);
    setState(() => _isRejecting = false);
  }

  void _showResultSnackBar({required bool wasApprove}) {
    ref.read(leaveRequestsProvider).whenOrNull(
      data: (_) => AppSnackBar.showSuccess(
        context,
        wasApprove ? context.locale.approved : context.locale.rejection,
      ),
      error: (e, _) =>
          AppSnackBar.showError(context, context.locale.somethingWentWrong),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leaveRequest = widget.leaveRequest;
    final spacing = context.dimensions.spacing;
    final textStyle = context.textStyle;
    final color = context.color;

    final applicantName = leaveRequest.applicant?.name ?? leaveRequest.leavePolicy.name;
    final dateRange = '${leaveRequest.startDate} → ${leaveRequest.endDate}';

    final (statusLabel, dotColor) = leaveRequest.statusLabelAndDotColor(context);
    final typeLabel = leaveRequest.leaveType.localizedLabel(context);

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
      child: Container(
        padding: EdgeInsets.all(spacing.s16),
        decoration: BoxDecoration(
          color: color.onPrimary,
          borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
          border: Border.all(color: color.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    applicantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color.text.primary,
                    ),
                  ),
                ),
                Gap(spacing.s8),
                StatusDotTag(label: statusLabel, dotColor: dotColor),
              ],
            ),
            Gap(spacing.s8),
            Text(
              '$typeLabel · $dateRange',
              style: textStyle.bodyMedium.copyWith(color: color.text.secondary),
            ),
            Gap(spacing.s12),
            // Show approve/reject buttons only when server confirms caller can
            // act on this specific request right now.
            if (leaveRequest.canAction) ...[
              _LeaveRequestActionButtons(
                isApproving: _isApproving,
                isRejecting: _isRejecting,
                onApprove: () => _showApproveDialog(),
                onReject: () => _showRejectDialog(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
