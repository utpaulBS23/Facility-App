import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../models/notification/device_token_model.dart';
import '../../models/notification/notification_preference_change_model.dart';
import 'endpoints.dart';

part 'rest_client.g.dart';

@RestApi(baseUrl: Endpoints.base)
abstract class RestClient {
  factory RestClient(Dio dio, {String? baseUrl, ParseErrorLogger errorLogger}) =
      _RestClient;

  @POST(Endpoints.login)
  Future<HttpResponse> login(@Body() Map<String, dynamic> request);

  @POST('/auth/forgot-password/send-otp')
  Future<HttpResponse> sendForgotPasswordOtp(@Body() Map<String, dynamic> body);

  @POST('/auth/forgot-password/verify-otp')
  Future<HttpResponse> verifyForgotPasswordOtp(@Body() Map<String, dynamic> body);

  @POST('/auth/forgot-password/reset')
  Future<HttpResponse> resetForgotPassword(@Body() Map<String, dynamic> body);

  @DELETE(Endpoints.logout)
  Future<HttpResponse> logout();

  @GET(Endpoints.versionCheck)
  Future<HttpResponse> checkVersion({
    @Query('device_id') required String deviceId,
    @Query('device_model') String? deviceModel,
    @Query('os_version') String? osVersion,
    @Query('current_version_code') required int currentVersionCode,
    @Query('installed_abi') String? installedAbi,
    @Query('supported_abis') String? supportedAbis,
  });

  @GET(Endpoints.menuConfiguration)
  Future<HttpResponse> getMenuConfiguration({
    @Header('If-None-Match') String? ifNoneMatch,
  });

  @PATCH(Endpoints.updateAction)
  Future<HttpResponse> reportUpdateAction({
    @Body() required Map<String, dynamic> request,
  });

  @POST(Endpoints.checkIn)
  Future<HttpResponse> checkIn(
    @Path('partnerId') int partnerId,
    @Body() FormData formData,
  );

  @POST(Endpoints.checkOut)
  Future<HttpResponse> checkOut(
    @Path('partnerId') int partnerId,
    @Body() FormData formData,
  );

  @GET(Endpoints.shiftSlots)
  Future<HttpResponse> getShiftSlots({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('date') required String date,
  });

  @GET(Endpoints.shiftGlobalConfig)
  Future<HttpResponse> getShiftGlobalConfig();

  @GET(Endpoints.myShifts)
  Future<HttpResponse> getMyShifts({
    @Path('partnerId') required int partnerId,
    @Query('date') required String date,
  });

  @GET(Endpoints.supervisorShifts)
  Future<HttpResponse> getSupervisorShifts({
    @Path('partnerId') required int partnerId,
    @Query('date') required String date,
  });

  @GET(Endpoints.partnerUsers)
  Future<HttpResponse> getPartnerUsers({
    @Path('partnerId') required int partnerId,
    @Query('role') String? role,
    @Query('facility_id') int? facilityId,
    @Query('name') String? name,
  });

  @POST(Endpoints.assignShiftSlot)
  Future<HttpResponse> assignShiftSlot({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
    @Body() required Map<String, dynamic> request,
  });

  @DELETE(Endpoints.unassignShiftSlot)
  Future<HttpResponse> unassignShiftSlot({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
    @Path('assignmentId') required int assignmentId,
  });

  // WHY no body: the backend takes no request payload on this action — the
  // promoted attendant is implied entirely by which assignment id is PATCHed.
  @PATCH(Endpoints.makeSlotLead)
  Future<HttpResponse> makeSlotLead({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
    @Path('assignmentId') required int assignmentId,
  });

  @POST(Endpoints.createRoster)
  Future<HttpResponse> createRoster({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Body() required Map<String, dynamic> request,
  });

  @GET(Endpoints.getRosters)
  Future<HttpResponse> getRosters({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Query('page') int? page,
  });

  @POST(Endpoints.publishRoster)
  Future<HttpResponse> publishRoster({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
  });

  @POST(Endpoints.createShift)
  Future<HttpResponse> createShift({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
    @Body() required Map<String, dynamic> request,
  });

