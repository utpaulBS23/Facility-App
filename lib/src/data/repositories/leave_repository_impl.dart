import '../../core/base/base.dart';
import '../../domain/entities/common/paginated_list_entity.dart';
import '../../domain/entities/leave/create_leave_request_entity.dart';
import '../../domain/entities/leave/leave_attendant_entity.dart';
import '../../domain/entities/leave/leave_balance_entity.dart';
import '../../domain/entities/leave/leave_request_entity.dart';
import '../../domain/entities/leave/leave_filter.dart';
import '../../domain/entities/leave/leave_summary_entity.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../domain/repositories/partner_staff_repository.dart';
import '../extension/leave_mapper.dart';
import '../models/leave/leave_models.dart';
import '../services/network/rest_client.dart';

final class LeaveRepositoryImpl extends LeaveRepository {
  LeaveRepositoryImpl(this.remote, this.partnerStaffRepository);

  final RestClient remote;
  final PartnerStaffRepository partnerStaffRepository;

  @override
  Future<Result<List<LeaveBalanceEntity>, Failure>> getLeaveBalances(
    int partnerId, {
    int? year,
    int? leavePolicyId,
    int? attendantId,
  }) {
    return asyncGuard(() async {
      final response = await remote.getLeaveBalances(
        partnerId: partnerId,
        year: year,
        leavePolicyId: leavePolicyId,
        attendantId: attendantId,
      );
      final responseModel = LeaveBalanceListResponseModel.fromJson(
        response.data,
      );

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<LeaveRequestEntity, Failure>> requestLeave(
    int partnerId,
    CreateLeaveRequestEntity params,
  ) {
    return asyncGuard(() async {
      final response = await remote.requestLeave(
        partnerId: partnerId,
        body: params.toModel().toJson(),
      );
      final responseModel = LeaveRequestResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<List<LeaveRequestEntity>, Failure>> getMyLeaves(
    int partnerId, {
    LeaveFilter? filter,
  }) {
    return asyncGuard(() async {
      final response = await remote.getMyLeaves(
        partnerId: partnerId,
        status: filter?.status,
      );
      final responseModel = LeaveRequestListResponseModel.fromJson(
        response.data,
      );

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<LeaveRequestEntity, Failure>> getLeaveRequestDetails(
    int partnerId,
    int leaveRequestId,
  ) {
    return asyncGuard(() async {
      final response = await remote.getLeaveRequestDetails(
        partnerId: partnerId,
        leaveRequestId: leaveRequestId,
      );
      final responseModel = LeaveRequestResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<LeaveRequestEntity, Failure>> cancelLeave(
    int partnerId,
    int leaveRequestId,
  ) {
    return asyncGuard(() async {
      final response = await remote.cancelLeave(
        partnerId: partnerId,
        leaveRequestId: leaveRequestId,
      );
      final responseModel = LeaveRequestResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<List<LeaveAttendantEntity>, Failure>> getLeaveAttendants(
    int partnerId,
  ) {
    return asyncGuard(() async {
      final result = await partnerStaffRepository.getPartnerUsers(
        partnerId: partnerId,
        role: 'attendant',
      );

      return switch (result) {
        Success(:final data) => (data ?? [])
            .map((staff) => LeaveAttendantEntity(
                  id: staff.id,
                  uid: staff.uid ?? '',
                  name: staff.name,
                  facilityId: 0,
                  facilityName: '',
                ))
            .toList(),
        Error(:final error) => throw error,
        _ => throw Exception('Failed to load leave attendants'),
      };
    });
  }

  @override
  Future<Result<PaginatedListEntity<LeaveRequestEntity>, Failure>>
  getLeaveRequests(
    int partnerId, {
    LeaveFilter? filter,
    int? page,
    int? perPage,
  }) {
    return asyncGuard(() async {
      final response = await remote.getLeaveRequests(
        partnerId: partnerId,
        status: filter?.status,
        waitingFor: filter?.waitingFor,
        page: page,
        perPage: perPage,
      );
      final responseModel = LeaveRequestListResponseModel.fromJson(
        response.data,
      );

      return responseModel.toPaginatedEntity();
    });
  }

  @override
  Future<Result<LeaveSummaryEntity, Failure>> getLeaveApprovalsSummary(
    int partnerId, {
    int? facilityId,
  }) {
    return asyncGuard(() async {
      final response = await remote.getLeaveApprovalsSummary(
        partnerId: partnerId,
        facilityId: facilityId,
      );
      final responseModel = LeaveSummaryResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<LeaveRequestEntity, Failure>> approveLeave(
    int partnerId,
    int leaveRequestId,
  ) {
    return asyncGuard(() async {
      final response = await remote.approveLeave(
        partnerId: partnerId,
        leaveRequestId: leaveRequestId,
      );
      final responseModel = LeaveRequestResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }

  @override
  Future<Result<LeaveRequestEntity, Failure>> rejectLeave(
    int partnerId,
    int leaveRequestId, {
    String? reason,
  }) {
    return asyncGuard(() async {
      final response = await remote.rejectLeave(
        partnerId: partnerId,
        leaveRequestId: leaveRequestId,
        body: reason != null && reason.isNotEmpty
            ? {'rejection_reason': reason}
            : const <String, dynamic>{},
      );
      final responseModel = LeaveRequestResponseModel.fromJson(response.data);

      return responseModel.toEntity();
    });
  }
}
