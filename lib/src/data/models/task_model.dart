import 'package:dart_mappable/dart_mappable.dart';

import '../../core/utils/api_date.dart';
import '../../domain/entities/common/paginated_list_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../presentation/core/utils/date_formatter.dart';
import '../extension/paginated_list_mapper.dart';
import 'common/pagination_meta_model.dart';

part 'task_model.mapper.dart';

String _formatDueTime(String? raw) {
  if (raw == null) return '';
  try {
    final dt = ApiDate.parseDateTime(raw);
    return DateFormatter.shiftDate(dt);
  } catch (_) {
    return raw;
  }
}

/// Parse local ISO datetime strings, treating them as UTC then converting to device local.
/// This handles API strings without timezone markers (assumed UTC).
DateTime? _parseLocalIso(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final trimmed = raw.trim().replaceAll(' ', 'T');
    final hasOffset = trimmed.endsWith('Z') ||
        trimmed.contains('+') ||
        (trimmed.lastIndexOf('-') > 10);
    final iso = hasOffset ? trimmed : '${trimmed}Z';
    return DateTime.parse(iso).toLocal();
  } catch (_) {
    return null;
  }
}

// WHY 'urgent'/'critical' map to high: confirmed via a live GET
// /issues response ("priority": "urgent") — the issue priority master
// data's top tier isn't literally 'high'. TaskPriority has no tier above
// high, so anything unmatched here used to fall through to low, showing the
// top priority as the bottom one.
TaskPriority _mapPriority(String raw) => switch (raw.trim().toLowerCase()) {
  'urgent' || 'critical' || 'high' => TaskPriority.high,
  'medium' => TaskPriority.medium,
  _ => TaskPriority.low,
};

// WHY: task_issues.status vocabulary (open/in_progress/resolved/closed) —
// the Issue List/Show API's `issue_status` field, not `tasks.status`.
TaskStatus _mapIssueStatus(String raw) => switch (raw.toLowerCase()) {
  'in_progress' => TaskStatus.inProgress,
  'resolved' => TaskStatus.resolved,
  'closed' => TaskStatus.closed,
  _ => TaskStatus.open,
};

// ─── List response ─────────────────────────────────────────────────────────

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskListResponseModel with TaskListResponseModelMappable {
  TaskListResponseModel({required this.data, this.meta});

  final List<TaskModel> data;

  // WHY nullable: the attendant branch of this same endpoint returns a flat
  // `{data}` with no `meta` at all (role-dependent shape, see the Task list
  // API docs) — `toPaginatedEntities()` treats a missing `meta` as "this is
  // the only page".
  final PaginationMetaModel? meta;

  static const fromJson = TaskListResponseModelMapper.fromJson;

  List<TaskEntity> toEntities() => data.map((e) => e.toEntity()).toList();

  PaginatedListEntity<TaskEntity> toPaginatedEntities() =>
      meta.toPaginated(toEntities());
}

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskModel with TaskModelMappable {
  TaskModel({
    required this.id,
    required this.title,
    this.titleBn,
    this.description,
    this.descriptionBn,
    this.facilityId,
    this.facilityName,
    this.facilityAddress,
    this.dueAt,
    required this.issueStatus,
    required this.priority,
    this.assignedToId,
    this.assignedToName,
    this.issue,
    this.media,
  });

  final int id;
  final String title;

  @MappableField(key: 'title_bn')
  final String? titleBn;

  final String? description;

  @MappableField(key: 'description_bn')
  final String? descriptionBn;

  @MappableField(key: 'facility_id')
  final int? facilityId;

  @MappableField(key: 'facility_name')
  final String? facilityName;

  @MappableField(key: 'facility_address')
  final String? facilityAddress;

  @MappableField(key: 'due_at')
  final String? dueAt;

  @MappableField(key: 'issue_status')
  final String issueStatus;

  final String priority;

  @MappableField(key: 'assigned_to')
  final int? assignedToId;

  @MappableField(key: 'assigned_to_name')
  final String? assignedToName;

  final TaskIssueModel? issue;
  final List<TaskMediaModel>? media;

  static const fromJson = TaskModelMapper.fromJson;

  TaskEntity toEntity() => TaskEntity(
    id: id,
    title: title,
    titleBn: titleBn ?? '',
    description: description ?? '',
    descriptionBn: descriptionBn ?? '',
    facilityId: facilityId,
    location: facilityName ?? '',
    facilityAddress: facilityAddress ?? '',
    dueTime: _formatDueTime(dueAt),
    priority: _mapPriority(priority),
    status: _mapIssueStatus(issueStatus),
    assignedToId: assignedToId,
    assignedToName: assignedToName ?? '',
    proofRequiredOnComplete: issue?.proofRequiredOnComplete ?? false,
    media:
        media
            ?.map((m) => TaskMediaEntity(id: m.id, url: m.url, alt: m.alt, purpose: m.purpose))
            .toList() ??
        [],
  );
}

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskIssueModel with TaskIssueModelMappable {
  TaskIssueModel({
    this.problemCategoryName,
    this.proofRequiredOnComplete = false,
  });

  @MappableField(key: 'problem_category_name')
  final String? problemCategoryName;

  @MappableField(key: 'proof_required_on_complete')
  final bool proofRequiredOnComplete;

  static const fromJson = TaskIssueModelMapper.fromJson;
}

