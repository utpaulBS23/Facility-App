import '../../../core/config/app_config.dart';

class Endpoints {
  /// Per-flavor base URL, see [AppConfig] and `config/*.json`.
  static const base = AppConfig.apiBaseUrl;

  /// Authentication
  static const String register = '/auth/register/';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';

  /// App Update
  static const String versionCheck = '/version-check';
  static const String updateAction = '/../app/update-action';

  /// Menu
  static const String menuConfiguration = '/menu-configuration';

  /// Attendance
  static const String checkIn = '/partners/{partnerId}/attendances/check-in';

  /// Check-out is location-only — no selfie, unlike [checkIn].
  static const String checkOut = '/partners/{partnerId}/attendances/check-out';

  /// Partner staff directory — used to pick a person for [assignShiftSlot].
  static const String partnerUsers = '/partners/{partnerId}/users';

  /// Facilities

  /// Assigns an attendant to an existing shift slot within a roster. The
  /// slot must already exist — created via [shiftSlots]'s parent flow.
  static const String assignShiftSlot =
      '/partners/{partnerId}/facilities/{facilityId}/rosters/{rosterId}/assignments';

  /// One assignment row (`shift_assignments.id`) — `assignShiftSlot`'s
  /// singular resource. Hard-deletes the row: `unassigned_at`/
  /// `unassigned_reason` are never set by this call, only by a slot-lead
  /// change. Allowed on draft and published rosters alike.
  static const String unassignShiftSlot =
      '/partners/{partnerId}/facilities/{facilityId}/rosters/{rosterId}/assignments/{assignmentId}';

  /// Promotes [unassignShiftSlot]'s assignment to slot lead. Exactly one lead
  /// per slot — the backend demotes any other lead on the same shift slot as
  /// part of this call. Idempotent: promoting the current lead again is a
  /// no-op. 409s if the assignment is already unassigned.
  static const String makeSlotLead =
      '/partners/{partnerId}/facilities/{facilityId}/rosters/{rosterId}/assignments/{assignmentId}/lead';

  /// Manual Attendance
  static const String manualAttendance = '/partners/{partnerId}/attendances';
  static const String manualAttendanceRefresh =
      '/partners/{partnerId}/attendances/refresh';
  static const String manualAttendanceWithdraw =
      '/partners/{partnerId}/attendances/{attendanceId}/withdraw';

  /// Attendance Overview
  static const String monthlyAttendanceOverview =
      '/partners/{partnerId}/attendances/monthly-overview';
  static const String approveAttendance =
      '/partners/{partnerId}/attendances/{attendanceId}/approve';
  static const String rejectAttendance =
      '/partners/{partnerId}/attendances/{attendanceId}/reject';

  /// My Attendance — supervisor's own check-in/check-out visit history.
  static const String myAttendance =
      '/partners/{partnerId}/supervisor-attendance';
  static const String supervisorAttendanceDetails =
      '/partners/{partnerId}/supervisor-attendance/{userId}/{date}';

  /// Shifts

  /// Global shift configuration (templates, defaults) shared across facilities.
  static const String shiftGlobalConfig = '/shift-config';

  /// [shiftSlots] is facility-and-date scoped and serves both experiences:
  /// every slot carries its attendants with an `is_me` marker, and
  /// `active_slot` reports the caller's own actionable slot. It supersedes
  /// [myShifts] and [supervisorShifts].
  static const String shiftSlots = '/partners/{partnerId}/shift-slots';

  /// Creates a weekly roster for a facility — the parent resource
  /// [assignShiftSlot] attaches to. [getRosters] lists the same resource.
  static const String createRoster =
      '/partners/{partnerId}/facilities/{facilityId}/rosters';

  /// Lists rosters for a facility — same resource [createRoster] posts to.
  static const String getRosters = createRoster;

  /// Publishes a draft roster, notifying staff.
  static const String publishRoster =
      '/partners/{partnerId}/facilities/{facilityId}/rosters/{rosterId}/publish';

