import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/base/base.dart';
import '../../domain/entities/checklist_entity.dart';
import '../../domain/entities/issue_detail_entity.dart';
import '../../domain/entities/issue_list_entity.dart';
import '../../domain/entities/problem_category_entity.dart';
import '../../domain/entities/report_issue_entity.dart';
import '../../domain/entities/visit_entity.dart';
import '../../domain/repositories/visit_repository.dart';
import '../extension/checklist_mapper.dart';
import '../extension/issue_detail_mapper.dart';
import '../extension/issue_list_mapper.dart';
import '../models/issue_detail_model.dart';
import '../models/issue_list_model.dart';
import '../models/problem_category_model.dart';
import '../models/checklist_model.dart';
import '../models/visit_model.dart';
import '../services/network/rest_client.dart';

final class VisitRepositoryImpl extends VisitRepository {
  VisitRepositoryImpl(this._client);

  final RestClient _client;

  final StreamController<int> _visitSubmittedController =
      StreamController<int>.broadcast();

  @override
  Stream<int> get onVisitSubmitted => _visitSubmittedController.stream;

  @override
  Future<Result<VisitListEntity, Failure>> getMyVisits({
    required int partnerId,
    String? date,
    String? status,
    int? facilityId,
    int? assignedTo,
    int? unclaimed,
    int? page,
    int? perPage,
  }) => asyncGuard(() async {
    final response = await _client.getMyVisits(
      partnerId: partnerId,
      date: date,
      status: status,
      facilityId: facilityId,
      assignedTo: assignedTo,
      unclaimed: unclaimed,
      page: page,
      perPage: perPage,
    );
    return VisitListResponseModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<VisitDetailEntity, Failure>> getVisitDetail({
    required int partnerId,
    required int visitId,
  }) => asyncGuard(() async {
    final response = await _client.getVisitDetail(
      partnerId: partnerId,
      visitId: visitId,
    );
    return VisitDetailResponseModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<void, Failure>> checkInVisit({
    required int partnerId,
    required int visitId,
    required VisitCheckInRequestEntity request,
  }) => asyncGuard(() async {
    await _client.checkInVisit(
      partnerId: partnerId,
      visitId: visitId,
      request: {'lat': request.latitude, 'lng': request.longitude},
    );
  });

  @override
  Future<Result<ChecklistEntity, Failure>> getChecklist({
    required int partnerId,
    required int visitId,
  }) => asyncGuard(() async {
    final response = await _client.getChecklist(
      partnerId: partnerId,
      visitId: visitId,
    );
    return ChecklistModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<void, Failure>> submitVisit({
    required int partnerId,
    required int visitId,
  }) => asyncGuard(() async {
    await _client.submitVisit(partnerId: partnerId, visitId: visitId);
    _visitSubmittedController.add(visitId);
  });

  @override
  Future<Result<ChecklistItemSaveResponseEntity, Failure>>
  saveChecklistItemResponse({
    required int partnerId,
    required int visitId,
    required int itemId,
    int? ratingValue,
    bool? booleanValue,
    String? photoPath,
  }) => asyncGuard(() async {
    final fields = <MapEntry<String, MultipartFile>>[];
    final formFields = <String, dynamic>{'_method': 'PUT'};
    if (ratingValue != null) formFields['rating_value'] = ratingValue;
    if (booleanValue != null) {
      formFields['boolean_value'] = booleanValue ? '1' : '0';
    }
    if (photoPath != null) {
      fields.add(
        MapEntry(
          'photo',
          await MultipartFile.fromFile(
            photoPath,
            filename: File(photoPath).uri.pathSegments.last,
          ),
        ),
      );
    }
    final formData = FormData.fromMap({
      ...formFields,
      ...Map.fromEntries(fields),
    });
    final response = await _client.saveChecklistItemResponse(
      partnerId: partnerId,
      visitId: visitId,
      itemId: itemId,
      formData: formData,
    );
    return ChecklistItemSaveResponseModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<ReportIssueResponseEntity, Failure>> reportIssue({
    required int partnerId,
    required int visitId,
    required ReportIssueRequestEntity request,
  }) => asyncGuard(() async {
    final fields = <MapEntry<String, dynamic>>[
      MapEntry('problem_category', request.categoryValue),
      MapEntry('title', request.title),
      MapEntry('priority', request.priority),
      if (request.description != null)
        MapEntry('description', request.description!),
      if (request.assignedTo != null)
        MapEntry('assigned_to', request.assignedTo.toString()),
      if (request.dueAt != null) MapEntry('due_at', request.dueAt!),
    ];
    final formData = FormData.fromMap({
      for (final e in fields) e.key: e.value,
      if (request.photoPath != null)
        'photo': await MultipartFile.fromFile(
          request.photoPath!,
          filename: request.photoPath!.split('/').last,
        ),
    });
    final response = await _client.reportIssue(
      partnerId: partnerId,
      visitId: visitId,
      request: formData,
    );
    return _issueResponse(response.data);
  });

  static ReportIssueResponseEntity _issueResponse(dynamic body) {
    final raw = body['data'] ?? body;
    final data = raw as Map<String, dynamic>;
    return ReportIssueResponseEntity(
      id: data['id'] as int,
      title: data['title'] as String? ?? '',
      priority: data['priority'] as String? ?? '',
      status: data['status'] as String? ?? '',
    );
  }

  @override
  Future<Result<ReportIssueResponseEntity, Failure>> updateIssue({
    required int partnerId,
    required int issueId,
    required ReportIssueRequestEntity request,
  }) => asyncGuard(() async {
    // WHY only what is set: assigned_to and due_at are left out when the
    // person did not pick them, so an edit never wipes what is already there.
    final fields = <String, dynamic>{
      'problem_category': request.categoryValue,
      'title': request.title,
      'priority': request.priority,
      'description': request.description ?? '',
      if (request.assignedTo != null) 'assigned_to': request.assignedTo,
      if (request.dueAt != null) 'due_at': request.dueAt,
    };
    final photoPath = request.photoPath;

    // WHY POST with _method: the PHP backend does not read a multipart PATCH
    // body, so a photo goes as a POST that Laravel treats as a PATCH. Without
    // a photo it is a plain JSON PATCH.
    final response = photoPath == null
        ? await _client.updateIssue(
            partnerId: partnerId,
            issueId: issueId,
            body: fields,
          )
        : await _client.updateIssueWithPhoto(
            partnerId: partnerId,
            issueId: issueId,
            formData: FormData.fromMap({
              '_method': 'PATCH',
              for (final e in fields.entries) e.key: e.value.toString(),
              'photo': await MultipartFile.fromFile(
                photoPath,
                filename: File(photoPath).uri.pathSegments.last,
              ),
              'alt': request.title,
            }),
          );
    return _issueResponse(response.data);
  });

  @override
  Future<Result<IssueDetailEntity, Failure>> getIssueDetail({
    required int partnerId,
    required int issueId,
  }) => asyncGuard(() async {
    final response = await _client.getIssueDetail(
      partnerId: partnerId,
      issueId: issueId,
    );
    return IssueDetailModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<List<IssueEntity>, Failure>> getIssues({
    required int partnerId,
    String? status,
    int? facilityId,
  }) => asyncGuard(() async {
    final response = await _client.getIssues(
      partnerId: partnerId,
      status: status,
      facilityId: facilityId,
    );
    return IssueListResponseModel.fromJson(response.data).toEntity();
  });

  /// Fallback when partnerId not available - fetch global issues
  Future<Result<List<IssueEntity>, Failure>> getGlobalIssues({
    String? status,
    int? facilityId,
  }) => asyncGuard(() async {
    final response = await _client.getGlobalIssues(
      status: status,
      facilityId: facilityId,
    );
    return IssueListResponseModel.fromJson(response.data).toEntity();
  });

  @override
  Future<Result<List<ProblemCategoryEntity>, Failure>> getProblemCategories({
    required int partnerId,
  }) => asyncGuard(() async {
    final response = await _client.getProblemCategories(partnerId: partnerId);
    final list = ProblemCategoryListModel.fromJson(response.data);
    return (list.data ?? [])
        .where((m) => m.isActive != false)
        .map((m) => ProblemCategoryEntity(
              value: m.value,
              name: m.label ?? m.value,
              nameBn: m.labelBn ?? '',
              color: m.color,
              proofRequiredOnComplete: m.proofRequiredOnComplete ?? false,
            ))
        .toList();
  });
}
