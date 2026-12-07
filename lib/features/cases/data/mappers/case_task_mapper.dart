import 'package:vcare_admin/features/cases/data/models/case_task_model.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_task.dart';

extension CaseTaskModelMapper on CaseTaskModel {
  CaseTask toEntity() {
    final statusValue = CaseTaskStatus.fromApi(status);
    final assigneeId = assignedTo ?? assignee?.id;

    return CaseTask(
      id: id,
      title: title,
      status: statusValue,
      completed: statusValue == CaseTaskStatus.done,
      assignee: _resolveAssigneeName(assignee),
      assigneeId: assigneeId,
      dueDate: dueDate,
      description: description ?? '',
      priority: priority,
      isUserCreated: isUserCreated,
    );
  }

  /// Web `isUserCreatedTaskResponse`: a creator name/email, or a `createdBy`
  /// id, marks the task as user-created. System queue tasks have neither.
  bool get isUserCreated {
    final creatorName = creator?.fullName?.trim() ?? '';
    if (creatorName.isNotEmpty && creatorName.toLowerCase() != 'system') {
      return true;
    }
    if ((creator?.email?.trim() ?? '').isNotEmpty) return true;
    if ((creator?.id?.trim() ?? '').isNotEmpty) return true;
    final createdById = createdBy?.trim() ?? '';
    return createdById.isNotEmpty && createdById.toLowerCase() != 'system';
  }
}

String _resolveAssigneeName(CaseTaskAssigneeModel? assignee) {
  final fullName = assignee?.fullName?.trim();
  if (fullName != null && fullName.isNotEmpty) return fullName;

  final email = assignee?.email?.trim();
  if (email != null && email.isNotEmpty) return email;

  return '';
}
