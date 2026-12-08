import 'package:facility_management_app/src/core/utils/humanize_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('humanizeKey', () {
    test('splits snake_case', () {
      expect(humanizeKey('leave_approved'), 'Leave Approved');
    });

    test('splits camelCase', () {
      expect(humanizeKey('leaveApproved'), 'Leave Approved');
    });

    test('splits kebab-case and PascalCase', () {
      expect(humanizeKey('removed-by-supervisor'), 'Removed By Supervisor');
      expect(humanizeKey('ShiftSwapped'), 'Shift Swapped');
    });

    test('keeps acronyms together', () {
      expect(humanizeKey('HRApproved'), 'HR Approved');
    });

    test('capitalizes a single word and collapses extra separators', () {
      expect(humanizeKey('manual'), 'Manual');
      expect(humanizeKey('  leave__approved '), 'Leave Approved');
    });

    test('returns empty for blank input', () {
      expect(humanizeKey(''), '');
      expect(humanizeKey('  _ '), '');
    });
  });
}
