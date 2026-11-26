/// Parsed deep-link destinations handled by the app.
sealed class AppDeepLinkIntent {
  const AppDeepLinkIntent();
}

/// Opens a case from an assignee / case share link: `/cases/:caseId`.
class CaseAssigneeDeepLink extends AppDeepLinkIntent {
  const CaseAssigneeDeepLink({required this.caseId});

  final String caseId;
}

/// Opens a tagged case note from `/tagged-notes?token=...`.
class TaggedNoteDeepLink extends AppDeepLinkIntent {
  const TaggedNoteDeepLink({required this.token});

  final String token;
}