  /// Creates a shift slot within an existing roster. [getRosterShifts] lists
  /// the same resource.
  static const String createShift =
      '/partners/{partnerId}/facilities/{facilityId}/rosters/{rosterId}/shifts';

  /// Lists every shift within a specific roster.
  static const String getRosterShifts = createShift;

  /// Partner-wide catalog of reusable shift templates.
  static const String shiftTemplates = '/partners/{partnerId}/shift-templates';
  static const String myShifts = '/partners/{partnerId}/attendants/my-shifts';
  static const String supervisorShifts =
      '/partners/{partnerId}/supervisors/manage-shifts';
  static const String forgotPassword = '/auth/forgot_password/';
  static const String resetPassword = '/auth/reset_password/';
  static const String refreshToken = '/auth/refresh_token/';

  /// OTP
  static const String verifyOtp = '/otp/verify_otp/';
  static const String resendOtp = '/otp/resend_otp/';

  /// Visits (My Visits / Task Management) — BHUM-259
  static const String myVisits = '/partners/{partnerId}/visits';
  static const String visitDetail = '/partners/{partnerId}/visits/{visitId}';
  static const String visitCheckIn =
      '/partners/{partnerId}/visits/{visitId}/check-in/confirm';
  static const String visitChecklist =
      '/partners/{partnerId}/visits/{visitId}/checklist';
  static const String visitSubmit =
      '/partners/{partnerId}/visits/{visitId}/submit';
  static const String visitChecklistItemResponse =
      '/partners/{partnerId}/visits/{visitId}/checklist-items/{itemId}/response';
  static const String reportIssue =
      '/partners/{partnerId}/visits/{visitId}/issues';
  static const String locationPingSync =
      '/partners/{partnerId}/location-pings/sync';

  /// Called when a supervisor starts traveling toward a facility, before
  /// [visitCheckIn]. `travel_tracking_excluded: true` in the response means
  /// this leg has no travel to track (e.g. day's first visit) — skip
  /// [locationPingSync]; otherwise start it as the fallback since the
  /// Barikoi route calc doesn't cover it.
  static const String travelRouteCheckIn =
      '/partners/{partnerId}/travel-routes/check-in';
  static const String problemCategories =
      '/partners/{partnerId}/master-data/items';

  /// Tasks
  static const String issues = '/partners/{partnerId}/issues';
  static const String globalIssues = '/issues';
  static const String issueDetail = '/partners/{partnerId}/issues/{issueId}';
  static const String issueDetailGlobal = '/issues/{issueId}';
  static const String startIssue =
      '/partners/{partnerId}/issues/{issueId}/start';
  static const String startIssueGlobal = '/issues/{issueId}/start';
  static const String completeIssue =
      '/partners/{partnerId}/issues/{issueId}/complete';
  static const String completeIssueGlobal = '/issues/{issueId}/complete';
  static const String reopenIssue =
      '/partners/{partnerId}/issues/{issueId}/reopen';
  static const String reopenIssueGlobal = '/issues/{issueId}/reopen';
  static const String taskMedia = '/partners/{partnerId}/tasks/{taskId}/media';
  static const String taskMediaGlobal = '/tasks/{taskId}/media';

  /// Approval configuration (approver groups of leave / supply chains)
  static const String approvalConfigs = '/approval-configs';

  /// Leave Management
  static const String leavePolicies = '/partners/{partnerId}/leave-policies';
  static const String leaveBalances = '/partners/{partnerId}/leave-balances';
  static const String requestLeave = '/partners/{partnerId}/request-leave';
  static const String myLeaves = '/partners/{partnerId}/my-leaves';
  static const String leaveRequestDetails =
      '/partners/{partnerId}/leave-requests/{leaveRequestId}';
  static const String cancelLeave =
      '/partners/{partnerId}/leave-requests/{leaveRequestId}/cancel';
  static const String leaveAttendants =
      '/partners/{partnerId}/leave-attendants';
  static const String leaveRequests = '/partners/{partnerId}/leave-requests';
  static const String leaveApprovalsSummary =
      '/partners/{partnerId}/leave-approvals/summary';
  static const String approveLeave =
      '/partners/{partnerId}/leave-requests/{leaveRequestId}/approve';
  static const String rejectLeave =
      '/partners/{partnerId}/leave-requests/{leaveRequestId}/reject';

