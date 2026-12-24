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
      for (final item in historyList) {
        try {
          // Access as dynamic - works for both Map and typed models
          final itemDyn = item as dynamic;
          final completedAt = itemDyn['completed_at'] as String?;
          final completedBy = itemDyn['completed_by'] as Map<dynamic, dynamic>?;
          final photos = itemDyn['photos'] as List?;
          final reopen = itemDyn['reopen'];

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
            } catch (_) {}
          }

          // Add reopen if present
          if (reopen != null) {
            try {
              final reopenedAt = reopen['reopened_at'] as String?;
              final reason = reopen['reason'] as String?;
              final photo = reopen['photo'];
              final reopenedBy = reopen['reopened_by'] as Map<dynamic, dynamic>?;

              if (reopenedAt != null) {
                final timestamp = ApiDate.parseDateTime(reopenedAt);
                final userName = reopenedBy?['name'] as String?;

                print('Adding reopen iteration: $reopenedAt, reason: $reason');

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
              }
            } catch (e) {
              print('Error parsing reopen: $e');
            }
          }
        } catch (_) {
          // Skip malformed history items
          continue;
        }
      }
    }

    // Sort by timestamp ascending
    iterations.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return iterations;
  }
}