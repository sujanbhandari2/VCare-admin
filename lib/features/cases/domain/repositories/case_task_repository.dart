import 'package:dio/dio.dart';

import 'package:vcare_admin/core/services/network/typedefs/response_or_exception.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_task.dart';

abstract class CaseTaskRepository {
  /// User-created tasks linked to [caseId] (system queue tasks are excluded).
  Future<EitherResponseOrException<List<CaseTask>>> fetchTasks(
    String caseId, {
    CancelToken? cancelToken,
    bool forceRefresh = false,
  });

  /// Marks a task as done (`PATCH /tasks/:id` with `status: DONE`).
  Future<EitherResponseOrException<CaseTask>> completeTask(
    String taskId, {
    CancelToken? cancelToken,
  });
}
