/// Parsed deep-link destinations handled by the app.
sealed class AppDeepLinkIntent {
  const AppDeepLinkIntent();
}

/// Opens a case from an assignee / case share link: `/cases/:caseId`.
class CaseAssigneeDeepLink extends AppDeepLinkIntent {
  const CaseAssigneeDeepLink({required this.caseId});

  final String caseId;
}

/// Opens the invitation activation screen from `/account-setup?token=...`.
///
/// Unlike other links this one is handled without an authenticated session.
class AccountSetupDeepLink extends AppDeepLinkIntent {
  const AccountSetupDeepLink({
    required this.token,
    this.email,
    this.fullName,
    this.tenantName,
  });

  final String token;
  final String? email;
  final String? fullName;
  final String? tenantName;
}

/// Opens a tagged case note from `/tagged-notes?token=...`.
class TaggedNoteDeepLink extends AppDeepLinkIntent {
  const TaggedNoteDeepLink({required this.token});

  final String token;
}