  @GET(Endpoints.getRosterShifts)
  Future<HttpResponse> getRosterShifts({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
    @Path('rosterId') required int rosterId,
  });

  @GET(Endpoints.shiftTemplates)
  Future<HttpResponse> getShiftTemplates({
    @Path('partnerId') required int partnerId,
  });

  @POST(Endpoints.manualAttendance)
  Future<HttpResponse> submitManualAttendance({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> request,
  });

  @GET(Endpoints.manualAttendanceRefresh)
  Future<HttpResponse> refreshAttendance({
    @Path('partnerId') required int partnerId,
    @Query('shift_id') required int shiftId,
  });

  @DELETE(Endpoints.manualAttendanceWithdraw)
  Future<HttpResponse> withdrawAttendance({
    @Path('partnerId') required int partnerId,
    @Path('attendanceId') required int attendanceId,
  });

  @GET(Endpoints.monthlyAttendanceOverview)
  Future<HttpResponse> getMonthlyAttendanceOverview({
    @Path('partnerId') required int partnerId,
    @Query('month') required String month,
    @Query('facility_id') int? facilityId,
    @Query('user_id') int? userId,
    @Query('from_day') String? fromDay,
    @Query('to_day') String? toDay,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.myAttendance)
  Future<HttpResponse> getMyAttendance({
    @Path('partnerId') required int partnerId,
    @Query('from_day') required String fromDay,
    @Query('to_day') required String toDay,
    @Query('facility_id') int? facilityId,
    @Query('user_id') int? userId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.supervisorAttendanceDetails)
  Future<HttpResponse> getSupervisorAttendanceDetails({
    @Path('partnerId') required int partnerId,
    @Path('userId') required int userId,
    @Path('date') required String date,
  });

  @POST(Endpoints.approveAttendance)
  Future<HttpResponse> approveAttendance({
    @Path('partnerId') required int partnerId,
    @Path('attendanceId') required int attendanceId,
  });

  @POST(Endpoints.rejectAttendance)
  Future<HttpResponse> rejectAttendance({
    @Path('partnerId') required int partnerId,
    @Path('attendanceId') required int attendanceId,
  });

  // Visits — BHUM-259
  @GET(Endpoints.myVisits)
  Future<HttpResponse> getMyVisits({
    @Path('partnerId') required int partnerId,
    @Query('date') String? date,
    @Query('status') String? status,
    @Query('facility_id') int? facilityId,
    @Query('assigned_to') int? assignedTo,
    @Query('unclaimed') int? unclaimed,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.visitDetail)
  Future<HttpResponse> getVisitDetail({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
  });

  @POST(Endpoints.visitCheckIn)
  Future<HttpResponse> checkInVisit({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
    @Body() required Map<String, dynamic> request,
  });

  @GET(Endpoints.visitChecklist)
  Future<HttpResponse> getChecklist({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
  });

  @POST(Endpoints.visitSubmit)
  Future<HttpResponse> submitVisit({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
  });

  @POST(Endpoints.visitChecklistItemResponse)
  Future<HttpResponse> saveChecklistItemResponse({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
    @Path('itemId') required int itemId,
    @Body() required FormData formData,
  });

  @POST(Endpoints.reportIssue)
  Future<HttpResponse> reportIssue({
    @Path('partnerId') required int partnerId,
    @Path('visitId') required int visitId,
    @Body() required FormData request,
  });

  @POST(Endpoints.locationPingSync)
  Future<HttpResponse> syncLocationPings({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> request,
  });

  @POST(Endpoints.travelRouteCheckIn)
  Future<HttpResponse> travelRouteCheckIn({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> request,
  });

  @GET(Endpoints.issues)
  Future<HttpResponse> getIssues({
    @Path('partnerId') required int partnerId,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('facility_id') int? facilityId,
    @Query('assigned_to') int? assignedTo,
    @Query('per_page') int? perPage,
    @Query('page') int? page,
  });

  @GET(Endpoints.globalIssues)
  Future<HttpResponse> getGlobalIssues({
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('facility_id') int? facilityId,
    @Query('assigned_to') int? assignedTo,
    @Query('per_page') int? perPage,
    @Query('page') int? page,
  });

  @GET(Endpoints.issueDetail)
  Future<HttpResponse> getIssueDetail({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
  });

  @GET(Endpoints.issueDetailGlobal)
  Future<HttpResponse> getIssueDetailGlobal({
    @Path('issueId') required int issueId,
  });

  @GET(Endpoints.problemCategories)
  Future<HttpResponse> getProblemCategories({
    @Path('partnerId') required int partnerId,
    @Query('category') String category = 'issueProblemCategory',
  });

  @POST(Endpoints.startIssue)
  Future<HttpResponse> startIssue({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
  });

  @POST(Endpoints.completeIssue)
  Future<HttpResponse> completeIssue({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
  });

  @POST(Endpoints.reopenIssue)
  Future<HttpResponse> reopenIssue({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
    @Body() FormData? formData,
  });

  @POST(Endpoints.reopenIssueGlobal)
  Future<HttpResponse> reopenIssueGlobal({
    @Path('issueId') required int issueId,
    @Body() FormData? formData,
  });

  @POST(Endpoints.startIssueGlobal)
  Future<HttpResponse> startIssueGlobal({
    @Path('issueId') required int issueId,
  });

  @POST(Endpoints.completeIssueGlobal)
  Future<HttpResponse> completeIssueGlobal({
    @Path('issueId') required int issueId,
  });

  @POST(Endpoints.taskMedia)
  Future<HttpResponse> uploadTaskMedia({
    @Path('partnerId') required int partnerId,
    @Path('taskId') required int taskId,
    @Body() required FormData formData,
  });

  @POST(Endpoints.taskMediaGlobal)
  Future<HttpResponse> uploadTaskMediaGlobal({
    @Path('taskId') required int taskId,
    @Body() required FormData formData,
  });

  @PATCH(Endpoints.issueDetail)
  Future<HttpResponse> updateIssue({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
    @Body() required Map<String, dynamic> body,
  });

  @POST(Endpoints.issueDetail)
  Future<HttpResponse> updateIssueWithPhoto({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
    @Body() required FormData formData,
  });

  @PATCH(Endpoints.issueDetail)
  Future<HttpResponse> updateIssueAssignment({
    @Path('partnerId') required int partnerId,
    @Path('issueId') required int issueId,
    @Body() required Map<String, dynamic> body,
  });

  @GET(Endpoints.approvalConfigs)
  Future<HttpResponse> getApprovalConfigs({
    @Query('module') required String module,
  });

  /// Leave Management
  @GET(Endpoints.leavePolicies)
  Future<HttpResponse> getLeavePolicies({
    @Path('partnerId') required int partnerId,
  });

  @GET(Endpoints.leaveBalances)
  Future<HttpResponse> getLeaveBalances({
    @Path('partnerId') required int partnerId,
    @Query('year') int? year,
    @Query('leave_policy_id') int? leavePolicyId,
    @Query('attendant_id') int? attendantId,
  });

  @POST(Endpoints.requestLeave)
  Future<HttpResponse> requestLeave({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> body,
  });

  @POST(Endpoints.travelExpenses)
  Future<HttpResponse> createTravelExpense({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> body,
  });

  @GET(Endpoints.travelExpenses)
  Future<HttpResponse> getTravelExpenses({
    @Path('partnerId') required int partnerId,
    @Query('status') String? status,
    @Query('facility_id') int? facilityId,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.travelExpenseDetail)
  Future<HttpResponse> getTravelExpenseDetail({
    @Path('partnerId') required int partnerId,
    @Path('travelExpenseId') required int travelExpenseId,
  });

  @PATCH(Endpoints.approveTravelExpense)
  Future<HttpResponse> approveTravelExpense({
    @Path('partnerId') required int partnerId,
    @Path('travelExpenseId') required int travelExpenseId,
    @Body() Map<String, dynamic> body = const {},
  });

  @PATCH(Endpoints.rejectTravelExpense)
  Future<HttpResponse> rejectTravelExpense({
    @Path('partnerId') required int partnerId,
    @Path('travelExpenseId') required int travelExpenseId,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE(Endpoints.travelExpenseDetail)
  Future<HttpResponse> deleteTravelExpense({
    @Path('partnerId') required int partnerId,
    @Path('travelExpenseId') required int travelExpenseId,
  });

  @GET(Endpoints.masterDataItems)
  Future<HttpResponse> getMasterDataItems({
    @Path('partnerId') required int partnerId,
    @Query('category') required String category,
    @Query('per_page') int? perPage,
    @Query('include_inactive') bool? includeInactive,
  });

  @GET(Endpoints.additionalIncomes)
  Future<HttpResponse> getAdditionalIncomes({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('status') String? status,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @POST(Endpoints.additionalIncomes)
  Future<HttpResponse> createAdditionalIncome({
    @Path('partnerId') required int partnerId,
    @Body() required FormData formData,
  });

  @GET(Endpoints.productCatalogDropdown)
  Future<HttpResponse> getProductCatalogDropdown({
    @Path('partnerId') required int partnerId,
  });

  @GET(Endpoints.facilityProducts)
  Future<HttpResponse> getFacilityProducts({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required int facilityId,
    @Query('per_page') int? perPage,
  });

  @POST(Endpoints.productSaleEntries)
  Future<HttpResponse> createProductSaleEntry({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> body,
  });

  @GET(Endpoints.productSaleEntries)
  Future<HttpResponse> getProductSaleEntries({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('month') String? month,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.myLeaves)
  Future<HttpResponse> getMyLeaves({
    @Path('partnerId') required int partnerId,
    @Query('status') String? status,
  });

  @GET(Endpoints.leaveRequestDetails)
  Future<HttpResponse> getLeaveRequestDetails({
    @Path('partnerId') required int partnerId,
    @Path('leaveRequestId') required int leaveRequestId,
  });

  @POST(Endpoints.cancelLeave)
  Future<HttpResponse> cancelLeave({
    @Path('partnerId') required int partnerId,
    @Path('leaveRequestId') required int leaveRequestId,
  });

  @GET(Endpoints.leaveAttendants)
  Future<HttpResponse> getLeaveAttendants({
    @Path('partnerId') required int partnerId,
  });

  @GET(Endpoints.leaveRequests)
  Future<HttpResponse> getLeaveRequests({
    @Path('partnerId') required int partnerId,
    @Query('status') String? status,
    @Query('waiting_for') String? waitingFor,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.leaveApprovalsSummary)
  Future<HttpResponse> getLeaveApprovalsSummary({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
  });

  @POST(Endpoints.approveLeave)
  Future<HttpResponse> approveLeave({
    @Path('partnerId') required int partnerId,
    @Path('leaveRequestId') required int leaveRequestId,
  });

  @POST(Endpoints.rejectLeave)
  Future<HttpResponse> rejectLeave({
    @Path('partnerId') required int partnerId,
    @Path('leaveRequestId') required int leaveRequestId,
    @Body() required Map<String, dynamic> body,
  });

  /// Supply & Stock Management
  @GET(Endpoints.itemCatalog)
  Future<HttpResponse> getItemCatalog({
    @Path('partnerId') required int partnerId,
    @Query('search') String? search,
    @Query('category') String? category,
    @Query('is_active') bool? isActive,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.trainingSessions)
  Future<HttpResponse> getTrainingSessions({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.trainingSessionDetails)
  Future<HttpResponse> getTrainingSessionDetails({
    @Path('partnerId') required int partnerId,
    @Path('trainingSessionId') required int trainingSessionId,
  });

  @PATCH(Endpoints.trainingParticipant)
  Future<HttpResponse> markTrainingAttendance({
    @Path('partnerId') required int partnerId,
    @Path('trainingSessionId') required int trainingSessionId,
    @Path('participantId') required int participantId,
    @Body() required Map<String, dynamic> body,
  });

  @GET(Endpoints.facilities)
  Future<HttpResponse> getFacilities({
    @Path('partnerId') required int partnerId,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilitiesGlobal)
  Future<HttpResponse> getFacilitiesGlobal({
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilityDetails)
  Future<HttpResponse> getFacilityDetails({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
  });

  @GET(Endpoints.facilityMap)
  Future<HttpResponse> getFacilityMap({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
  });

  @GET(Endpoints.livePositions)
  Future<HttpResponse> getLivePositions({
    @Path('partnerId') required int partnerId,
    @Query('per_page') int? perPage,
    @Query('page') int? page,
  });

  @GET(Endpoints.dashboard)
  Future<HttpResponse> getDashboard({@Query('month') String? month});

  @GET(Endpoints.userRoutes)
  Future<HttpResponse> getUserRoutes({
    @Path('partnerId') required int partnerId,
    @Query('user_id') required int userId,
    @Query('date') required String date,
    @Query('task_id') int? taskId,
  });

  @GET(Endpoints.cashCollections)
  Future<HttpResponse> getCashCollections({
    @Path('partnerId') required int partnerId,
    @Query('month') String? month,
    @Query('facility_id') int? facilityId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @POST(Endpoints.cashCollections)
  Future<HttpResponse> createCashCollection({
    @Path('partnerId') required int partnerId,
    @Body() required FormData formData,
  });

  @GET(Endpoints.facilityServices)
  Future<HttpResponse> getFacilityServices({
    @Path('partnerId') required int partnerId,
    @Path('facilityId') required int facilityId,
  });

  @GET(Endpoints.facilityAccesses)
  Future<HttpResponse> getFacilityAccesses({
    @Path('partnerId') required int partnerId,
    @Query('month') required String month,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilityNodeGates)
  Future<HttpResponse> getFacilityNodeGates({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required String facilityId,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.centerCollections)
  Future<HttpResponse> getCenterCollections({
    @Path('partnerId') required int partnerId,
    @Query('month') required String month,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.transactions)
  Future<HttpResponse> getTransactions({
    @Path('partnerId') required int partnerId,
    @Query('type') String? type,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilityWiseReport)
  Future<HttpResponse> getFacilityWiseReport({
    @Path('partnerId') required int partnerId,
    @Query('month') required String month,
    @Query('facility_id') int? facilityId,
    @Query('group_id') int? groupId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilityWiseTargets)
  Future<HttpResponse> getFacilityWiseTargets({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required int facilityId,
    @Query('year_month') required String yearMonth,
  });

  @GET(Endpoints.supplyRequests)
  Future<HttpResponse> getSupplyRequests({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('status') String? status,
    @Query('waiting_for') String? waitingFor,
    @Query('urgency') String? urgency,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.supplyRequestSummary)
  Future<HttpResponse> getSupplyRequestSummary({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
  });

  @GET(Endpoints.supplyRequestDetails)
  Future<HttpResponse> getSupplyRequestDetails({
    @Path('partnerId') required int partnerId,
    @Path('supplyRequestId') required int supplyRequestId,
  });

  @GET(Endpoints.incentiveFineReport)
  Future<HttpResponse> getIncentiveFineReport({
    @Path('partnerId') required int partnerId,
    @Query('supervisor_id') required int supervisorId,
    @Query('reference_month') required String referenceMonth,
    @Query('period_type') String? periodType,
  });

  @POST(Endpoints.supplyRequests)
  Future<HttpResponse> createSupplyRequest({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> body,
  });

  @GET(Endpoints.facilityExpenses)
  Future<HttpResponse> getFacilityExpenses({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @POST(Endpoints.facilityExpenses)
  Future<HttpResponse> createFacilityExpense({
    @Path('partnerId') required int partnerId,
    @Body() required Map<String, dynamic> body,
  });

  @DELETE(Endpoints.facilityExpenseDetails)
  Future<HttpResponse> deleteFacilityExpense({
    @Path('partnerId') required int partnerId,
    @Path('facilityExpenseId') required int facilityExpenseId,
  });

  @POST(Endpoints.approveSupplyRequest)
  Future<HttpResponse> approveSupplyRequest({
    @Path('partnerId') required int partnerId,
    @Path('supplyRequestId') required int supplyRequestId,
    @Body() Map<String, dynamic> body = const {},
  });

  @POST(Endpoints.rejectSupplyRequest)
  Future<HttpResponse> rejectSupplyRequest({
    @Path('partnerId') required int partnerId,
    @Path('supplyRequestId') required int supplyRequestId,
    @Body() Map<String, dynamic> body = const {},
  });

  @DELETE(Endpoints.deleteSupplyRequest)
  Future<HttpResponse> deleteSupplyRequest({
    @Path('partnerId') required int partnerId,
    @Path('supplyRequestId') required int supplyRequestId,
  });

  @POST(Endpoints.dispatchSupplyRequest)
  Future<HttpResponse> dispatchSupplyRequest({
    @Path('partnerId') required int partnerId,
    @Path('supplyRequestId') required int supplyRequestId,
    @Body() Map<String, dynamic> body = const {},
  });

  @GET(Endpoints.deliveries)
  Future<HttpResponse> getDeliveries({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.deliveryDetails)
  Future<HttpResponse> getDeliveryDetails({
    @Path('partnerId') required int partnerId,
    @Path('deliveryId') required int deliveryId,
  });

  @POST(Endpoints.confirmDelivery)
  Future<HttpResponse> confirmDelivery({
    @Path('partnerId') required int partnerId,
    @Path('deliveryId') required int deliveryId,
    @Body() required FormData formData,
  });

  @GET(Endpoints.deliveryComplaints)
  Future<HttpResponse> getDeliveryComplaints({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('status') String? status,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.deliveryComplaintDetails)
  Future<HttpResponse> getDeliveryComplaintDetails({
    @Path('partnerId') required int partnerId,
    @Path('deliveryComplaintId') required int deliveryComplaintId,
  });

  @POST(Endpoints.fileDeliveryComplaint)
  Future<HttpResponse> fileDeliveryComplaint({
    @Path('partnerId') required int partnerId,
    @Path('deliveryId') required int deliveryId,
    @Body() required FormData formData,
  });

  @POST(Endpoints.approveDeliveryComplaint)
  Future<HttpResponse> approveDeliveryComplaint({
    @Path('partnerId') required int partnerId,
    @Path('deliveryComplaintId') required int deliveryComplaintId,
    @Body() Map<String, dynamic> body = const {},
  });

  @POST(Endpoints.rejectDeliveryComplaint)
  Future<HttpResponse> rejectDeliveryComplaint({
    @Path('partnerId') required int partnerId,
    @Path('deliveryComplaintId') required int deliveryComplaintId,
    @Body() Map<String, dynamic> body = const {},
  });

  @GET(Endpoints.stockAllocations)
  Future<HttpResponse> getStockAllocations({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('search') String? search,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.stockAllocationDetails)
  Future<HttpResponse> getStockAllocationDetails({
    @Path('partnerId') required int partnerId,
    @Path('stockAllocationId') required int stockAllocationId,
  });

  @POST(Endpoints.submitShiftStockCount)
  Future<HttpResponse> submitShiftStockCount({
    @Path('partnerId') required int partnerId,
    @Path('shiftAssignmentId') required int shiftAssignmentId,
    @Body() required FormData formData,
  });

  @GET(Endpoints.shiftStockCounts)
  Future<HttpResponse> getShiftStockCounts({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('shift_assignment_id') int? shiftAssignmentId,
    @Query('stock_item_id') int? stockItemId,
    @Query('from') String? from,
    @Query('to') String? to,
  });

  @GET(Endpoints.facilityStockBalance)
  Future<HttpResponse> getFacilityStockBalance({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('stock_item_id') int? stockItemId,
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.facilityStockBalanceHistory)
  Future<HttpResponse> getFacilityStockHistory({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required int facilityId,
    @Query('stock_item_id') required int stockItemId,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  /// Daily Stock
  @GET(Endpoints.stockDayFacilities)
  Future<HttpResponse> getStockDayFacilities({
    @Path('partnerId') required int partnerId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.stockDays)
  Future<HttpResponse> getStockDays({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required int facilityId,
    @Query('status') String? status,
    @Query('from') String? from,
    @Query('to') String? to,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @GET(Endpoints.stockDayDetails)
  Future<HttpResponse> getStockDayDetails({
    @Path('partnerId') required int partnerId,
    @Path('date') required String date,
    @Query('facility_id') required int facilityId,
  });

  @PUT(Endpoints.stockDayDetails)
  Future<HttpResponse> saveStockDay({
    @Path('partnerId') required int partnerId,
    @Path('date') required String date,
    @Body() required Map<String, dynamic> body,
  });

  @POST(Endpoints.lockStockDay)
  Future<HttpResponse> lockStockDay({
    @Path('partnerId') required int partnerId,
    @Path('date') required String date,
    @Body() required Map<String, dynamic> body,
  });

  /// Task Occurrences
  @GET(Endpoints.taskOccurrences)
  Future<HttpResponse> getTaskOccurrences({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') required int facilityId,
    @Query('date') String? date,
  });

  @PATCH(Endpoints.taskOccurrenceReassign)
  Future<HttpResponse> reassignTaskOccurrence({
    @Path('partnerId') required int partnerId,
    @Path('taskOccurrenceId') required int taskOccurrenceId,
    @Body() required Map<String, dynamic> request,
  });

  @POST(Endpoints.taskOccurrenceChecklistItemResponse)
  Future<HttpResponse> answerTaskOccurrenceChecklistItem({
    @Path('partnerId') required int partnerId,
    @Path('taskOccurrenceId') required int taskOccurrenceId,
    @Path('itemId') required int itemId,
    @Body() required FormData formData,
  });

  @PATCH(Endpoints.taskOccurrenceSubmit)
  Future<HttpResponse> submitTaskOccurrence({
    @Path('partnerId') required int partnerId,
    @Path('taskOccurrenceId') required int taskOccurrenceId,
    @Body() Map<String, dynamic> request = const {},
  });

  @GET(Endpoints.stockAveraging)
  Future<HttpResponse> getStockAveraging({
    @Path('partnerId') required int partnerId,
    @Query('facility_id') int? facilityId,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @PATCH(Endpoints.updateStockTarget)
  Future<HttpResponse> updateStockTarget({
    @Path('partnerId') required int partnerId,
    @Path('targetId') required int targetId,
    @Body() required Map<String, dynamic> body,
  });

  /// Profile
  @GET(Endpoints.profile)
  Future<HttpResponse> getProfile();

  @PATCH(Endpoints.profile)
  Future<HttpResponse> updateProfile({
    @Body() required Map<String, dynamic> body,
  });

  /// WHY POST: PHP does not parse a multipart body on a real PATCH, so the
  /// form carries `_method=PATCH` (see UpdateProfile in profile-update-api.md).
  @POST(Endpoints.profile)
  Future<HttpResponse> updateProfileWithImage({
    @Body() required FormData formData,
  });

  /// Notifications
  @GET(Endpoints.notifications)
  Future<HttpResponse> getNotifications({
    @Query('filter') String? filter,
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  @POST(Endpoints.notificationRead)
  Future<HttpResponse> markNotificationRead({
    @Path('id') required int id,
  });

  @POST(Endpoints.notificationsReadAll)
  Future<HttpResponse> markAllNotificationsRead();

  @GET(Endpoints.notificationPreferences)
  Future<HttpResponse> getNotificationPreferences();

  @PUT(Endpoints.notificationPreferences)
  Future<HttpResponse> updateNotificationPreferences({
    @Body() required List<NotificationPreferenceChangeModel> changes,
  });

  @POST(Endpoints.deviceTokens)
  Future<HttpResponse> registerDeviceToken({
    @Body() required DeviceTokenRequestModel body,
  });

  @POST(Endpoints.deviceTokenTopicsSync)
  Future<HttpResponse> syncDeviceTokenTopics({
    @Path('id') required int id,
    @Body() Map<String, dynamic> body = const {},
  });

  @DELETE(Endpoints.deviceToken)
  Future<HttpResponse> deleteDeviceToken({
    @Path('id') required int id,
  });
}
