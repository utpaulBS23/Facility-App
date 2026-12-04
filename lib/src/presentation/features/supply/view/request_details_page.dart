import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../core/logger/log.dart';
import '../../../../domain/entities/app_permission.dart';
import '../../../../domain/entities/common/approval_step_entity.dart';
import '../../../../domain/entities/supply/delivery_entity.dart';
import '../../../../domain/entities/supply/supply_request_entity.dart';
import '../../../../domain/entities/supply/supply_request_status.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/approval_steps_timeline.dart';
import '../../../core/widgets/detail_app_bar.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/status_dot_tag.dart';
import '../extensions/supply_status_extension.dart';
import '../riverpod/supply_request_action_provider.dart';
import '../riverpod/supply_request_delivery_provider.dart';
import '../riverpod/supply_request_details_provider.dart';
import '../riverpod/supply_requests_list_provider.dart';
import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../core/widgets/item_stepper_input.dart';

part '../widgets/dispatch_action_button.dart';
part '../widgets/pending_action_buttons.dart';
part '../widgets/received_item_card.dart';
part '../widgets/received_items_list.dart';
part '../widgets/received_items_section.dart';
part '../widgets/request_confirm_button.dart';
part '../widgets/request_details_body.dart';
part '../widgets/request_details_error.dart';
part '../widgets/request_details_loading.dart';
part '../widgets/request_info_card.dart';
part '../widgets/request_user_card.dart';

class RequestDetailsPage extends ConsumerStatefulWidget {
  const RequestDetailsPage({super.key, required this.requestId});

  final int requestId;

  @override
  ConsumerState<RequestDetailsPage> createState() => _RequestDetailsPageState();
}

enum _DetailsAction { approve, reject, dispatch }

