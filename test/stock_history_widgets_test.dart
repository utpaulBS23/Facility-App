import 'package:facility_management_app/src/core/gen/l10n/app_localizations.dart';
import 'package:facility_management_app/src/presentation/core/theme/theme.dart';
import 'package:facility_management_app/src/presentation/core/widgets/app_calendar_grid.dart';
import 'package:facility_management_app/src/presentation/core/widgets/category_filter_chips.dart';
import 'package:facility_management_app/src/presentation/core/widgets/item_stepper_input.dart';
import 'package:facility_management_app/src/presentation/features/stock_history/widgets/stock_action_pill.dart';
import 'package:facility_management_app/src/domain/entities/stock/facility_stock_balance_entity.dart';
import 'package:facility_management_app/src/presentation/features/stock/widgets/facility_balance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await initializeDateFormatting();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: $LightThemeData('').call(),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('filter chips share the width and centre their labels', (
    tester,
  ) async {
    await _pump(
      tester,
      CategoryFilterChips<String>(
        categories: const ['All time', 'Last 7 days', 'This month'],
        selectedCategory: 'All time',
        onSelected: (_) {},
      ),
    );

    final bar = tester.getRect(find.byType(CategoryFilterChips<String>));
    final rects = [
      for (final t in ['All time', 'Last 7 days', 'This month'])
        tester.getRect(find.text(t)),
    ];
    for (final r in rects) {
      expect(r.center.dy, closeTo(bar.center.dy, 1));
    }
    // Each label sits in the middle of an equal third of the bar.
    final third = bar.width / 3;
    for (var i = 0; i < 3; i++) {
      final expected = bar.left + third * i + third / 2;
      expect(rects[i].center.dx, closeTo(expected, 4));
    }
  });

  testWidgets('five filter chips scroll instead of squeezing', (tester) async {
    await _pump(
      tester,
      CategoryFilterChips<String>(
        categories: const ['One', 'Two', 'Three', 'Four', 'Five'],
        selectedCategory: 'One',
        onSelected: (_) {},
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'editable stepper value is an outlined box that fills its height',
    (tester) async {
      var value = 3;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => ItemStepperInput(
            quantity: value,
            editable: true,
            min: 0,
            max: 10,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );

      // The painted outline must fill the box, not hug the text line.
      final outline = tester.getRect(find.byType(InputDecorator));
      expect(outline.height, 36);
      expect(outline.width, 44);

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(value, 4);
      expect(find.text('4'), findsOneWidget);
    },
  );

  testWidgets('a stepper tap works while the field is being typed in', (
    tester,
  ) async {
    var value = 3;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => ItemStepperInput(
          quantity: value,
          editable: true,
          min: 0,
          max: 10,
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '6');
    await tester.pump();
    expect(value, 6);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(value, 7);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '7',
    );

    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pump();
    expect(value, 6);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '6',
    );
  });

  testWidgets('action pills have an even height with the label centred', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          StockActionPill.filled(label: 'Update stock'),
          StockActionPill.tinted(label: 'Add entry'),
        ],
      ),
    );

    final filled = tester.getRect(find.byType(StockActionPill).first);
    final tinted = tester.getRect(find.byType(StockActionPill).last);
    expect(filled.height, 32);
    expect(tinted.height, 28);
    expect(
      tester.getRect(find.text('Update stock')).center.dy,
      closeTo(filled.center.dy, 1),
    );
    expect(
      tester.getRect(find.text('Add entry')).center.dy,
      closeTo(tinted.center.dy, 1),
    );
  });

  testWidgets('a picked range is banded edge to edge between its ends', (
    tester,
  ) async {
    final start = DateTime(2026, 8, 5);
    final end = DateTime(2026, 8, 15);
    await _pump(
      tester,
      AppCalendarGrid(
        initialMonth: start,
        selectedStart: start,
        selectedEnd: end,
        onDayTap: (_) {},
      ),
    );

    // Count the tinted half-cells: 5 and 15 get one half each, 6-14 two each,
    // with the week boundaries (not row-breaking) inside the range.
    final tinted = find.byWidgetPredicate(
      (w) =>
          w is ColoredBox && w.color.a > 0 && (w.color.a - 0.12).abs() < 0.01,
    );
    expect(tinted, findsNWidgets(1 + 9 * 2 + 1));
  });

  testWidgets('a stock balance card opens only when it has a handler', (
    tester,
  ) async {
    const item = FacilityStockBalanceEntity(
      facilityId: 1,
      facilityName: 'Main',
      stockItemId: 8,
      itemCode: 'ST-008',
      itemName: 'Detergent',
      unit: 'piece',
      currentQty: 5,
      status: FacilityStockStatus.ok,
    );
    var taps = 0;

    await _pump(tester, FacilityBalanceCard(item: item, onTap: () => taps++));
    await tester.tap(find.text('Detergent'));
    expect(taps, 1);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

    await _pump(tester, const FacilityBalanceCard(item: item));
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('more than four short chips are centred; long ones scroll', (
    tester,
  ) async {
    Future<void> pumpChips(List<String> labels) => _pump(
      tester,
      CategoryFilterChips<String>(
        categories: labels,
        selectedCategory: labels.first,
        onSelected: (_) {},
      ),
    );

    await pumpChips(['A', 'B', 'C', 'D', 'E']);
    final bar = tester.getRect(find.byType(CategoryFilterChips<String>));
    final first = tester.getRect(find.text('A'));
    final last = tester.getRect(find.text('E'));
    final gapLeft = first.left - bar.left;
    final gapRight = bar.right - last.right;
    expect((gapLeft - gapRight).abs(), lessThan(2));
    expect(gapLeft, greaterThan(20));

    await pumpChips([for (var i = 0; i < 8; i++) 'Long label $i']);
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text('Long label 0')).left,
      lessThan(bar.left + 24),
    );
  });
}
