part of '../view/request_details_page.dart';

class _RequestDetailsBody extends ConsumerWidget {
  const _RequestDetailsBody({
    required this.request,
    required this.lastAction,
    required this.isEditing,
    required this.onEditToggled,
    required this.editedQuantities,
    required this.onQuantityChanged,
    required this.onEditingCancelled,
    required this.onEvidenceReportTap,
    required this.onConfirmDeliveryTap,
    required this.onApprove,
    required this.onReject,
    required this.onDelete,
    required this.canDelete,
    required this.onDispatch,
    required this.onBack,
  });

  final SupplyRequestEntity request;
  final _DetailsAction? lastAction;
  final bool isEditing;
  final ValueChanged<bool> onEditToggled;

  final Map<int, int> editedQuantities;
  final void Function(int stockItemId, int qty) onQuantityChanged;
  final VoidCallback onEditingCancelled;
  final void Function(int stockItemId) onEvidenceReportTap;
  final void Function(SupplyRequestEntity request, DeliveryEntity delivery)
  onConfirmDeliveryTap;
  final VoidCallback onDelete;
  final bool canDelete;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onDispatch;
  final VoidCallback onBack;

  String _formatDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormatter.timestamp(parsed.toLocal());
  }

  String _capitalizeRole(String role) {
    if (role.isEmpty) return role;
    return '${role[0].toUpperCase()}${role.substring(1)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final deliveryAsync = request.hasDelivery
        ? ref.watch(supplyRequestDeliveryProvider(request.requestCode))
        : const AsyncValue<DeliveryEntity?>.data(null);
    final delivery = deliveryAsync.valueOrNull;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: DetailAppBar(
        title: context.locale.requestDetailsTitle,
        onBack: onBack,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          spacing.s16,
          spacing.s8,
          spacing.s16,
          request.hasBottomActionBar ? spacing.s180 : spacing.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RequestInfoCard(
              label: context.locale.facility,
              title: request.localizedFacilityName(context.languageCode),
            ),
            Gap(spacing.s8),
            _RequestUserCard(
              headerLabel: context.locale.requestedByLabel,
              userName: request.localizedRequestedByName(context.languageCode),
              userRole: _capitalizeRole(request.initiatedByRole),
              timestampLabel: context.locale.submittedOn(
                _formatDate(request.createdAt),
              ),
            ),
            Gap(spacing.s8),
            ApprovalStepsTimeline(
              steps: request.approvalSteps,
              trailing: [
                if (request.hasDelivery)
                  ApprovalTimelineExtraItem(
                    title: context.locale.deliveryStage,
                    subtitle: request.isDelivered
                        ? context.locale.delivered
                        : context.locale.inDelivery,
                    color: request.isDelivered
                        ? context.color.success
                        : context.color.warning,
                  ),
              ],
            ),
            Gap(spacing.s12),
            _ReceivedItemsSection(
              request: request,
              isEditing: isEditing,
              onEditToggled: onEditToggled,
              editedQuantities: editedQuantities,
              onQuantityChanged: onQuantityChanged,
              onEditingCancelled: onEditingCancelled,
              onEvidenceReportTap: onEvidenceReportTap,
            ),
            if (request.isDelivered && delivery != null) ...[
              Gap(spacing.s12),
              _RequestUserCard(
                headerLabel: context.locale.receivedBy,
                userName: delivery.localizedReceivedByName(context.languageCode),
                userRole: '',
                timestampLabel: context.locale.receivedOn(
                  _formatDate(delivery.confirmedAt),
                ),
              ),
            ],
            Gap(spacing.s12),
            RequestInfoCard(
              label: context.locale.notes,
              title: request.notes.isNotEmpty
                  ? request.notes
                  : context.locale.noNotesProvided,
            ),
          ],
        ),
      ),
      bottomNavigationBar: switch (request.status) {
        SupplyRequestStatus.pendingSupervisor ||
        SupplyRequestStatus.pendingOperationManager =>
          (request.canAction || canDelete)
              ? _PendingActionButtons(
                  isApproveAction: lastAction == _DetailsAction.approve,
                  onReject: onReject,
                  onApprove: onApprove,
                  onDelete: onDelete,
                  canDelete: canDelete,
                  canApproveReject: request.canAction,
                )
              : null,
        SupplyRequestStatus.operationManagerApproved => _DispatchActionButton(
          onDispatch: onDispatch,
        ),
        SupplyRequestStatus.inDelivery => _RequestConfirmButton(
          delivery: delivery,
          isEnabled: !isEditing,
          onConfirmTap: () {
            if (delivery != null) {
              onConfirmDeliveryTap(request, delivery);
            }
          },
        ),
        _ => null,
      },
    );
  }
}
