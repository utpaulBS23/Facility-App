import 'package:facility_management_app/src/core/di/dependency_injection.dart';
import 'package:facility_management_app/src/core/gen/l10n/app_localizations.dart';
import 'package:facility_management_app/src/data/datasources/stock_history_mock_datasource.dart';
import 'package:facility_management_app/src/data/repositories/stock_history_mock_repository_impl.dart';
import 'package:facility_management_app/src/domain/entities/login_entity.dart';
import 'package:facility_management_app/src/domain/repositories/authentication_repository.dart';
import 'package:facility_management_app/src/presentation/core/application_state/session_provider/session_provider.dart';
import 'package:facility_management_app/src/presentation/core/theme/theme.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/sheets/date_range_sheet.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/view/daily_stock_day_detail_page.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/view/daily_stock_days_page.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/view/daily_stock_facilities_page.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/view/stock_entry_page.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/view/stock_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

class _Session extends UserSession {
  _Session(this._permissions);

  final Set<UserPermission> _permissions;

  @override
  UserSessionEntity? build() => UserSessionEntity(
    permissions: _permissions,
    accessibleFacilities: const [
      AccessibleFacilityEntity(id: 1, name: 'Main', isPrimary: true),
    ],
  );
}

/// Gives the use cases the active partner they scope every request by.
final class _FakeAuth extends AuthenticationRepository {
  @override
  UserSessionEntity? get currentSession => UserSessionEntity(
    permissions: const {},
    accessibleFacilities: const [],
    activePartnerId: 1,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _allStockPermissions = {
  UserPermission.shiftStockCountView,
  UserPermission.shiftStockCountCreate,
  UserPermission.shiftStockCountLock,
  UserPermission.facilityStockTargetView,
};

Future<void> _loadFont(String family, String asset) async {
  final loader = FontLoader(family)..addFont(rootBundle.load(asset));
  await loader.load();
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Locale? locale,
  Set<UserPermission> permissions = _allStockPermissions,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await initializeDateFormatting();
  // WHY: the default test font (Ahem) is far wider than the app's fonts, which
  // would report overflows that do not exist on a device.
  await _loadFont('MyriadPro', 'assets/fonts/english/MYRIADPRO-REGULAR.OTF');
  await _loadFont('Kalpurush', 'assets/fonts/bangla/kalpurush.ttf');

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userSessionProvider.overrideWith(() => _Session(permissions)),
        authenticationRepositoryProvider.overrideWithValue(_FakeAuth()),
        // No latency, so the data arrives on the next frame.
        stockHistoryRepositoryProvider.overrideWithValue(
          StockHistoryMockRepositoryImpl(source: StockHistoryMockDataSource()),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: $LightThemeData(
          locale?.languageCode == 'bn' ? 'Kalpurush' : 'MyriadPro',
        ).call(),
        home: page,
      ),
    ),
  );
}

/// Shimmers repeat forever, so `pumpAndSettle` would never return.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('item ledger: loads, groups by day, opens the range sheet', (
    tester,
  ) async {
    await _pump(tester, const StockHistoryPage(itemId: 8));
    expect(find.text('Stock History'), findsOneWidget);

    await _settle(tester);
    expect(find.text('Laundry Detergent'), findsOneWidget);
    expect(find.textContaining('Prev.'), findsWidgets);

    await tester.tap(find.text('Select date range…'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Select date range'), findsOneWidget);
    expect(find.text('Days with a stock count'), findsOneWidget);
    expect(find.text('Show all'), findsOneWidget);

    // The button counts the days the range covers, not the counts in them.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.descendant(
        of: find.byType(DateRangeSheet),
        matching: find.text('Last 7 days'),
      ),
      warnIfMissed: true,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Show 7 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('item ledger: last 7 days narrows the list', (tester) async {
    await _pump(tester, const StockHistoryPage(itemId: 8));
    await _settle(tester);

    await tester.tap(find.text('Last 7 days'));
    await _settle(tester);
    expect(find.text('Showing 6 counts'), findsOneWidget);
  });

  testWidgets('facilities: overdue tile and the overdue facility', (
    tester,
  ) async {
    await _pump(tester, const DailyStockFacilitiesPage());
    await _settle(tester);

    expect(find.text('Daily Stock'), findsOneWidget);
    expect(find.text('Vijay Sarani Metro Toilet'), findsOneWidget);
    expect(find.text('Update Stock'), findsOneWidget);
    expect(find.text('Overdue by 2 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('days: filter chips carry counts and missing shows Add entry', (
    tester,
  ) async {
    await _pump(tester, const DailyStockDaysPage(facilityId: 1));
    await _settle(tester);

    expect(find.text('Mirpur-10 Public Toilet'), findsOneWidget);
    expect(find.textContaining('Missing ('), findsOneWidget);

    await tester.tap(find.textContaining('Missing ('));
    await _settle(tester);
    expect(find.text('Add entry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day detail: table, actions, and the edit sheet', (tester) async {
    await _pump(
      tester,
      DailyStockDayDetailPage(facilityId: 1, date: DateTime.now()),
    );
    await _settle(tester);

    expect(find.text('Laundry Detergent'), findsOneWidget);
    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('Lock day'), findsOneWidget);

    await tester.tap(find.text('Edit entry'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Edit stock entry'), findsOneWidget);
    expect(find.text('Reason for edit (required)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('entry: stepper updates the new balance and the total', (
    tester,
  ) async {
    // Day 1 (yesterday) is the missing one for facility 1.
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await _pump(tester, StockEntryPage(facilityId: 1, date: yesterday));
    await _settle(tester);

    expect(find.text('Update Stock'), findsOneWidget);
    expect(find.text('Save entry'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();
    expect(find.text('1 piece'), findsOneWidget);

    await tester.tap(find.textContaining(RegExp(r'\d{4}')).first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Select entry date'), findsOneWidget);
    expect(find.text("Future days can't be entered."), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bangla: ledger renders without errors', (tester) async {
    await _pump(
      tester,
      const StockHistoryPage(itemId: 8),
      locale: const Locale('bn'),
    );
    await _settle(tester);

    expect(find.text('স্টক ইতিহাস'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without create and lock permissions the day has no actions', (
    tester,
  ) async {
    final now = DateTime.now();
    await _pump(
      tester,
      DailyStockDayDetailPage(
        facilityId: 1,
        date: DateTime(now.year, now.month, now.day),
      ),
      permissions: {UserPermission.shiftStockCountView},
    );
    await _settle(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Edit entry'), findsNothing);
    expect(find.text('Lock day'), findsNothing);
  });

  testWidgets('create without lock shows only Edit entry', (tester) async {
    final now = DateTime.now();
    await _pump(
      tester,
      DailyStockDayDetailPage(
        facilityId: 1,
        date: DateTime(now.year, now.month, now.day),
      ),
      permissions: {
        UserPermission.shiftStockCountView,
        UserPermission.shiftStockCountCreate,
      },
    );
    await _settle(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('Lock day'), findsNothing);
  });
}