  static const String travelExpenses = '/partners/{partnerId}/travel-expenses';
  static const String travelExpenseDetail =
      '/partners/{partnerId}/travel-expenses/{travelExpenseId}';
  static const String approveTravelExpense =
      '/partners/{partnerId}/travel-expenses/{travelExpenseId}/approve';
  static const String rejectTravelExpense =
      '/partners/{partnerId}/travel-expenses/{travelExpenseId}/reject';

  /// Master Data — generic partner/global configurable dropdown items,
  /// filtered by `category` (e.g. `transportMode`).
  static const String masterDataItems =
      '/partners/{partnerId}/master-data/items';

  /// Additional Incomes (Extra Collection)
  static const String additionalIncomes =
      '/partners/{partnerId}/additional-incomes';

  /// Product Catalog (Extra Collection — Product Sell)
  static const String productCatalogDropdown =
      '/partners/{partnerId}/product-catalog/dropdown';

  /// Facility Products (Extra Collection — Product Sell, facility-scoped)
  static const String facilityProducts =
      '/partners/{partnerId}/facility-products';

  /// Product Sale Entries (Extra Collection — Product Sell)
  static const String productSaleEntries =
      '/partners/{partnerId}/product-sale-entries';

  /// Training Management
  static const String trainingSessions =
      '/partners/{partnerId}/training-sessions';
  static const String trainingSessionDetails =
      '/partners/{partnerId}/training-sessions/{trainingSessionId}';
  static const String trainingParticipant =
      '/partners/{partnerId}/training-sessions/{trainingSessionId}/participants/{participantId}';

  /// Home dashboard (shape chosen by the server from the token's role)
  static const String dashboard = '/dashboard';

  /// Facility List
  static const String facilities = '/partners/{partnerId}/facilities';
  static const String facilitiesGlobal = '/facilities';
  static const String facilityDetails =
      '/partners/{partnerId}/facilities/{facilityId}';
  static const String facilityMap = '/partners/{partnerId}/facility-map';
  static const String livePositions = '/partners/{partnerId}/live-positions';
  static const String userRoutes = '/partners/{partnerId}/user-routes';
  static const String cashCollections = '/partners/{partnerId}/cash-collections';
  static const String facilityServices =
      '/partners/{partnerId}/facilities/{facilityId}/services';
  static const String facilityAccesses = '/partners/{partnerId}/facility-accesses';
  static const String centerCollections =
      '/partners/{partnerId}/center-collections';
  static const String transactions = '/partners/{partnerId}/transactions';
  static const String facilityWiseReport =
      '/partners/{partnerId}/report/facility-wise';
  static const String facilityWiseTargets =
      '/partners/{partnerId}/facility-wise-targets';

  /// Facility Node (Raspberry Pi)
  static const String facilityNodeGates =
      '/partners/{partnerId}/facility-node/gates';

  /// Supply & Stock Management
  static const String itemCatalog = '/partners/{partnerId}/item-catalog';
  static const String supplyRequests = '/partners/{partnerId}/supply-requests';
  static const String supplyRequestSummary =
      '/partners/{partnerId}/supply-requests/summary';
  static const String supplyRequestDetails =
      '/partners/{partnerId}/supply-requests/{supplyRequestId}';
  static const String approveSupplyRequest =
      '/partners/{partnerId}/supply-requests/{supplyRequestId}/approve';
  static const String rejectSupplyRequest =
      '/partners/{partnerId}/supply-requests/{supplyRequestId}/reject';
  static const String deleteSupplyRequest =
      '/partners/{partnerId}/supply-requests/{supplyRequestId}';

