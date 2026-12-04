class Routes {
  static const String initial = '/';
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';

  static const String login = '/login';
  static const String resetPassword = 'reset-password';
  static const String emailVerification = 'email-verification';
  static const String createNewPassword = 'create-new-password';
  static const String resetPasswordSuccess = 'reset-password-success';
  static const String registration = 'registration';
  static const String countrySelection = '/country-selection';

  static const String shift = '/shift';
  static const String shiftDetails = '/shift-details';
  static const String shiftCheckIn = '/shift-check-in';
  static const String selfieCamera = '/selfie-camera';
  static const String shiftCheckOut = '/shift-check-out';
  static const String approvalRequest = '/approval-request';
  static const String noShiftToday = '/no-shift-today';
  static const String shiftNotYetAccessible = '/shift-not-yet-accessible';
  static const String shiftWindowClosed = '/shift-window-closed';

  static const String applyLeave = '/apply-leave';
  static const String leaveRequests = '/leave-requests';
  static const String leaveDetails = '/leave-details/:id';
  static const String selectAttendant = '/select-attendant';
  static const String leaveSubmitted = '/leave-submitted';
  static const String assignStaff = '/assign-staff';
  static const String rosterList = '/roster-list';
  static const String rosterShifts = '/roster-shifts';
  static const String rosterAssignStaff = '/roster-assign-staff';

  static const String attendance = '/attendance';
  static const String attendanceDetails = '/attendance-details';
  static const String myAttendance = '/my-attendance';
  static const String supervisorAttendanceDetails =
      '/supervisor-attendance-details';
  static const String myVisits = '/my-visits';
  static const String task = '/task';
  static const String taskDetail = 'task-detail';
  static const String assignTaskStaff = 'assign-task-staff';
  static const String visitDetail = '/visit-detail';
  static const String visitCheckIn = '/visit-check-in';
  static const String inspectionChecklist = '/inspection-checklist';
  static const String problemReport = '/problem-report';
  static const String issue = '/issue';
  static const String issueDetail = '/issue-detail/:id';
  static const String occurrenceChecklist = '/occurrence-checklist';
  static const String menu = '/menu';
  static const String dashboard = '/dashboard';
  static const String tracking = '/tracking';
  static const String profile = '/profile';
  static const String doorLock = '/door-lock';
  static const String additionalIncome = '/additional-income';
  static const String addAdditionalIncome = '/additional-income/add';
  static const String facilityExpense = '/facility-expense';
  static const String addFacilityExpense = '/facility-expense/add';
  static const String manualIncome = '/manual-income';
  static const String addManualIncome = '/manual-income/add';
  static const String claimExpense = '/claim-expense';
  static const String addTravelExpense = '/claim-expense/add';
  static const String travelExpenseDetails = '/claim-expense/details/:id';
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notification-settings';
  static const String supplyRequest = '/supply-request';
  static const String report = '/report';
  static const String consumptionReport = '/consumption-report';
  static const String facilityMap = '/facility-map';
  static const String toiletLocation = '/toilet-location';
  static const String toiletDetails = '/toilet-location/:id';
  static const String toiletEarningReport =
      '/toilet-location/:id/earning-report';
  static const String gatewayManagement = '/gateway-management';
  static const String issueManagement = '/issue-management';
  static const String supplyRequests = '/supply-requests';
  static const String newRequest = '/new-request';
  static const String requestDetails = '/request-details/:id';
  static const String confirmDelivery = '/confirm-delivery';
  static const String deliveryComplaint = '/delivery-complaint';
  static const String updateStock = '/update-stock';
  static const String stock = '/stock';
  static const String stockAveraging = '/stock-averaging';
  static const String stockAveragingDetails = '/stock-averaging-details';
  static const String stockHistory = '/stock-history';
  static const String dailyStock = '/daily-stock';
  static const String dailyStockDays = '/daily-stock/days';
  static const String dailyStockDayDetail = '/daily-stock/day';
  static const String stockEntry = '/stock-entry';

  static const String myProfile = '/my-profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String passwordReset = '/password-reset';
  static const String otpVerification = '/otp-verification';
  static const String doorControl = '/door-control';
  static const String doorUnlockResult = '/door-control/result';

  static const String trainingSessions = '/training-sessions';
  static const String trainingSessionDetails = '/training-session-details/:id';
  // Tab-hosted copies of menu pages, so the server can put any menu item in the
  // bottom bar. The pushed routes above stay for the drawer.
  static const String tabProfile = '/tab/profile';
  static const String tabMyAttendance = '/tab/my-attendance';
  static const String tabExtraCollection = '/tab/extra-collection';
  static const String tabSupplyRequests = '/tab/supply-requests';
  static const String tabStockBalance = '/tab/stock-balance';
  static const String tabStockAveraging = '/tab/stock-averaging';
  static const String tabLeave = '/tab/leave';
  static const String tabDoorControl = '/tab/door-control';
  static const String tabExpenseEntry = '/tab/expense-entry';
  static const String tabClaimExpense = '/tab/claim-expense';
  static const String tabTraining = '/tab/training';
  static const String tabProfitReport = '/tab/profit-report';
  static const String tabToiletLocation = '/tab/toilet-location';
  static const String tabFacilityLocations = '/tab/facility-locations';
}
