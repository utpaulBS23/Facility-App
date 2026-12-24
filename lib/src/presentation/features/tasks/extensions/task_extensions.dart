import 'package:facility_management_app/src/core/utils/api_date.dart';
import 'package:facility_management_app/src/data/models/task_model.dart';

import '../../../../domain/entities/issue_iteration_entity.dart';
import '../../../../domain/entities/task_entity.dart';

extension TaskHistory on TaskEntity {
  List<IssueIterationEntity> toHistory() {
    final iterations = <IssueIterationEntity>[];

    // Add creation
    if (createdDate != null) {
      iterations.add(
        IssueIterationEntity(
          timestamp: createdDate!,
          action: 'created',
        ),
      );
    }

    // Parse history[] from API (comes as IssueHistoryModel objects)
    if (history != null && history is List) {
      final historyList = history as List;
      print('Parsing ${historyList.length} history items');
      for (var idx = 0; idx < historyList.length; idx++) {
        final item = historyList[idx];
        try {
          print('  Item[$idx]: type=${item.runtimeType}');

          // Convert to Map - handle both Map and typed model objects
          Map<String, dynamic>? itemMap;
          if (item is Map<String, dynamic>) {
            itemMap = item;
          } else if (item is Map) {
            itemMap = Map<String, dynamic>.from(item);
          } else {
            // Try to convert IssueHistoryModel to map by accessing fields dynamically
            final itemDyn = item as dynamic;
            itemMap = {
              'round': itemDyn.round,
              'completed_at': itemDyn.completedAt,
              'completed_by': itemDyn.completedBy,
              'photos': itemDyn.photos,
              'reopen': itemDyn.reopen,
            };
          }

          if (itemMap == null) {
            print('  - Failed to convert item to map');
            continue;
          }

          final completedAt = itemMap['completed_at'] as String?;
          final completedBy = itemMap['completed_by'] as Map<dynamic, dynamic>?;
          final photos = itemMap['photos'] as List?;
          final reopen = itemMap['reopen'];

          print('  - completed_at: $completedAt, photos: ${photos?.length ?? 0}, has_reopen: ${reopen != null}');

          // Add completion
          if (completedAt != null) {
            try {
              final timestamp = ApiDate.parseDateTime(completedAt);
              final userName = completedBy?['name'] as String?;

              if (photos != null && photos.isNotEmpty) {
                final photo = photos.first as Map<dynamic, dynamic>;
                iterations.add(
                  IssueIterationEntity(
                    timestamp: timestamp,
                    action: 'completed',
                    user: userName,
                    photoUrl: photo['url'] as String?,
                    photoAlt: photo['alt'] as String?,
                  ),
                );
              } else {
                iterations.add(
                  IssueIterationEntity(
                    timestamp: timestamp,
                    action: 'completed',
                    user: userName,
                  ),
                );
              }
              print('  - Added completion event at $completedAt');
            } catch (e) {
              print('  - Error parsing completion: $e');
            }
          }

          // Add reopen if present
          if (reopen != null) {
            try {
              final reopenedAt = reopen['reopened_at'] as String?;
              final reason = reopen['reason'] as String?;
              final photo = reopen['photo'];
              final reopenedBy = reopen['reopened_by'] as Map<dynamic, dynamic>?;

              print('  - Reopen data: reopened_at=$reopenedAt, reason=$reason, has_photo=${photo != null}');

              if (reopenedAt != null) {
                final timestamp = ApiDate.parseDateTime(reopenedAt);
                final userName = reopenedBy?['name'] as String?;

                iterations.add(
                  IssueIterationEntity(
                    timestamp: timestamp,
                    action: 'reopened',
                    user: userName,
                    reason: reason,
                    photoUrl: photo?['url'] as String?,
                    photoAlt: photo?['alt'] as String?,
                  ),
                );
                print('  - Added reopen event at $reopenedAt');
              }
            } catch (e) {
              print('  - Error parsing reopen: $e');
            }
          }
        } catch (e) {
          print('  Item[$idx] parse error: $e');
          continue;
        }
      }
    } else {
      print('No history found (history: $history)');
    }

    // Sort by timestamp ascending
    iterations.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return iterations;
  }
}