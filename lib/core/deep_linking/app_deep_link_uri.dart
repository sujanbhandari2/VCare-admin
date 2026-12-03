/// Helpers for normalizing and validating admin-portal deep link URIs.
abstract final class AppDeepLinkUri {
  /// Returns true when [uri] is an https/http link whose host is in [allowedHosts],
  /// or a path-only / relative app URI (no host) for in-app redirect handling.
  static bool isAllowedAdminPortalUri(Uri uri, Iterable<String> allowedHosts) {
    final host = uri.host.trim().toLowerCase();
    if (host.isEmpty) {
      // Path-only URIs from GoRouter redirects (e.g. `/cases/:id`).
      return uri.path.isNotEmpty;
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'https' && scheme != 'http') {
      return false;
    }

    final allow = {
      for (final h in allowedHosts) h.trim().toLowerCase(),
    }..removeWhere((h) => h.isEmpty);

    return allow.contains(host);
  }

  /// Strips scheme/host and returns path + query suitable for GoRouter.
  static String toAppPath(Uri uri) {
    final path = uri.path.isEmpty ? '/' : uri.path;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    if (uri.hasQuery) {
      return '$normalizedPath?${uri.query}';
    }
    return normalizedPath;
  }
}
