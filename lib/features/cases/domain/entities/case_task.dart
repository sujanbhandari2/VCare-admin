/// Task status for case-linked tasks (UI values).
///
/// Mirrors the web `TaskStatus` (`to_do` / `in_progress` / `done`).
enum CaseTaskStatus {
  toDo,
  inProgress,
  done,
  cancelled;

  String get apiValue => switch (this) {
    CaseTaskStatus.toDo => 'TODO',
    CaseTaskStatus.inProgress => 'IN_PROGRESS',
    CaseTaskStatus.done => 'DONE',
    CaseTaskStatus.cancelled => 'CANCELLED',
  };

  String get label => switch (this) {
    CaseTaskStatus.toDo => 'Open',
    CaseTaskStatus.inProgress => 'In Progress',
    CaseTaskStatus.done => 'Done',
    CaseTaskStatus.cancelled => 'Cancelled',
  };

  static CaseTaskStatus fromApi(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'IN_PROGRESS':
        return CaseTaskStatus.inProgress;
      case 'DONE':
      case 'COMPLETED':
        return CaseTaskStatus.done;
      case 'CANCELLED':
      case 'CANCELED':
        return CaseTaskStatus.cancelled;
      case 'TODO':
      case 'NEW':
      case 'REMINDED':
      case 'SNOOZED':
      default:
        return CaseTaskStatus.toDo;
    }
  }
}

/// A task linked to a referral case.
class CaseTask {
  const CaseTask({
    required this.id,
    required this.title,
    required this.status,
    this.completed = false,
    this.assignee = '',
    this.assigneeId,
    this.dueDate,
    this.description = '',
    this.priority,
    this.isUserCreated = true,
  });

  final String id;
  final String title;
  final bool completed;
  final CaseTaskStatus status;
  final String assignee;
  final String? assigneeId;
  final String? dueDate;
  final String description;
  final String? priority;

  /// Web `isUserCreatedTask`: system queue tasks have no creator (or are
  /// created by "System") and are hidden from the case Tasks tab.
  final bool isUserCreated;

  CaseTask copyWith({
    String? id,
    String? title,
    bool? completed,
    CaseTaskStatus? status,
    String? assignee,
    String? assigneeId,
    String? dueDate,
    String? description,
    String? priority,
    bool? isUserCreated,
  }) {
    return CaseTask(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      status: status ?? this.status,
      assignee: assignee ?? this.assignee,
      assigneeId: assigneeId ?? this.assigneeId,
      dueDate: dueDate ?? this.dueDate,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }
}