// ─── Detail response ────────────────────────────────────────────────────────

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskDetailResponseModel with TaskDetailResponseModelMappable {
  TaskDetailResponseModel({required this.data});

  final TaskDetailModel data;

  static const fromJson = TaskDetailResponseModelMapper.fromJson;

  TaskEntity toEntity() => data.toEntity();
}

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskDetailModel with TaskDetailModelMappable {
  TaskDetailModel({
    required this.id,
    required this.title,
    this.titleBn,
    this.description,
    this.descriptionBn,
    this.facilityId,
    this.facilityName,
    this.facilityAddress,
    this.dueAt,
    required this.issueStatus,
    required this.priority,
    this.proofRequiredOnComplete = false,
    this.assignedToId,
    this.assignedToName,
    this.problemCategory,
    this.issue,
    this.media,
    this.history,
    this.createdAt,
    this.resolvedAt,
  });

  final int id;
  final String title;

  @MappableField(key: 'title_bn')
  final String? titleBn;

  final String? description;

  @MappableField(key: 'description_bn')
  final String? descriptionBn;

  @MappableField(key: 'facility_id')
  final int? facilityId;

  @MappableField(key: 'facility_name')
  final String? facilityName;

  @MappableField(key: 'facility_address')
  final String? facilityAddress;

  @MappableField(key: 'due_at')
  final String? dueAt;

  @MappableField(key: 'issue_status')
  final String issueStatus;

  final String priority;

  @MappableField(key: 'proof_required_on_complete')
  final bool proofRequiredOnComplete;

  @MappableField(key: 'assigned_to')
  final int? assignedToId;

  @MappableField(key: 'assigned_to_name')
  final String? assignedToName;

  @MappableField(key: 'problem_category')
  final String? problemCategory;

  final TaskIssueModel? issue;
  final List<TaskMediaModel>? media;
  final List<IssueHistoryModel>? history;

  @MappableField(key: 'created_at')
  final String? createdAt;

  @MappableField(key: 'resolved_at')
  final String? resolvedAt;

  static const fromJson = TaskDetailModelMapper.fromJson;

  TaskEntity toEntity() {
    print('TaskDetailModel.toEntity - problemCategory: $problemCategory');
    return TaskEntity(
      id: id,
      title: title,
      titleBn: titleBn ?? '',
      description: description ?? '',
      descriptionBn: descriptionBn ?? '',
      facilityId: facilityId,
      location: facilityName ?? '',
      facilityAddress: facilityAddress ?? '',
      dueTime: _formatDueTime(dueAt),
      priority: _mapPriority(priority),
      status: _mapIssueStatus(issueStatus),
      assignedToId: assignedToId,
      assignedToName: assignedToName ?? '',
      problemCategory: problemCategory ?? '',
      proofRequiredOnComplete:
          proofRequiredOnComplete || (issue?.proofRequiredOnComplete ?? false),
      media:
          media
              ?.map((m) => TaskMediaEntity(id: m.id, url: m.url, alt: m.alt, purpose: m.purpose, createdDate: m.createdDate))
              .toList() ??
          [],
      history: history,
      createdDate: createdAt != null ? _parseLocalIso(createdAt) : null,
      resolvedDate: resolvedAt != null ? _parseLocalIso(resolvedAt) : null,
    );
  }
}

