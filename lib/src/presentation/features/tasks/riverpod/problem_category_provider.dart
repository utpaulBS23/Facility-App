import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';

part 'problem_category_provider.g.dart';

@riverpod
Future<String> problemCategoryLabel(
  ProblemCategoryLabelRef ref, {
  required String categoryValue,
}) async {
  if (categoryValue.isEmpty) return '';

  // Fetch master data with include_inactive=true to get all items
  final result = await ref
      .read(getMasterDataItemsUseCaseProvider)
      .call(
        category: 'issueProblemCategory',
        includeInactive: true,
      );

  print('DEBUG problemCategoryLabel: categoryValue=$categoryValue, result=$result');

  if (result case Success(:final data?) when data.isNotEmpty) {
    print('DEBUG: Found ${data.length} master data items');
    try {
      final item = data.firstWhere((item) => item.value == categoryValue);
      print('DEBUG: Found matching item: ${item.value} -> ${item.label}');

      // Return localized label using entity method
      final languageCode = Intl.defaultLocale ?? 'en';
      return item.localizedLabel(languageCode);
    } catch (e) {
      print('DEBUG: Item match failed: $e');
      return categoryValue;
    }
  }

  print('DEBUG: Master data fetch failed or empty. result=$result');
  // Master data fetch failed - use raw value
  return categoryValue;
}
