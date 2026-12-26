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

  if (result case Success(:final data?) when data.isNotEmpty) {
    try {
      final item = data.firstWhere((item) => item.value == categoryValue);

      // Return localized label using entity method
      final languageCode = Intl.defaultLocale ?? 'en';
      return item.localizedLabel(languageCode);
    } catch (e) {
      // Item not found - use raw value
      return categoryValue;
    }
  }

  // Master data fetch failed - use raw value
  return categoryValue;
}
