part of '../dependency_injection.dart';

@Riverpod(keepAlive: true)
AuthenticationRepository authenticationRepository(Ref ref) {
  final repository = AuthenticationRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
    session: ref.read(sessionServiceProvider),
    secureStorage: ref.read(secureStorageServiceProvider),
  );
  ref.onDispose(repository.dispose);

  return repository;
}

@Riverpod(keepAlive: true)
RouterRepository routerRepository(Ref ref) {
  return RouterRepositoryImpl(cacheService: ref.read(cacheServiceProvider));
}

@Riverpod(keepAlive: true)
LocaleRepository localeRepository(Ref ref) {
  return LocaleRepositoryImpl(ref.read(cacheServiceProvider));
}

@Riverpod(keepAlive: true)
MenuConfigurationRepository menuConfigurationRepository(Ref ref) {
  return MenuConfigurationRepositoryImpl(
    ref.read(restClientServiceProvider),
    ref.read(cacheServiceProvider),
  );
}

@Riverpod(keepAlive: true)
LocationRepository locationRepository(Ref ref) {
  return LocationRepositoryImpl(ref.read(locationServiceProvider));
}

@Riverpod(keepAlive: true)
LocationPingRepository locationPingRepository(Ref ref) {
  return LocationPingRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
    backgroundService: ref.read(appBackgroundServiceProvider),
    cache: ref.read(cacheServiceProvider),
    authenticationRepository: ref.read(authenticationRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
SelfieRepository selfieRepository(Ref ref) {
  return SelfieRepositoryImpl(ref.read(faceDetectionServiceProvider));
}

@Riverpod(keepAlive: true)
AttendanceRepository attendanceRepository(Ref ref) {
  return AttendanceRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
MyAttendanceRepository myAttendanceRepository(Ref ref) {
  return MyAttendanceRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
CheckInRepository checkInRepository(Ref ref) {
  return CheckInRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
DeviceInfoRepository deviceInfoRepository(Ref ref) {
  return DeviceInfoRepositoryImpl(ref.read(deviceInfoServiceProvider));
}

@Riverpod(keepAlive: true)
ShiftRepository shiftRepository(Ref ref) {
  return ShiftRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
CheckOutRepository checkOutRepository(Ref ref) {
  return CheckOutRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
PartnerStaffRepository partnerStaffRepository(Ref ref) {
  return PartnerStaffRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
ManualAttendanceRepository manualAttendanceRepository(Ref ref) {
  return ManualAttendanceRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  return TaskRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
VisitRepository visitRepository(Ref ref) {
  return VisitRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
TravelRouteRepository travelRouteRepository(Ref ref) {
  return TravelRouteRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
TaskOccurrenceRepository taskOccurrenceRepository(Ref ref) {
  return TaskOccurrenceRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
LeaveRepository leaveRepository(Ref ref) {
  return LeaveRepositoryImpl(
    ref.read(restClientServiceProvider),
    ref.read(partnerStaffRepositoryProvider),
  );
}

@Riverpod(keepAlive: true)
ApprovalConfigRepository approvalConfigRepository(Ref ref) {
  return ApprovalConfigRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
TravelExpenseRepository travelExpenseRepository(Ref ref) {
  return TravelExpenseRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
MasterDataRepository masterDataRepository(Ref ref) {
  return MasterDataRepositoryImpl(ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
AppUpdateRepository appUpdateRepository(Ref ref) {
  return AppUpdateRepositoryImpl(
    ref.read(restClientServiceProvider),
    ref.read(downloadDioProvider),
  );
}

@Riverpod(keepAlive: true)
SupplyRepository supplyRepository(Ref ref) {
  return SupplyRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
FacilityMapRepository facilityMapRepository(Ref ref) {
  return FacilityMapRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
UserTrackingRepository userTrackingRepository(Ref ref) {
  return UserTrackingRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
DashboardRepository dashboardRepository(Ref ref) {
  return DashboardRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
ToiletLocationRepository toiletLocationRepository(Ref ref) {
  return ToiletLocationRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
AdditionalIncomeRepository additionalIncomeRepository(Ref ref) {
  return AdditionalIncomeRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
CashCollectionRepository cashCollectionRepository(Ref ref) {
  return CashCollectionRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
NotificationPreferencesRepository notificationPreferencesRepository(Ref ref) {
  return NotificationPreferencesRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
AppNotificationsRepository appNotificationsRepository(Ref ref) {
  return AppNotificationsRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
ReportRepository reportRepository(Ref ref) {
  return ReportRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
FacilityExpenseRepository facilityExpenseRepository(Ref ref) {
  return FacilityExpenseRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
ProductCatalogRepository productCatalogRepository(Ref ref) {
  return ProductCatalogRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
FacilityProductRepository facilityProductRepository(Ref ref) {
  return FacilityProductRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
ProductSaleEntryRepository productSaleEntryRepository(Ref ref) {
  return ProductSaleEntryRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
  );
}

@Riverpod(keepAlive: true)
TrainingRepository trainingRepository(Ref ref) {
  return TrainingRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
PushNotificationRepository pushNotificationRepository(Ref ref) {
  return PushNotificationRepositoryImpl(
    notificationService: ref.read(pushNotificationServiceProvider),
  );
}

@Riverpod(keepAlive: true)
DeviceTokenRepository deviceTokenRepository(Ref ref) {
  return DeviceTokenRepositoryImpl(
    remote: ref.read(restClientServiceProvider),
    local: ref.read(cacheServiceProvider),
    platform: ref.read(pushNotificationServiceProvider).platform,
  );
}

@Riverpod(keepAlive: true)
ItemCatalogRepository itemCatalogRepository(Ref ref) {
  return ItemCatalogRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

// WHY keepAlive: the mock keeps the day entries the user saves, so the days
// list, the day detail and the ledger all read one copy for the whole session.
@Riverpod(keepAlive: true)
StockHistoryMockDataSource stockHistoryMockDataSource(Ref ref) {
  return StockHistoryMockDataSource(
    latency: const Duration(milliseconds: 900),
  );
}

// WHY the mock: the screens run on mock data until they move to the API.
// Switching is this one provider: return
// `StockHistoryRepositoryImpl(remote: ref.read(restClientServiceProvider))`.
@Riverpod(keepAlive: true)
StockHistoryRepository stockHistoryRepository(Ref ref) {
  return StockHistoryMockRepositoryImpl(
    source: ref.read(stockHistoryMockDataSourceProvider),
  );
}

@Riverpod(keepAlive: true)
StockRepository stockRepository(Ref ref) {
  return StockRepositoryImpl(remote: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepositoryImpl(restClient: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
ForgotPasswordRepository forgotPasswordRepository(Ref ref) {
  return ForgotPasswordRepositoryImpl(restClient: ref.read(restClientServiceProvider));
}

@Riverpod(keepAlive: true)
GatewayRepository gatewayRepository(Ref ref) {
  return GatewayRepositoryImpl(
    ref.read(gatewayServiceProvider),
    ref.read(offlineCacheServiceProvider),
    ref.read(connectivityProvider),
  );
}

@Riverpod(keepAlive: true)
SavedAccountRepository savedAccountRepository(Ref ref) {
  return SavedAccountRepositoryImpl(
    ref.read(cacheServiceProvider),
    ref.read(secureStorageServiceProvider),
  );
}

@Riverpod(keepAlive: true)
ThumbnailRepository thumbnailRepository(Ref ref) {
  return ThumbnailRepositoryImpl(ref.read(thumbnailServiceProvider));
}
