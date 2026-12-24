// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'task_model.dart';

class TaskListResponseModelMapper
    extends ClassMapperBase<TaskListResponseModel> {
  TaskListResponseModelMapper._();

  static TaskListResponseModelMapper? _instance;
  static TaskListResponseModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskListResponseModelMapper._());
      TaskModelMapper.ensureInitialized();
      PaginationMetaModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TaskListResponseModel';

  static List<TaskModel> _$data(TaskListResponseModel v) => v.data;
  static const Field<TaskListResponseModel, List<TaskModel>> _f$data =
      Field('data', _$data);
  static PaginationMetaModel? _$meta(TaskListResponseModel v) => v.meta;
  static const Field<TaskListResponseModel, PaginationMetaModel> _f$meta =
      Field('meta', _$meta, opt: true);

  @override
  final MappableFields<TaskListResponseModel> fields = const {
    #data: _f$data,
    #meta: _f$meta,
  };

  static TaskListResponseModel _instantiate(DecodingData data) {
    return TaskListResponseModel(
        data: data.dec(_f$data), meta: data.dec(_f$meta));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskListResponseModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskListResponseModel>(map);
  }

  static TaskListResponseModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskListResponseModel>(json);
  }
}

mixin TaskListResponseModelMappable {}

class TaskModelMapper extends ClassMapperBase<TaskModel> {
  TaskModelMapper._();

  static TaskModelMapper? _instance;
  static TaskModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskModelMapper._());
      TaskIssueModelMapper.ensureInitialized();
      TaskMediaModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TaskModel';

  static int _$id(TaskModel v) => v.id;
  static const Field<TaskModel, int> _f$id = Field('id', _$id);
  static String _$title(TaskModel v) => v.title;
  static const Field<TaskModel, String> _f$title = Field('title', _$title);
  static String? _$titleBn(TaskModel v) => v.titleBn;
  static const Field<TaskModel, String> _f$titleBn =
      Field('titleBn', _$titleBn, key: r'title_bn', opt: true);
  static String? _$description(TaskModel v) => v.description;
  static const Field<TaskModel, String> _f$description =
      Field('description', _$description, opt: true);
  static String? _$descriptionBn(TaskModel v) => v.descriptionBn;
  static const Field<TaskModel, String> _f$descriptionBn = Field(
      'descriptionBn', _$descriptionBn,
      key: r'description_bn', opt: true);
  static int? _$facilityId(TaskModel v) => v.facilityId;
  static const Field<TaskModel, int> _f$facilityId =
      Field('facilityId', _$facilityId, key: r'facility_id', opt: true);
  static String? _$facilityName(TaskModel v) => v.facilityName;
  static const Field<TaskModel, String> _f$facilityName =
      Field('facilityName', _$facilityName, key: r'facility_name', opt: true);
  static String? _$facilityAddress(TaskModel v) => v.facilityAddress;
  static const Field<TaskModel, String> _f$facilityAddress = Field(
      'facilityAddress', _$facilityAddress,
      key: r'facility_address', opt: true);
  static String? _$dueAt(TaskModel v) => v.dueAt;
  static const Field<TaskModel, String> _f$dueAt =
      Field('dueAt', _$dueAt, key: r'due_at', opt: true);
  static String _$issueStatus(TaskModel v) => v.issueStatus;
  static const Field<TaskModel, String> _f$issueStatus =
      Field('issueStatus', _$issueStatus, key: r'issue_status');
  static String _$priority(TaskModel v) => v.priority;
  static const Field<TaskModel, String> _f$priority =
      Field('priority', _$priority);
  static int? _$assignedToId(TaskModel v) => v.assignedToId;
  static const Field<TaskModel, int> _f$assignedToId =
      Field('assignedToId', _$assignedToId, key: r'assigned_to', opt: true);
  static String? _$assignedToName(TaskModel v) => v.assignedToName;
  static const Field<TaskModel, String> _f$assignedToName = Field(
      'assignedToName', _$assignedToName,
      key: r'assigned_to_name', opt: true);
  static TaskIssueModel? _$issue(TaskModel v) => v.issue;
  static const Field<TaskModel, TaskIssueModel> _f$issue =
      Field('issue', _$issue, opt: true);
  static List<TaskMediaModel>? _$media(TaskModel v) => v.media;
  static const Field<TaskModel, List<TaskMediaModel>> _f$media =
      Field('media', _$media, opt: true);

  @override
  final MappableFields<TaskModel> fields = const {
    #id: _f$id,
    #title: _f$title,
    #titleBn: _f$titleBn,
    #description: _f$description,
    #descriptionBn: _f$descriptionBn,
    #facilityId: _f$facilityId,
    #facilityName: _f$facilityName,
    #facilityAddress: _f$facilityAddress,
    #dueAt: _f$dueAt,
    #issueStatus: _f$issueStatus,
    #priority: _f$priority,
    #assignedToId: _f$assignedToId,
    #assignedToName: _f$assignedToName,
    #issue: _f$issue,
    #media: _f$media,
  };

  static TaskModel _instantiate(DecodingData data) {
    return TaskModel(
        id: data.dec(_f$id),
        title: data.dec(_f$title),
        titleBn: data.dec(_f$titleBn),
        description: data.dec(_f$description),
        descriptionBn: data.dec(_f$descriptionBn),
        facilityId: data.dec(_f$facilityId),
        facilityName: data.dec(_f$facilityName),
        facilityAddress: data.dec(_f$facilityAddress),
        dueAt: data.dec(_f$dueAt),
        issueStatus: data.dec(_f$issueStatus),
        priority: data.dec(_f$priority),
        assignedToId: data.dec(_f$assignedToId),
        assignedToName: data.dec(_f$assignedToName),
        issue: data.dec(_f$issue),
        media: data.dec(_f$media));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskModel>(map);
  }

  static TaskModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskModel>(json);
  }
}

