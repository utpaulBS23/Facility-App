import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../domain/entities/master_data_entity.dart';

part 'problem_category_provider.g.dart';

@riverpod
Future<String> problemCategoryLabel(
  ProblemCategoryLabelRef ref, {
  required String categoryValue,
}) async {
  if (categoryValue.isEmpty) return '';

  print('DEBUG: Fetching master data for category value: $categoryValue');

  final result = await ref
      .read(getMasterDataItemsUseCaseProvider)
      .call(category: 'issueProblemCategory');

  print('DEBUG: Master data result: $result');

  if (result case Success(:final data?) when data.isNotEmpty) {
    print('DEBUG: Found ${data.length} master data items');
    try {
      final item = data.firstWhere((item) => item.value == categoryValue);
      print('DEBUG: Found matching item: value=${item.value}, label=${item.label}');
      return item.label;
    } catch (e) {
      print('DEBUG: Item not found for value: $categoryValue');
    }
  }

  // Fallback: format raw value (e.g. 'device_fault' → 'Device Fault')
  print('DEBUG: Master data fetch failed, returning formatted raw value: $categoryValue');
  return categoryValue
      .split('_')
      .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
      .join(' ');
}
