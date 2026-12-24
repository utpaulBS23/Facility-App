import '../../../../domain/entities/issue_iteration_entity.dart';
import '../../../../domain/entities/task_entity.dart';

extension TaskIterations on TaskEntity {
  List<IssueIterationEntity> toIterations() {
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

    // Group media by timestamp (tracks iterations)
    for (final m in media) {
      if (m.createdDate == null) continue;

      if (m.purpose == 'completion') {
        iterations.add(
          IssueIterationEntity(
            timestamp: m.createdDate!,
            action: 'completed',
            photoUrl: m.url,
            photoPurpose: m.purpose,
            photoAlt: m.alt,
          ),
        );
      } else if (m.purpose == 'reopen') {
        iterations.add(
          IssueIterationEntity(
            timestamp: m.createdDate!,
            action: 'reopened',
            photoUrl: m.url,
            photoPurpose: m.purpose,
            photoAlt: m.alt,
          ),
        );
      }
    }

    // Sort by timestamp ascending
    iterations.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return iterations;
  }
}