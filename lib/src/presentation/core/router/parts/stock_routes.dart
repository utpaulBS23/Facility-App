part of '../router.dart';

List<RouteBase> _stockRoutes(Ref ref) => [
      GoRoute(
        path: Routes.stock,
        name: Routes.stock,
        pageBuilder: (context, state) {
          final args = state.extra as StockPageArgs?;
          return MaterialPage(
            child: StockPage(args: args),
          );
        },
      ),
      GoRoute(
        path: Routes.stockAveraging,
        name: Routes.stockAveraging,
        pageBuilder: (context, state) => const MaterialPage(
          child: StockAveragingPage(),
        ),
      ),
      GoRoute(
        path: Routes.stockAveragingDetails,
        name: Routes.stockAveragingDetails,
        pageBuilder: (context, state) {
          final facilityId = state.extra is int ? state.extra as int : 31;
          return MaterialPage(
            child: StockAveragingDetailsPage(facilityId: facilityId),
          );
        },
      ),
      GoRoute(
        path: Routes.updateStock,
        name: Routes.updateStock,
        pageBuilder: (context, state) {
          final (facilityId, shiftAssignmentId) = state.extra as (int, int);
          return MaterialPage(
            child: UpdateStockPage(
              facilityId: facilityId,
              shiftAssignmentId: shiftAssignmentId,
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.stockHistory,
        name: Routes.stockHistory,
        pageBuilder: (context, state) => MaterialPage(
          child: StockHistoryAccessGate(
            child: StockHistoryPage(itemId: state.extra! as int),
          ),
        ),
      ),
      GoRoute(
        path: Routes.dailyStock,
        name: Routes.dailyStock,
        pageBuilder: (context, state) =>
            const MaterialPage(
          child: StockHistoryAccessGate(child: DailyStockFacilitiesPage()),
        ),
      ),
      GoRoute(
        path: Routes.dailyStockDays,
        name: Routes.dailyStockDays,
        pageBuilder: (context, state) => MaterialPage(
          child: StockHistoryAccessGate(
            child: DailyStockDaysPage(facilityId: state.extra! as int),
          ),
        ),
      ),
      GoRoute(
        path: Routes.dailyStockDayDetail,
        name: Routes.dailyStockDayDetail,
        pageBuilder: (context, state) {
          final args = state.extra! as ({int facilityId, DateTime date});
          return MaterialPage(
            child: StockHistoryAccessGate(
              child: DailyStockDayDetailPage(
                facilityId: args.facilityId,
                date: args.date,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.stockEntry,
        name: Routes.stockEntry,
        pageBuilder: (context, state) {
          final args = state.extra! as ({int facilityId, DateTime? date});
          return MaterialPage(
            child: StockHistoryAccessGate(
              child: StockEntryPage(
                facilityId: args.facilityId,
                date: args.date,
              ),
            ),
          );
        },
      ),
    ];