class _RequestDetailsPageState extends ConsumerState<RequestDetailsPage> {
  _DetailsAction? _lastAction;
  final Map<int, int> _editedQuantities = {};
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(supplyRequestActionProvider, _onActionStateChanged);
  }

  void _onActionStateChanged(
    AsyncValue<void>? previous,
    AsyncValue<void> next,
  ) {
    if (previous?.isLoading == true && next.hasValue && !next.hasError) {
      if (!mounted || _lastAction == null) return;

      final message = switch (_lastAction!) {
        _DetailsAction.approve => context.locale.approved,
        _DetailsAction.reject => context.locale.rejection,
        _DetailsAction.dispatch => context.locale.dispatchSuccess,
      };

      AppSnackBar.showSuccess(context, message);
      context.pop();
    } else if (next.hasError) {
      if (!mounted) return;
      AppSnackBar.showError(context, next.error!.localizedMessage(context));
    }
  }

  void _onDispatch() {
    _lastAction = _DetailsAction.dispatch;
    ref.read(supplyRequestActionProvider.notifier).dispatch(widget.requestId);
  }

  bool _isRequestDeletable() {
    final request = ref.watch(supplyRequestDetailsProvider(widget.requestId)).valueOrNull;
    if (request == null) {
      Log.info('Request is null, not deletable');
      return false;
    }
    final currentUser = ref.read(getCurrentUserUseCaseProvider).call();
    final currentUserId = currentUser?.id;
    final isCreatedByUser = request.requestedById == currentUserId;
    final isDeletableStatus = request.status == SupplyRequestStatus.pendingSupervisor ||
                              request.status == SupplyRequestStatus.pendingOperationManager;
    Log.info('Delete check - Status: ${request.status}, isDeletableStatus: $isDeletableStatus, currentUserId: $currentUserId, requestedById: ${request.requestedById}, isCreatedByUser: $isCreatedByUser');
    final canDelete = isDeletableStatus && isCreatedByUser;
    Log.info('canDelete result: $canDelete');
    return canDelete;
  }

  Future<void> _showDeleteDialog() async {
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
          context.locale.deleteSupplyMessage,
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
                    context.locale.delete,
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
    if (confirmed == true) _onDelete();
  }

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
          context.locale.approveSupplyMessage,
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
                    context.locale.approve,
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
          context.locale.rejectSupplyMessage,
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
                    context.locale.reject,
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

  void _onApprove() {
    _lastAction = _DetailsAction.approve;
    ref.read(supplyRequestActionProvider.notifier).approve(widget.requestId);
  }

  void _onReject() {
    _lastAction = _DetailsAction.reject;
    ref.read(supplyRequestActionProvider.notifier).reject(widget.requestId);
  }

  Future<void> _onDelete() async {
    final repo = ref.read(supplyRepositoryProvider);
    final session = ref.read(authenticationRepositoryProvider).currentSession;
    final partnerId = session?.activePartnerId;

    if (partnerId == null) return;

    final result = await repo.deleteSupplyRequest(
      partnerId: partnerId,
      supplyRequestId: widget.requestId,
    );

    if (!mounted) return;

    result.whenOrNull(
      success: (_) {
        ref.invalidate(supplyRequestsListProvider);
        AppSnackBar.showSuccess(context, context.locale.deleteSuccess);
        context.pop();
      },
      error: (failure) {
        AppSnackBar.showError(context, failure.localizedMessage(context));
      },
    );
  }

  void _onEvidenceReportTap(int stockItemId) {
    final request = ref
        .read(supplyRequestDetailsProvider(widget.requestId))
        .valueOrNull;
    if (request == null) return;

    final delivery = request.hasDelivery
        ? ref
              .read(supplyRequestDeliveryProvider(request.requestCode))
              .valueOrNull
        : null;

    if (delivery == null) return;

    final deliveryItem = delivery.items.firstWhere(
      (item) => item.stockItemId == stockItemId,
      orElse: () => delivery.items.first,
    );

    final itemToPass = _editedQuantities.containsKey(stockItemId)
        ? deliveryItem.copyWith(
            qtyReceived: _editedQuantities[stockItemId]!.toDouble(),
          )
        : deliveryItem;

    context.pushNamed(Routes.deliveryComplaint, extra: (delivery, itemToPass));
  }

  void _onQuantityChanged(int stockItemId, int qty) {
    setState(() => _editedQuantities[stockItemId] = qty);
  }

  void _onEditingCancelled() {
    setState(() => _editedQuantities.clear());
  }

  void _onConfirmDeliveryTap(
    SupplyRequestEntity request,
    DeliveryEntity delivery,
  ) {
    final updatedItems = delivery.items.map((item) {
      final editedQty = _editedQuantities[item.stockItemId];
      if (editedQty == null) return item;
      return item.copyWith(qtyReceived: editedQty.toDouble());
    }).toList();

    final updatedDelivery = delivery.copyWith(items: updatedItems);

    context.pushNamed(
      Routes.confirmDelivery,
      extra: (request, updatedDelivery),
    );
  }

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(Routes.supplyRequests);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestAsync = ref.watch(
      supplyRequestDetailsProvider(widget.requestId),
    );

    return switch (requestAsync) {
      AsyncData(value: final request) => _RequestDetailsBody(
        request: request,
        lastAction: _lastAction,
        isEditing: _isEditing,
        onEditToggled: (editing) => setState(() => _isEditing = editing),
        editedQuantities: _editedQuantities,
        onQuantityChanged: _onQuantityChanged,
        onEditingCancelled: _onEditingCancelled,
        onEvidenceReportTap: _onEvidenceReportTap,
        onConfirmDeliveryTap: _onConfirmDeliveryTap,
        onApprove: () => _showApproveDialog(),
        onReject: () => _showRejectDialog(),
        onDelete: () => _showDeleteDialog(),
        canDelete: _isRequestDeletable(),
        onDispatch: _onDispatch,
        onBack: () => _onBack(context),
      ),
      AsyncError(:final error) => _RequestDetailsError(
        error: error,
        onRetry: () =>
            ref.invalidate(supplyRequestDetailsProvider(widget.requestId)),
        onBack: () => _onBack(context),
      ),
      _ => _RequestDetailsLoading(onBack: () => _onBack(context)),
    };
  }
}