// ─── Shared ─────────────────────────────────────────────────────────────────

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskMediaModel with TaskMediaModelMappable {
  TaskMediaModel({
    required this.id,
    required this.url,
    this.alt,
    this.purpose = 'creation',
    this.createdDate,
  });

  final int id;
  final String url;
  final String? alt;
  final String purpose;
  @MappableField(key: 'created_at')
  final DateTime? createdDate;

  static const fromJson = TaskMediaModelMapper.fromJson;

  TaskMediaEntity toEntity() =>
      TaskMediaEntity(id: id, url: url, alt: alt, purpose: purpose, createdDate: createdDate);
}

@MappableClass(generateMethods: GenerateMethods.decode)
class TaskMediaResponseModel with TaskMediaResponseModelMappable {
  TaskMediaResponseModel({required this.data});

  final TaskMediaModel data;

  static const fromJson = TaskMediaResponseModelMapper.fromJson;

  TaskMediaEntity toEntity() => data.toEntity();
}

// ─── History ────────────────────────────────────────────────────────────────

@MappableClass(generateMethods: GenerateMethods.decode)
class IssueHistoryModel with IssueHistoryModelMappable {
  IssueHistoryModel({
    required this.round,
    required this.completedAt,
    this.completedBy,
    this.photos,
    this.reopen,
  });

  final int round;
  @MappableField(key: 'completed_at')
  final String completedAt;
  @MappableField(key: 'completed_by')
  final PersonModel? completedBy;
  final List<PhotoModel>? photos;
  final IssueHistoryReopenModel? reopen;

  static const fromJson = IssueHistoryModelMapper.fromJson;
}

@MappableClass(generateMethods: GenerateMethods.decode)
class IssueHistoryReopenModel with IssueHistoryReopenModelMappable {
  IssueHistoryReopenModel({
    required this.reopenedAt,
    required this.reopenedBy,
    this.reason,
    this.photo,
  });

  @MappableField(key: 'reopened_at')
  final String reopenedAt;
  @MappableField(key: 'reopened_by')
  final PersonModel reopenedBy;
  final String? reason;
  final PhotoModel? photo;

  static const fromJson = IssueHistoryReopenModelMapper.fromJson;
}

@MappableClass(generateMethods: GenerateMethods.decode)
class PersonModel with PersonModelMappable {
  PersonModel({
    required this.id,
    required this.name,
    this.nameBn,
  });

  final int id;
  final String name;
  @MappableField(key: 'name_bn')
  final String? nameBn;

  static const fromJson = PersonModelMapper.fromJson;
}

@MappableClass(generateMethods: GenerateMethods.decode)
class PhotoModel with PhotoModelMappable {
  PhotoModel({
    required this.id,
    required this.url,
    this.alt,
    this.createdAt,
  });

  final int id;
  final String url;
  final String? alt;
  @MappableField(key: 'created_at')
  final String? createdAt;

  static const fromJson = PhotoModelMapper.fromJson;
}
