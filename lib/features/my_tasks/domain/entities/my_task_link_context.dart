/// Context for creating a task from another record (e.g. a referral case).
///
/// Mirrors the web `WorkItemCreateDrawer` case flow: the client is locked,
/// the task is linked to the record via `category` + `categoryReferenceId`,
/// and the form is prefilled (title, details, owner = me, due = today).
class MyTaskLinkContext {
  const MyTaskLinkContext({
    required this.category,
    required this.categoryReferenceId,
    required this.clientId,
    this.clientName,
    this.initialTitle,
    this.initialDescription,
  });

  /// API category value, e.g. `REFERRAL`.
  final String category;

  /// Id of the linked record (case id).
  final String categoryReferenceId;

  final String clientId;
  final String? clientName;
  final String? initialTitle;
  final String? initialDescription;
}
