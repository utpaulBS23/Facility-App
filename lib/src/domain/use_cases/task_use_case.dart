import '../entities/common/paginated_list_entity.dart';
import '../entities/task_entity.dart';
import '../repositories/authentication_repository.dart';
import '../repositories/task_repository.dart';
import '../../core/base/failure.dart';
import '../../core/base/result.dart';

final class GetIssuesUseCase {
  GetIssuesUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<PaginatedListEntity<TaskEntity>, Failure>> call({
    String? status,
    int? facilityId,
    int? page,
    int? perPage,
  }) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;

    // If no partner available, try global issues fallback
    if (partnerId == null) {
      final globalResult = await _repository.getGlobalIssues(
        status: status,
        facilityId: facilityId,
        page: page,
        perPage: perPage,
      );
      return switch (globalResult) {
        Success(:final data) => Success(data: data),
        Error(:final error) => Error(error),
        _ => Error(Failure.emptyResponse('load issues')),
      };
    }

    final result = await _repository.getIssues(
      partnerId: partnerId,
      status: status,
      facilityId: facilityId,
      page: page,
      perPage: perPage,
    );
    return switch (result) {
      Success(:final data) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('load issues')),
    };
  }
}

final class GetIssueDetailUseCase {
  GetIssueDetailUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<TaskEntity, Failure>> call({required int id}) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;

    if (partnerId != null) {
      final result = await _repository.getIssueDetail(
        partnerId: partnerId,
        id: id,
      );
      return switch (result) {
        Success(:final data) => Success(data: data),
        Error(:final error) => Error(error),
        _ => Error(Failure.emptyResponse('load the issue')),
      };
    }

    // Fallback: fetch from global issues and find matching issue
    final globalResult = await _repository.getGlobalIssues();

    if (globalResult case Success(:final data) when data != null) {
      try {
        final issue = data.items.firstWhere((item) => item.id == id);
        return Success(data: issue);
      } catch (e) {
        return Error(Failure.emptyResponse('Issue not found'));
      }
    }

    return switch (globalResult) {
      Success() => Error(Failure.emptyResponse('load the issue')),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('load the issue')),
    };
  }
}

final class StartIssueUseCase {
  StartIssueUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<TaskEntity, Failure>> call({required int issueId}) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;

    if (partnerId != null) {
      final result = await _repository.startIssue(
        partnerId: partnerId,
        issueId: issueId,
      );
      return switch (result) {
        Success(:final data) => Success(data: data),
        Error(:final error) => Error(error),
        _ => Error(Failure.emptyResponse('start task')),
      };
    }

    // Fallback: try global endpoint
    final globalResult = await _repository.startIssueGlobal(issueId: issueId);
    return switch (globalResult) {
      Success(:final data) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('start task')),
    };
  }
}

final class UploadTaskMediaUseCase {
  UploadTaskMediaUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<TaskMediaEntity, Failure>> call({
    required int taskId,
    required String photoPath,
    required String alt,
  }) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;
    if (partnerId == null) return const Error(Failure.partnerUnavailable);

    final result = await _repository.uploadTaskMedia(
      partnerId: partnerId,
      taskId: taskId,
      photoPath: photoPath,
      alt: alt,
    );
    return switch (result) {
      Success(:final data) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('upload task media')),
    };
  }
}

final class CompleteIssueUseCase {
  CompleteIssueUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<TaskEntity, Failure>> call({required int issueId}) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;

    if (partnerId != null) {
      final result = await _repository.completeIssue(
        partnerId: partnerId,
        issueId: issueId,
      );
      return switch (result) {
        Success(:final data) => Success(data: data),
        Error(:final error) => Error(error),
        _ => Error(Failure.emptyResponse('complete task')),
      };
    }

    // Fallback: try global endpoint
    final globalResult = await _repository.completeIssueGlobal(issueId: issueId);
    return switch (globalResult) {
      Success(:final data) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('complete task')),
    };
  }
}

final class UpdateIssueAssignmentUseCase {
  UpdateIssueAssignmentUseCase(this._repository, this._authRepository);

  final TaskRepository _repository;
  final AuthenticationRepository _authRepository;

  Future<Result<TaskEntity, Failure>> call({
    required int issueId,
    required int assignedTo,
  }) async {
    final partnerId = _authRepository.currentSession?.activePartnerId;
    if (partnerId == null) return const Error(Failure.partnerUnavailable);

    final result = await _repository.updateIssueAssignment(
      partnerId: partnerId,
      issueId: issueId,
      assignedTo: assignedTo,
    );
    return switch (result) {
      Success(:final data) => Success(data: data),
      Error(:final error) => Error(error),
      _ => Error(Failure.emptyResponse('update issue assignment')),
    };
  }
}