mixin TaskModelMappable {}

class TaskIssueModelMapper extends ClassMapperBase<TaskIssueModel> {
  TaskIssueModelMapper._();

  static TaskIssueModelMapper? _instance;
  static TaskIssueModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskIssueModelMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'TaskIssueModel';

  static String? _$problemCategoryName(TaskIssueModel v) =>
      v.problemCategoryName;
  static const Field<TaskIssueModel, String> _f$problemCategoryName = Field(
      'problemCategoryName', _$problemCategoryName,
      key: r'problem_category_name', opt: true);
  static bool _$proofRequiredOnComplete(TaskIssueModel v) =>
      v.proofRequiredOnComplete;
  static const Field<TaskIssueModel, bool> _f$proofRequiredOnComplete = Field(
      'proofRequiredOnComplete', _$proofRequiredOnComplete,
      key: r'proof_required_on_complete', opt: true, def: false);

  @override
  final MappableFields<TaskIssueModel> fields = const {
    #problemCategoryName: _f$problemCategoryName,
    #proofRequiredOnComplete: _f$proofRequiredOnComplete,
  };

  static TaskIssueModel _instantiate(DecodingData data) {
    return TaskIssueModel(
        problemCategoryName: data.dec(_f$problemCategoryName),
        proofRequiredOnComplete: data.dec(_f$proofRequiredOnComplete));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskIssueModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskIssueModel>(map);
  }

  static TaskIssueModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskIssueModel>(json);
  }
}

mixin TaskIssueModelMappable {}

class TaskMediaModelMapper extends ClassMapperBase<TaskMediaModel> {
  TaskMediaModelMapper._();

  static TaskMediaModelMapper? _instance;
  static TaskMediaModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskMediaModelMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'TaskMediaModel';

  static int _$id(TaskMediaModel v) => v.id;
  static const Field<TaskMediaModel, int> _f$id = Field('id', _$id);
  static String _$url(TaskMediaModel v) => v.url;
  static const Field<TaskMediaModel, String> _f$url = Field('url', _$url);
  static String? _$alt(TaskMediaModel v) => v.alt;
  static const Field<TaskMediaModel, String> _f$alt =
      Field('alt', _$alt, opt: true);
  static String _$purpose(TaskMediaModel v) => v.purpose;
  static const Field<TaskMediaModel, String> _f$purpose =
      Field('purpose', _$purpose, opt: true, def: 'creation');
  static DateTime? _$createdDate(TaskMediaModel v) => v.createdDate;
  static const Field<TaskMediaModel, DateTime> _f$createdDate =
      Field('createdDate', _$createdDate, key: r'created_at', opt: true);

  @override
  final MappableFields<TaskMediaModel> fields = const {
    #id: _f$id,
    #url: _f$url,
    #alt: _f$alt,
    #purpose: _f$purpose,
    #createdDate: _f$createdDate,
  };

  static TaskMediaModel _instantiate(DecodingData data) {
    return TaskMediaModel(
        id: data.dec(_f$id),
        url: data.dec(_f$url),
        alt: data.dec(_f$alt),
        purpose: data.dec(_f$purpose),
        createdDate: data.dec(_f$createdDate));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskMediaModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskMediaModel>(map);
  }

