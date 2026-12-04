import 'package:flutter_test/flutter_test.dart';

import 'package:facility_management_app/src/domain/use_cases/stock/get_facility_stock_balance_use_case.dart';

void main() {
  test('item codes sort naturally and case-insensitively', () {
    final codes = ['ST-010', 'st-002', 'ST-009', 'AB-1', 'ST-002A']
      ..sort(compareItemCodes);

    expect(codes, ['AB-1', 'st-002', 'ST-002A', 'ST-009', 'ST-010']);
  });
}
