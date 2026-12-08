import 'package:facility_management_app/src/core/utils/app_abi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('baseVersionCode', () {
    test('strips the ABI offset', () {
      expect(baseVersionCode(1029), 29);
      expect(baseVersionCode(2029), 29);
      expect(baseVersionCode(3125), 125);
      expect(baseVersionCode(4125), 125);
    });

    test('leaves an un-split code alone', () {
      expect(baseVersionCode(29), 29);
    });
  });

  group('installedAbi', () {
    test('maps each offset to its ABI', () {
      expect(installedAbi(1029), 'armeabi-v7a');
      expect(installedAbi(2029), 'arm64-v8a');
      expect(installedAbi(3029), 'x86');
      expect(installedAbi(4029), 'x86_64');
    });

    test('is universal without an offset or with an unknown one', () {
      expect(installedAbi(29), 'universal');
      expect(installedAbi(9029), 'universal');
    });
  });
}