  /// Reports
  static const String incentiveFineReport =
      '/partners/{partnerId}/reports/incentive-fine';

  /// Facility Expenses
  static const String facilityExpenses =
      '/partners/{partnerId}/facility-expenses';
  static const String facilityExpenseDetails =
      '/partners/{partnerId}/facility-expenses/{facilityExpenseId}';
  static const String dispatchSupplyRequest =
      '/partners/{partnerId}/supply-requests/{supplyRequestId}/dispatch';
  static const String deliveries = '/partners/{partnerId}/deliveries';
  static const String deliveryDetails =
      '/partners/{partnerId}/deliveries/{deliveryId}';
  static const String confirmDelivery =
      '/partners/{partnerId}/deliveries/{deliveryId}/confirm';
  static const String deliveryComplaints =
      '/partners/{partnerId}/delivery-complaints';
  static const String deliveryComplaintDetails =
      '/partners/{partnerId}/delivery-complaints/{deliveryComplaintId}';
  static const String fileDeliveryComplaint =
      '/partners/{partnerId}/deliveries/{deliveryId}/complaints';
  static const String approveDeliveryComplaint =
      '/partners/{partnerId}/delivery-complaints/{deliveryComplaintId}/approve';
  static const String rejectDeliveryComplaint =
      '/partners/{partnerId}/delivery-complaints/{deliveryComplaintId}/reject';
  static const String stockAllocations =
      '/partners/{partnerId}/stock-allocations';
  static const String stockAllocationDetails =
      '/partners/{partnerId}/stock-allocations/{stockAllocationId}';
  static const String submitShiftStockCount =
      '/partners/{partnerId}/shift-assignments/{shiftAssignmentId}/stock-counts';
  static const String shiftStockCounts =
      '/partners/{partnerId}/shift-stock-counts';
  static const String stockAveraging =
      '/partners/{partnerId}/stock-averaging';
  static const String updateStockTarget =
      '/partners/{partnerId}/stock-averaging/{targetId}';
  static const String facilityStockBalance =
      '/partners/{partnerId}/facility-stock-balance';
  static const String facilityStockBalanceThreshold =
      '/partners/{partnerId}/facility-stock-balance/threshold';
  static const String facilityStockBalanceHistory =
      '/partners/{partnerId}/facility-stock-balance/history';

  /// Daily stock: one entry per facility per calendar day.
  static const String stockDayFacilities =
      '/partners/{partnerId}/stock-days/facilities';
  static const String stockDays = '/partners/{partnerId}/stock-days';
  static const String stockDayDetails =
      '/partners/{partnerId}/stock-days/{date}';
  static const String lockStockDay =
      '/partners/{partnerId}/stock-days/{date}/lock';

  /// Task Occurrences — generated slots from `task_schedules`, never
  /// created/deleted via the API (nightly cron only).
  static const String taskOccurrences =
      '/partners/{partnerId}/task-occurrences';
  static const String taskOccurrenceReassign =
      '/partners/{partnerId}/task-occurrences/{taskOccurrenceId}/reassign';
  static const String taskOccurrenceChecklistItemResponse =
      '/partners/{partnerId}/task-occurrences/{taskOccurrenceId}/checklist-items/{itemId}/response';
  static const String taskOccurrenceSubmit =
      '/partners/{partnerId}/task-occurrences/{taskOccurrenceId}/submit';

  /// Profile
  static const String profile = '/profile';

  /// Notifications
  static const String notifications = '/notifications';
  static const String notificationRead = '/notifications/{id}/read';
  static const String notificationsReadAll = '/notifications/read-all';
  static const String notificationPreferences = '/notification-preferences';
  static const String deviceTokens = '/device-tokens';
  static const String deviceToken = '/device-tokens/{id}';
  static const String deviceTokenTopicsSync = '/device-tokens/{id}/topics/sync';
}
