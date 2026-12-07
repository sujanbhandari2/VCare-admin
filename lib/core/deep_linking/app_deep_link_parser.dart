import 'package:vcare_admin/core/deep_linking/app_deep_link_intent.dart';

/// Parses admin portal deep-link URIs into [AppDeepLinkIntent]s.
abstract final class AppDeepLinkParser {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Parses [uri] into a known intent, or `null` when unrecognized.
  static AppDeepLinkIntent? parse(Uri uri) {
    final segments = uri.pathSegments
        .where((segment) => segment.trim().isNotEmpty)
        .toList(growable: false);

    if (segments.length == 2 &&
        segments[0] == 'cases' &&
        segments[1] != 'create') {
      final caseId = segments[1].trim();
      if (caseId.isEmpty) return null;
      return CaseAssigneeDeepLink(caseId: caseId);
    }

    // `/tagged-notes?token=` and audience variants like `/tagged-notes/admin?token=`.
    if ((segments.length == 1 || segments.length == 2) &&
        segments[0] == 'tagged-notes') {
      final token = uri.queryParameters['token']?.trim() ?? '';
      if (token.isEmpty) return null;
      return TaggedNoteDeepLink(token: token);
    }

    return null;
  }

  /// Loose UUID check used by tests and optional validation.
  static bool looksLikeUuid(String value) => _uuidPattern.hasMatch(value.trim());
}