  static TaskMediaModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskMediaModel>(json);
  }
}

mixin TaskMediaModelMappable {}

class TaskDetailResponseModelMapper
    extends ClassMapperBase<TaskDetailResponseModel> {
  TaskDetailResponseModelMapper._();

  static TaskDetailResponseModelMapper? _instance;
  static TaskDetailResponseModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals
          .use(_instance = TaskDetailResponseModelMapper._());
      TaskDetailModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TaskDetailResponseModel';

  static TaskDetailModel _$data(TaskDetailResponseModel v) => v.data;
  static const Field<TaskDetailResponseModel, TaskDetailModel> _f$data =
      Field('data', _$data);

  @override
  final MappableFields<TaskDetailResponseModel> fields = const {
    #data: _f$data,
  };

  static TaskDetailResponseModel _instantiate(DecodingData data) {
    return TaskDetailResponseModel(data: data.dec(_f$data));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskDetailResponseModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskDetailResponseModel>(map);
  }

  static TaskDetailResponseModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskDetailResponseModel>(json);
  }
}

mixin TaskDetailResponseModelMappable {}

class TaskDetailModelMapper extends ClassMapperBase<TaskDetailModel> {
  TaskDetailModelMapper._();

  static TaskDetailModelMapper? _instance;
  static TaskDetailModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskDetailModelMapper._());
      TaskIssueModelMapper.ensureInitialized();
      TaskMediaModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TaskDetailModel';

  static int _$id(TaskDetailModel v) => v.id;
  static const Field<TaskDetailModel, int> _f$id = Field('id', _$id);
  static String _$title(TaskDetailModel v) => v.title;
  static const Field<TaskDetailModel, String> _f$title =
      Field('title', _$title);
  static String? _$titleBn(TaskDetailModel v) => v.titleBn;
  static const Field<TaskDetailModel, String> _f$titleBn =
      Field('titleBn', _$titleBn, key: r'title_bn', opt: true);
  static String? _$description(TaskDetailModel v) => v.description;
  static const Field<TaskDetailModel, String> _f$description =
      Field('description', _$description, opt: true);
  static String? _$descriptionBn(TaskDetailModel v) => v.descriptionBn;
  static const Field<TaskDetailModel, String> _f$descriptionBn = Field(
      'descriptionBn', _$descriptionBn,
      key: r'description_bn', opt: true);
  static int? _$facilityId(TaskDetailModel v) => v.facilityId;
  static const Field<TaskDetailModel, int> _f$facilityId =
      Field('facilityId', _$facilityId, key: r'facility_id', opt: true);
  static String? _$facilityName(TaskDetailModel v) => v.facilityName;
  static const Field<TaskDetailModel, String> _f$facilityName =
      Field('facilityName', _$facilityName, key: r'facility_name', opt: true);
  static String? _$facilityAddress(TaskDetailModel v) => v.facilityAddress;
  static const Field<TaskDetailModel, String> _f$facilityAddress = Field(
      'facilityAddress', _$facilityAddress,
      key: r'facility_address', opt: true);
  static String? _$dueAt(TaskDetailModel v) => v.dueAt;
  static const Field<TaskDetailModel, String> _f$dueAt =
      Field('dueAt', _$dueAt, key: r'due_at', opt: true);
  static String _$issueStatus(TaskDetailModel v) => v.issueStatus;
  static const Field<TaskDetailModel, String> _f$issueStatus =
      Field('issueStatus', _$issueStatus, key: r'issue_status');
  static String _$priority(TaskDetailModel v) => v.priority;
  static const Field<TaskDetailModel, String> _f$priority =
      Field('priority', _$priority);
  static bool _$proofRequiredOnComplete(TaskDetailModel v) =>
      v.proofRequiredOnComplete;
  static const Field<TaskDetailModel, bool> _f$proofRequiredOnComplete = Field(
      'proofRequiredOnComplete', _$proofRequiredOnComplete,
      key: r'proof_required_on_complete', opt: true, def: false);
  static int? _$assignedToId(TaskDetailModel v) => v.assignedToId;
  static const Field<TaskDetailModel, int> _f$assignedToId =
      Field('assignedToId', _$assignedToId, key: r'assigned_to', opt: true);
  static String? _$assignedToName(TaskDetailModel v) => v.assignedToName;
  static const Field<TaskDetailModel, String> _f$assignedToName = Field(
      'assignedToName', _$assignedToName,
      key: r'assigned_to_name', opt: true);
  static String? _$problemCategory(TaskDetailModel v) => v.problemCategory;
  static const Field<TaskDetailModel, String> _f$problemCategory = Field(
      'problemCategory', _$problemCategory,
      key: r'problem_category', opt: true);
  static TaskIssueModel? _$issue(TaskDetailModel v) => v.issue;
  static const Field<TaskDetailModel, TaskIssueModel> _f$issue =
      Field('issue', _$issue, opt: true);
  static List<TaskMediaModel>? _$media(TaskDetailModel v) => v.media;
  static const Field<TaskDetailModel, List<TaskMediaModel>> _f$media =
      Field('media', _$media, opt: true);
  static String? _$createdAt(TaskDetailModel v) => v.createdAt;
  static const Field<TaskDetailModel, String> _f$createdAt =
      Field('createdAt', _$createdAt, key: r'created_at', opt: true);
  static String? _$resolvedAt(TaskDetailModel v) => v.resolvedAt;
  static const Field<TaskDetailModel, String> _f$resolvedAt =
      Field('resolvedAt', _$resolvedAt, key: r'resolved_at', opt: true);

  @override
  final MappableFields<TaskDetailModel> fields = const {
    #id: _f$id,
    #title: _f$title,
    #titleBn: _f$titleBn,
    #description: _f$description,
    #descriptionBn: _f$descriptionBn,
    #facilityId: _f$facilityId,
    #facilityName: _f$facilityName,
    #facilityAddress: _f$facilityAddress,
    #dueAt: _f$dueAt,
    #issueStatus: _f$issueStatus,
    #priority: _f$priority,
    #proofRequiredOnComplete: _f$proofRequiredOnComplete,
    #assignedToId: _f$assignedToId,
    #assignedToName: _f$assignedToName,
    #problemCategory: _f$problemCategory,
    #issue: _f$issue,
    #media: _f$media,
    #createdAt: _f$createdAt,
    #resolvedAt: _f$resolvedAt,
  };

  static TaskDetailModel _instantiate(DecodingData data) {
    return TaskDetailModel(
        id: data.dec(_f$id),
        title: data.dec(_f$title),
        titleBn: data.dec(_f$titleBn),
        description: data.dec(_f$description),
        descriptionBn: data.dec(_f$descriptionBn),
        facilityId: data.dec(_f$facilityId),
        facilityName: data.dec(_f$facilityName),
        facilityAddress: data.dec(_f$facilityAddress),
        dueAt: data.dec(_f$dueAt),
        issueStatus: data.dec(_f$issueStatus),
        priority: data.dec(_f$priority),
        proofRequiredOnComplete: data.dec(_f$proofRequiredOnComplete),
        assignedToId: data.dec(_f$assignedToId),
        assignedToName: data.dec(_f$assignedToName),
        problemCategory: data.dec(_f$problemCategory),
        issue: data.dec(_f$issue),
        media: data.dec(_f$media),
        createdAt: data.dec(_f$createdAt),
        resolvedAt: data.dec(_f$resolvedAt));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskDetailModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskDetailModel>(map);
  }

  static TaskDetailModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskDetailModel>(json);
  }
}

mixin TaskDetailModelMappable {}

class TaskMediaResponseModelMapper
    extends ClassMapperBase<TaskMediaResponseModel> {
  TaskMediaResponseModelMapper._();

  static TaskMediaResponseModelMapper? _instance;
  static TaskMediaResponseModelMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TaskMediaResponseModelMapper._());
      TaskMediaModelMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TaskMediaResponseModel';

  static TaskMediaModel _$data(TaskMediaResponseModel v) => v.data;
  static const Field<TaskMediaResponseModel, TaskMediaModel> _f$data =
      Field('data', _$data);

  @override
  final MappableFields<TaskMediaResponseModel> fields = const {
    #data: _f$data,
  };

  static TaskMediaResponseModel _instantiate(DecodingData data) {
    return TaskMediaResponseModel(data: data.dec(_f$data));
  }

  @override
  final Function instantiate = _instantiate;

  static TaskMediaResponseModel fromJson(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TaskMediaResponseModel>(map);
  }

  static TaskMediaResponseModel fromJsonString(String json) {
    return ensureInitialized().decodeJson<TaskMediaResponseModel>(json);
  }
}

mixin TaskMediaResponseModelMappable {}
